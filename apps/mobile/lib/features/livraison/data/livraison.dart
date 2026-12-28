import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_client.dart';
import '../../../shared/modeles/contenu.dart';
import '../../panier/application/panier.dart';

/// Quartier desservi (Douala en V1) et son supplément de livraison.
class ZoneLivraison {
  const ZoneLivraison({
    required this.id,
    required this.nom,
    required this.ville,
    required this.supplement,
  });

  final String id;
  final String nom;
  final String ville;
  final num supplement;

  factory ZoneLivraison.fromJson(Map<String, dynamic> json) => ZoneLivraison(
    id: json['id'] as String,
    nom: json['nom'] as String,
    ville: json['ville'] as String? ?? '',
    supplement: lireMontant(json['supplement'] ?? 0),
  );
}

/// Frais d'une boutique du panier.
class FraisBoutique {
  const FraisBoutique({
    required this.boutiqueId,
    required this.boutiqueNom,
    required this.nombreArticles,
    required this.sousTotal,
    required this.fraisLivraison,
  });

  final String boutiqueId;
  final String boutiqueNom;
  final int nombreArticles;
  final num sousTotal;
  final num fraisLivraison;

  factory FraisBoutique.fromJson(Map<String, dynamic> json) => FraisBoutique(
    boutiqueId: json['boutiqueId'] as String,
    boutiqueNom: json['boutiqueNom'] as String? ?? '',
    nombreArticles: (json['nombreArticles'] as num? ?? 0).toInt(),
    sousTotal: lireMontant(json['sousTotal']),
    fraisLivraison: lireMontant(json['fraisLivraison']),
  );
}

/// Estimation du panier pour une zone : même calcul que la commande.
class EstimationLivraison {
  const EstimationLivraison({
    required this.boutiques,
    required this.sousTotal,
    required this.fraisLivraison,
    required this.total,
  });

  final List<FraisBoutique> boutiques;
  final num sousTotal;
  final num fraisLivraison;
  final num total;

  num? fraisDe(String boutiqueId) => boutiques
      .where((b) => b.boutiqueId == boutiqueId)
      .firstOrNull
      ?.fraisLivraison;

  factory EstimationLivraison.fromJson(Map<String, dynamic> json) =>
      EstimationLivraison(
        boutiques: (json['boutiques'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(FraisBoutique.fromJson)
            .toList(),
        sousTotal: lireMontant(json['sousTotal']),
        fraisLivraison: lireMontant(json['fraisLivraison']),
        total: lireMontant(json['total']),
      );
}

final livraisonRepositoryProvider = Provider<LivraisonRepository>(
  (ref) => LivraisonRepository(ref.watch(apiClientProvider)),
);

class LivraisonRepository {
  LivraisonRepository(this._api);

  final ApiClient _api;

  /// `GET /livraison/zones` (public).
  Future<List<ZoneLivraison>> zones() async {
    final json = await _api.get<List<dynamic>>('/livraison/zones');
    return json
        .cast<Map<String, dynamic>>()
        .map(ZoneLivraison.fromJson)
        .toList();
  }

  /// `GET /livraison/estimation?zoneId=` : frais par boutique du panier.
  Future<EstimationLivraison> estimer(String zoneId) async =>
      EstimationLivraison.fromJson(
        await _api.get<Map<String, dynamic>>(
          '/livraison/estimation',
          query: {'zoneId': zoneId},
        ),
      );
}

/// Zones (changent rarement : gardées pendant la session).
final zonesLivraisonProvider = FutureProvider<List<ZoneLivraison>>(
  (ref) => ref.watch(livraisonRepositoryProvider).zones(),
);

/// Dernier quartier choisi, mémorisé sur l'appareil : le panier affiche
/// les frais tout de suite à la visite suivante.
final zoneChoisieProvider = AsyncNotifierProvider<ZoneChoisieNotifier, String?>(
  ZoneChoisieNotifier.new,
);

class ZoneChoisieNotifier extends AsyncNotifier<String?> {
  static const _cle = 'livraison.zone';
  final _preferences = SharedPreferencesAsync();

  @override
  Future<String?> build() => _preferences.getString(_cle);

  Future<void> choisir(String zoneId) async {
    state = AsyncData(zoneId);
    await _preferences.setString(_cle, zoneId);
  }
}

/// Estimation pour la zone choisie, recalculée à chaque changement du
/// panier ; `null` tant qu'aucune zone n'est choisie ou le panier vide.
final estimationLivraisonProvider =
    FutureProvider.autoDispose<EstimationLivraison?>((ref) async {
      final zoneId = await ref.watch(zoneChoisieProvider.future);
      final panier = await ref.watch(panierProvider.future);
      if (zoneId == null || panier.articles.isEmpty) return null;
      return ref.watch(livraisonRepositoryProvider).estimer(zoneId);
    });
