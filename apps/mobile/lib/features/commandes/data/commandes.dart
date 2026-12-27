import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/pagination.dart';
import '../../../shared/modeles/contenu.dart';

/// Délai pour payer une commande avant son annulation automatique (stock
/// rendu), affiché avant de commander. L'échéance exacte vient de l'API
/// (`echeancePaiement`) ; ceci n'est qu'un repli (30 min par défaut).
const delaiPaiementCommande = Duration(minutes: 30);

/// Moyens Mobile Money acceptés.
enum MoyenPaiement {
  mtn('MOBILE_MONEY_MTN'),
  orange('MOBILE_MONEY_ORANGE');

  const MoyenPaiement(this.valeur);
  final String valeur;

  static MoyenPaiement depuis(Object? v) => v == orange.valeur ? orange : mtn;
}

enum StatutPaiement {
  enAttente('EN_ATTENTE'),
  succes('SUCCES'),
  echoue('ECHOUE'),
  annule('ANNULE'),
  rembourse('REMBOURSE');

  const StatutPaiement(this.valeur);
  final String valeur;

  static StatutPaiement depuis(Object? v) => StatutPaiement.values.firstWhere(
    (s) => s.valeur == v,
    orElse: () => enAttente,
  );
}

/// Dernier paiement d'une commande.
class Paiement {
  const Paiement({
    required this.id,
    required this.statut,
    required this.moyen,
    this.telephone,
    this.urlPaiement,
  });

  final String id;
  final StatutPaiement statut;
  final MoyenPaiement moyen;
  final String? telephone;

  /// Page de paiement à ouvrir (Orange Money chez SasPay), sinon `null`.
  final String? urlPaiement;

  factory Paiement.fromJson(Map<String, dynamic> json) => Paiement(
    id: json['id'] as String,
    statut: StatutPaiement.depuis(json['statut']),
    moyen: MoyenPaiement.depuis(json['moyenPaiement']),
    telephone: json['telephone'] as String?,
    urlPaiement: json['urlPaiement'] as String?,
  );
}

/// Créneaux de livraison (mêmes valeurs que l'API).
enum Creneau {
  matin('MATIN'),
  apresMidi('APRES_MIDI'),
  soir('SOIR');

  const Creneau(this.valeur);
  final String valeur;

  static Creneau? depuis(Object? v) =>
      Creneau.values.where((c) => c.valeur == v).firstOrNull;
}

/// Adresse de remise, telle qu'enregistrée avec la commande.
class AdresseCommande {
  const AdresseCommande({
    required this.ville,
    required this.lieu,
    this.quartier,
    this.indications,
  });

  final String ville;
  final String? quartier;
  final String lieu;
  final String? indications;

  factory AdresseCommande.fromJson(Map<String, dynamic> json) =>
      AdresseCommande(
        ville: json['ville'] as String? ?? '',
        quartier: json['quartier'] as String?,
        lieu: json['lieu'] as String? ?? '',
        indications: json['indications'] as String?,
      );
}

/// Statuts d'une commande et de ses sous-commandes (une par boutique).
enum StatutCommande {
  enAttentePaiement('EN_ATTENTE_PAIEMENT'),
  nouvelle('NOUVELLE'),
  enCours('EN_COURS'),
  expediee('EXPEDIEE'),
  livree('LIVREE'),
  annulee('ANNULEE'),
  enLitige('EN_LITIGE');

  const StatutCommande(this.valeur);
  final String valeur;

  static StatutCommande depuis(Object? valeur) => StatutCommande.values
      .firstWhere((s) => s.valeur == valeur, orElse: () => nouvelle);
}

/// Article commandé, figé au moment de la commande (nom, variante, prix).
class LigneCommande {
  const LigneCommande({
    required this.id,
    required this.nom,
    required this.quantite,
    required this.prixUnitaire,
    this.produitId,
    this.variante,
  });

  final String id;

  /// `null` si le produit a été supprimé depuis.
  final String? produitId;
  final String nom;
  final int quantite;
  final num prixUnitaire;

  /// « M · Rouge » (attributs) ou nom de la variante.
  final String? variante;

  num get total => prixUnitaire * quantite;

  factory LigneCommande.fromJson(Map<String, dynamic> json) => LigneCommande(
    id: json['id'] as String,
    produitId: json['produitId'] as String?,
    nom: json['nomProduitSnapshot'] as String? ?? '',
    quantite: (json['quantite'] as num).toInt(),
    prixUnitaire: lireMontant(json['prixUnitaire']),
    variante: descriptionVariante(json['varianteSnapshot']),
  );
}

/// `{ nom, attributs: {taille: M} }` → « M », ou le nom, ou `null`.
String? descriptionVariante(Object? instantane) {
  if (instantane is! Map) return null;
  final attributs = instantane['attributs'];
  if (attributs is Map && attributs.isNotEmpty) {
    return attributs.values.whereType<String>().join(' · ');
  }
  final nom = instantane['nom'];
  return nom is String && nom.trim().isNotEmpty ? nom : null;
}

/// Part d'une commande chez une boutique.
class SousCommande {
  const SousCommande({
    required this.id,
    required this.boutiqueId,
    required this.statut,
    required this.montantTotal,
    required this.lignes,
    this.boutiqueNom,
    this.fraisLivraison = 0,
    this.motifRefus,
  });

  final String id;

  /// Identifiant du vendeur, égal à celui de sa boutique.
  final String boutiqueId;
  final String? boutiqueNom;
  final StatutCommande statut;

  /// Articles + frais de livraison de cette boutique.
  final num montantTotal;
  final num fraisLivraison;
  final List<LigneCommande> lignes;

