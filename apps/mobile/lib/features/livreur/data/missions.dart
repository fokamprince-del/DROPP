import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../shared/modeles/contenu.dart';
import '../../commandes/data/commandes.dart';

/// Les 3 scans d'un colis (mêmes valeurs que l'API).
enum EtapeScan {
  collecte('COLLECTE'),
  hub('HUB'),
  remise('REMISE');

  const EtapeScan(this.valeur);
  final String valeur;

  /// État d'un colis une fois cette étape scannée.
  EtatArticle get etatApres => switch (this) {
    collecte => EtatArticle.collecte,
    hub => EtatArticle.auHub,
    remise => EtatArticle.aRemettre,
  };
}

/// Mission de la liste « Missions du jour ».
class MissionResume {
  const MissionResume({
    required this.id,
    required this.statut,
    required this.nombreBoutiques,
    required this.nombreColis,
    required this.colisRestants,
    required this.montantLivreur,
    this.creneau,
    this.quartier,
  });

  final String id;
  final StatutLivraison statut;
  final Creneau? creneau;
  final String? quartier;
  final int nombreBoutiques;
  final int nombreColis;
  final int colisRestants;

  /// Gain du livreur (estimé tant que la mission n'est pas livrée).
  final num montantLivreur;

  bool get terminee =>
      statut == StatutLivraison.livree || statut == StatutLivraison.annulee;

  factory MissionResume.fromJson(Map<String, dynamic> json) => MissionResume(
    id: json['id'] as String,
    statut: StatutLivraison.depuis(json['statut']),
    creneau: Creneau.depuis(json['creneau']),
    quartier: json['quartier'] as String?,
    nombreBoutiques: (json['nombreBoutiques'] as num? ?? 0).toInt(),
    nombreColis: (json['nombreColis'] as num? ?? 0).toInt(),
    colisRestants: (json['colisRestants'] as num? ?? 0).toInt(),
    montantLivreur: lireMontant(json['montantLivreur'] ?? 0),
  );
}

/// Un article à transporter, repéré par son étiquette QR.
class Colis {
  const Colis({
    required this.code,
    required this.nom,
    required this.quantite,
    required this.etat,
    this.variante,
  });

  final String code;
  final String nom;
  final int quantite;
  final String? variante;
  final EtatArticle etat;

  factory Colis.fromJson(Map<String, dynamic> json) => Colis(
    code: json['code'] as String,
    nom: json['nom'] as String? ?? '',
    quantite: (json['quantite'] as num? ?? 1).toInt(),
    variante: descriptionVariante(json['varianteSnapshot']),
    etat: EtatArticle.depuis(json['statut']),
  );
}

/// Arrêt de collecte chez une boutique.
class ArretCollecte {
  const ArretCollecte({
    required this.sousCommandeId,
    required this.venteConfirmee,
    required this.colis,
    this.boutiqueNom,
    this.quartier,
    this.ville,
    this.telephone,
  });

  final String sousCommandeId;

  /// `false` : le vendeur n'a pas encore confirmé, rien à collecter.
  final bool venteConfirmee;
  final String? boutiqueNom;
  final String? quartier;
  final String? ville;
  final String? telephone;
  final List<Colis> colis;

  bool get collecte =>
      venteConfirmee &&
      colis.every((c) => c.etat.index >= EtatArticle.collecte.index);

