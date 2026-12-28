import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/pagination.dart';
import '../../../shared/modeles/contenu.dart';
import '../../commandes/data/commandes.dart';

/// Commande reçue par la boutique (`/boutique/commandes`), une fois payée.
class Vente {
  const Vente({
    required this.id,
    required this.commandeId,
    required this.statut,
    required this.sousTotal,
    required this.montantCommission,
    required this.montantNetVendeur,
    required this.dateCreation,
    required this.lignes,
    required this.clientNom,
    this.dateLimiteConfirmation,
    this.motifRefus,
    this.quartier,
    this.creneau,
  });

  final String id;
  final String commandeId;
  final StatutCommande statut;

  /// Montant des articles (hors livraison).
  final num sousTotal;
  final num montantCommission;

  /// Ce que la boutique reçoit : articles moins la commission.
  final num montantNetVendeur;
  final DateTime dateCreation;
  final DateTime? dateLimiteConfirmation;
  final String? motifRefus;
  final List<LigneCommande> lignes;
  final String clientNom;
  final String? quartier;
  final Creneau? creneau;

  bool get aConfirmer => statut == StatutCommande.nouvelle;

  int get nombreArticles => lignes.fold(0, (n, l) => n + l.quantite);

  factory Vente.fromJson(Map<String, dynamic> json) {
    final client = json['client'] as Map<String, dynamic>? ?? const {};
    final nom = [
      client['prenom'],
      client['nom'],
    ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' ');
    return Vente(
      id: json['id'] as String,
      commandeId: json['commandeId'] as String,
      statut: StatutCommande.depuis(json['statut']),
      sousTotal: lireMontant(json['sousTotal']),
      montantCommission: lireMontant(json['montantCommission'] ?? 0),
      montantNetVendeur: lireMontant(json['montantNetVendeur'] ?? 0),
      dateCreation: dateDepuis(json['dateCreation']),
      dateLimiteConfirmation: json['dateLimiteConfirmation'] == null
          ? null
          : dateDepuis(json['dateLimiteConfirmation']),
      motifRefus: json['motifRefus'] as String?,
      lignes: (json['lignes'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(LigneCommande.fromJson)
          .toList(),
      clientNom: nom.isEmpty ? (client['pseudo'] as String? ?? '') : nom,
      quartier: json['quartier'] as String?,
      creneau: Creneau.depuis(json['creneauLivraison']),
    );
  }
}

/// Mouvement de « Mon argent » : une vente et le sort de son argent.
class MouvementArgent {
  const MouvementArgent({
    required this.commandeId,
    required this.statut,
    required this.montantNet,
    required this.commission,
    required this.date,
    this.dateLiberation,
    this.dateVersement,
  });

  final String commandeId;

  /// BLOQUE (en séquestre), LIBERE ou REMBOURSE.
  final String statut;
  final num montantNet;
  final num commission;
  final DateTime date;
  final DateTime? dateLiberation;

  /// Argent envoyé sur le compte Mobile Money.
  final DateTime? dateVersement;

  factory MouvementArgent.fromJson(Map<String, dynamic> json) =>
      MouvementArgent(
        commandeId: json['commandeId'] as String,
        statut: json['statut'] as String? ?? 'BLOQUE',
        montantNet: lireMontant(json['montantNet']),
        commission: lireMontant(json['commission'] ?? 0),
        date: dateDepuis(json['date']),
        dateLiberation: json['dateLiberation'] == null
            ? null
            : dateDepuis(json['dateLiberation']),
        dateVersement: json['dateVersement'] == null
            ? null
            : dateDepuis(json['dateVersement']),
      );
}

class ArgentVendeur {
  const ArgentVendeur({
    required this.enSequestre,
    required this.libere,
    required this.rembourse,
    required this.commissionTotale,
    required this.mouvements,
    this.verse = 0,
  });

  final num enSequestre;
  final num libere;
  final num rembourse;
  final num verse;
  final num commissionTotale;
  final List<MouvementArgent> mouvements;

  factory ArgentVendeur.fromJson(Map<String, dynamic> json) => ArgentVendeur(
    enSequestre: lireMontant(json['enSequestre'] ?? 0),
    libere: lireMontant(json['libere'] ?? 0),
    rembourse: lireMontant(json['rembourse'] ?? 0),
    verse: lireMontant(json['verse'] ?? 0),
    commissionTotale: lireMontant(json['commissionTotale'] ?? 0),
    mouvements: (json['mouvements'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(MouvementArgent.fromJson)
        .toList(),
  );
}

final ventesRepositoryProvider = Provider<VentesRepository>(
  (ref) => VentesRepository(ref.watch(apiClientProvider)),
);

/// Ventes et argent du vendeur. Toute erreur est une `ApiException`.
class VentesRepository {
  VentesRepository(this._api);

  final ApiClient _api;

  Future<PageResultats<Vente>> lister(int page, {StatutCommande? statut}) =>
      _api.page(
        '/boutique/commandes',
        Vente.fromJson,
        page: page,
        query: {'statut': statut?.valeur},
      );

  Future<Vente> obtenir(String id) async => Vente.fromJson(
    await _api.get<Map<String, dynamic>>('/boutique/commandes/$id'),
  );

  Future<Vente> confirmer(String id) async => Vente.fromJson(
    await _api.post<Map<String, dynamic>>('/boutique/commandes/$id/confirmer'),
  );

  Future<Vente> refuser(String id, String motif) async => Vente.fromJson(
    await _api.post<Map<String, dynamic>>(
      '/boutique/commandes/$id/refuser',
      data: {'motif': motif},
    ),
  );

  Future<ArgentVendeur> argent() async => ArgentVendeur.fromJson(
    await _api.get<Map<String, dynamic>>('/boutique/argent'),
  );
}

/// Ventes payées à confirmer (pour la pastille de l'espace vendeur).
final ventesAConfirmerProvider = FutureProvider.autoDispose<int>((ref) async {
  final page = await ref
      .watch(ventesRepositoryProvider)
      .lister(1, statut: StatutCommande.nouvelle);
  return page.pagination.total;
});

final venteProvider = FutureProvider.autoDispose.family<Vente, String>(
  (ref, id) => ref.watch(ventesRepositoryProvider).obtenir(id),
);

final argentVendeurProvider = FutureProvider.autoDispose<ArgentVendeur>(
  (ref) => ref.watch(ventesRepositoryProvider).argent(),
);