  /// Raison donnée par le vendeur (ou le système) en cas de refus.
  final String? motifRefus;

  factory SousCommande.fromJson(Map<String, dynamic> json) => SousCommande(
    id: json['id'] as String,
    boutiqueId: json['vendeurId'] as String,
    boutiqueNom: json['boutiqueNom'] as String?,
    statut: StatutCommande.depuis(json['statut']),
    montantTotal: lireMontant(json['montantTotal']),
    fraisLivraison: lireMontant(json['fraisLivraison'] ?? 0),
    motifRefus: json['motifRefus'] as String?,
    lignes: (json['lignes'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(LigneCommande.fromJson)
        .toList(),
  );
}

class Commande {
  const Commande({
    required this.id,
    required this.statut,
    required this.montantTotal,
    required this.dateCreation,
    required this.sousCommandes,
    this.fraisLivraison = 0,
    this.creneau,
    this.adresse,
    this.paiement,
    DateTime? echeancePaiement,
  }) : _echeance = echeancePaiement;

  final String id;
  final StatutCommande statut;

  /// Total payé : articles + frais de livraison.
  final num montantTotal;
  final num fraisLivraison;
  final DateTime dateCreation;
  final List<SousCommande> sousCommandes;
  final Creneau? creneau;
  final AdresseCommande? adresse;

  /// Dernier paiement (détail seulement, pas dans la liste).
  final Paiement? paiement;
  final DateTime? _echeance;

  num get sousTotal => montantTotal - fraisLivraison;

  int get nombreArticles => sousCommandes.fold(
    0,
    (s, sc) => s + sc.lignes.fold(0, (t, l) => t + l.quantite),
  );

  /// Échéance du paiement (donnée par l'API, sinon estimée).
  DateTime get echeancePaiement =>
      _echeance ?? dateCreation.add(delaiPaiementCommande);

  bool get annulable => statut == StatutCommande.enAttentePaiement;

  factory Commande.fromJson(Map<String, dynamic> json) => Commande(
    id: json['id'] as String,
    statut: StatutCommande.depuis(json['statut']),
    montantTotal: lireMontant(json['montantTotal']),
    dateCreation: dateDepuis(json['dateCreation']),
    fraisLivraison: lireMontant(json['fraisLivraison'] ?? 0),
    creneau: Creneau.depuis(json['creneauLivraison']),
    adresse: json['adresseLivraison'] == null
        ? null
        : AdresseCommande.fromJson(
            json['adresseLivraison'] as Map<String, dynamic>,
          ),
    // Sans id, il n'y a pas encore de vrai paiement (ancienne forme).
    paiement: switch (json['paiement']) {
      final Map<String, dynamic> p when p['id'] is String => Paiement.fromJson(
        p,
      ),
      _ => null,
    },
    echeancePaiement: json['echeancePaiement'] == null
        ? null
        : dateDepuis(json['echeancePaiement']),
    sousCommandes: (json['sousCommandes'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(SousCommande.fromJson)
        .toList(),
  );
}

final commandesRepositoryProvider = Provider<CommandesRepository>(
  (ref) => CommandesRepository(ref.watch(apiClientProvider)),
);

/// Commandes du client (profil client et téléphone vérifié). Toute erreur
/// est une `ApiException`.
class CommandesRepository {
  CommandesRepository(this._api);

  final ApiClient _api;

  /// `POST /commandes` : transforme **tout le panier** en commande (une
  /// sous-commande par boutique, frais de livraison compris) et réserve le
  /// stock pendant le délai de paiement.
  Future<Commande> passer({
    required String zoneId,
    required String lieu,
    String? indications,
    required Creneau creneau,
  }) async => Commande.fromJson(
    await _api.post<Map<String, dynamic>>(
      '/commandes',
      data: {
        'zoneId': zoneId,
        'adresse': {
          'lieu': lieu.trim(),
          if (indications != null && indications.trim().isNotEmpty)
            'indications': indications.trim(),
        },
        'creneau': creneau.valeur,
      },
    ),
  );

  /// `POST /commandes/:id/paiement` : demande Mobile Money au numéro (USSD)
  /// ou page Orange Money à ouvrir (`paiement.urlPaiement`). Relancer
  /// remplace la demande précédente.
  Future<Commande> payer(
    String id, {
    required MoyenPaiement moyen,
    required String telephone,
  }) async => Commande.fromJson(
    await _api.post<Map<String, dynamic>>(
      '/commandes/$id/paiement',
      data: {'moyen': moyen.valeur, 'telephone': telephone},
    ),
  );

  /// `GET /commandes/:id/paiement` : état à jour (le serveur interroge le
  /// fournisseur si le paiement est encore en attente).
  Future<Commande> etatPaiement(String id) async => Commande.fromJson(
    await _api.get<Map<String, dynamic>>('/commandes/$id/paiement'),
  );

  /// `GET /commandes` : les plus récentes d'abord, 20 par page.
  Future<PageResultats<Commande>> lister(int page) =>
      _api.page('/commandes', Commande.fromJson, page: page);

  /// `GET /commandes/:id` : 404 si elle n'appartient pas à l'utilisateur.
  Future<Commande> obtenir(String id) async =>
      Commande.fromJson(await _api.get<Map<String, dynamic>>('/commandes/$id'));

  /// `POST /commandes/:id/annuler` : seulement en attente de paiement
  /// (409 sinon).
  Future<Commande> annuler(String id) async => Commande.fromJson(
    await _api.post<Map<String, dynamic>>('/commandes/$id/annuler'),
  );
}