  factory ArretCollecte.fromJson(Map<String, dynamic> json) {
    final boutique = json['boutique'] as Map<String, dynamic>? ?? const {};
    return ArretCollecte(
      sousCommandeId: json['sousCommandeId'] as String,
      venteConfirmee: json['statutVente'] != 'NOUVELLE',
      boutiqueNom: boutique['nom'] as String?,
      quartier: boutique['quartier'] as String?,
      ville: boutique['ville'] as String?,
      telephone: boutique['telephone'] as String?,
      colis: (json['colis'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(Colis.fromJson)
          .toList(),
    );
  }
}

/// Tournée d'une mission : collectes, hub, remise au client.
class Mission {
  const Mission({
    required this.id,
    required this.statut,
    required this.montantLivreur,
    required this.essaisCodeRestants,
    required this.collectes,
    required this.hubNom,
    required this.hubAdresse,
    required this.clientNom,
    this.clientTelephone,
    this.adresse,
    this.creneau,
  });

  final String id;
  final StatutLivraison statut;
  final num montantLivreur;
  final int essaisCodeRestants;
  final Creneau? creneau;
  final List<ArretCollecte> collectes;
  final String hubNom;
  final String hubAdresse;
  final String clientNom;
  final String? clientTelephone;
  final AdresseCommande? adresse;

  List<Colis> get colis => [for (final a in collectes) ...a.colis];

  bool get livree => statut == StatutLivraison.livree;

  /// Toutes les ventes confirmées et tous les colis au moins à `etat`.
  bool tousAu(EtatArticle etat) =>
      collectes.every((a) => a.venteConfirmee) &&
      colis.isNotEmpty &&
      colis.every((c) => c.etat.index >= etat.index);

  factory Mission.fromJson(Map<String, dynamic> json) {
    final hub = json['hub'] as Map<String, dynamic>? ?? const {};
    final remise = json['remise'] as Map<String, dynamic>? ?? const {};
    final client = remise['client'] as Map<String, dynamic>? ?? const {};
    return Mission(
      id: json['id'] as String,
      statut: StatutLivraison.depuis(json['statut']),
      montantLivreur: lireMontant(json['montantLivreur'] ?? 0),
      essaisCodeRestants: (json['essaisCodeRestants'] as num? ?? 0).toInt(),
      creneau: Creneau.depuis(json['creneau']),
      collectes: (json['collectes'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(ArretCollecte.fromJson)
          .toList(),
      hubNom: hub['nom'] as String? ?? '',
      hubAdresse: hub['adresse'] as String? ?? '',
      clientNom: [
        client['prenom'],
        client['nom'],
      ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' '),
      clientTelephone: client['telephone'] as String?,
      adresse: remise['adresse'] is Map<String, dynamic>
          ? AdresseCommande.fromJson(remise['adresse'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// Réponse d'un scan.
class ResultatScan {
  const ResultatScan({
    required this.deja,
    required this.colis,
    required this.statutMission,
  });

  /// Le colis avait déjà passé cette étape (scan rejoué, sans effet).
  final bool deja;
  final Colis colis;
  final StatutLivraison statutMission;

  factory ResultatScan.fromJson(Map<String, dynamic> json) => ResultatScan(
    deja: json['deja'] as bool? ?? false,
    colis: Colis.fromJson(json['etiquette'] as Map<String, dynamic>),
    statutMission: StatutLivraison.depuis(
      (json['mission'] as Map<String, dynamic>?)?['statut'],
    ),
  );
}

class GainMission {
  const GainMission({
    required this.id,
    required this.montant,
    required this.verse,
    this.dateLivraison,
    this.quartier,
  });

  final String id;
  final num montant;
  final bool verse;
  final DateTime? dateLivraison;
  final String? quartier;

  factory GainMission.fromJson(Map<String, dynamic> json) => GainMission(
    id: json['id'] as String,
    montant: lireMontant(json['montant'] ?? 0),
    verse: json['dateVersement'] != null,
    dateLivraison: json['dateLivraison'] == null
        ? null
        : dateDepuis(json['dateLivraison']),
    quartier: json['quartier'] as String?,
  );
}

class GainsLivreur {
  const GainsLivreur({
    required this.enAttente,
    required this.verse,
    required this.aujourdhui,
    required this.livraisons,
    required this.missions,
  });

  final num enAttente;
  final num verse;
  final num aujourdhui;
  final int livraisons;
  final List<GainMission> missions;

  factory GainsLivreur.fromJson(Map<String, dynamic> json) => GainsLivreur(
    enAttente: lireMontant(json['enAttente'] ?? 0),
    verse: lireMontant(json['verse'] ?? 0),
    aujourdhui: lireMontant(json['aujourdhui'] ?? 0),
    livraisons: (json['livraisons'] as num? ?? 0).toInt(),
    missions: (json['missions'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(GainMission.fromJson)
        .toList(),
  );
}

final livreurRepositoryProvider = Provider<LivreurRepository>(
  (ref) => LivreurRepository(ref.watch(apiClientProvider)),
);

/// API livreur (`/livreur`). Toute erreur est une `ApiException`.
class LivreurRepository {
  LivreurRepository(this._api);

  final ApiClient _api;

  Future<List<MissionResume>> missions() async =>
      (await _api.get<List<dynamic>>('/livreur/missions'))
          .cast<Map<String, dynamic>>()
          .map(MissionResume.fromJson)
          .toList();

  Future<Mission> mission(String id) async => Mission.fromJson(
    await _api.get<Map<String, dynamic>>('/livreur/missions/$id'),
  );

  /// Rejouer un scan est sans effet (`deja`) ; sauter une étape : 409.
  Future<ResultatScan> scanner(String code, EtapeScan etape) async =>
      ResultatScan.fromJson(
        await _api.post<Map<String, dynamic>>(
          '/livreur/scans',
          data: {'code': code.trim(), 'etape': etape.valeur},
        ),
      );

  /// Mauvais code : 400 (essais restants dans le message) ; bloqué : 409.
  Future<Mission> remettre(String id, String code) async => Mission.fromJson(
    await _api.post<Map<String, dynamic>>(
      '/livreur/missions/$id/remise',
      data: {'code': code},
    ),
  );

  Future<bool> enService() async =>
      _service(await _api.get<Map<String, dynamic>>('/livreur/service'));

  Future<bool> changerService({required bool enService}) async => _service(
    await _api.put<Map<String, dynamic>>(
      '/livreur/service',
      data: {'enService': enService},
    ),
  );

  bool _service(Map<String, dynamic> json) =>
      json['enService'] as bool? ?? false;

  Future<GainsLivreur> gains() async => GainsLivreur.fromJson(
    await _api.get<Map<String, dynamic>>('/livreur/gains'),
  );
}

final missionsDuJourProvider = FutureProvider.autoDispose<List<MissionResume>>(
  (ref) => ref.watch(livreurRepositoryProvider).missions(),
);

final enServiceProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(livreurRepositoryProvider).enService(),
);

final missionProvider = FutureProvider.autoDispose.family<Mission, String>(
  (ref, id) => ref.watch(livreurRepositoryProvider).mission(id),
);

final gainsLivreurProvider = FutureProvider.autoDispose<GainsLivreur>(
  (ref) => ref.watch(livreurRepositoryProvider).gains(),
);
