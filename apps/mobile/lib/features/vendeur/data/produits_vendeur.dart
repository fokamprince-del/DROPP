import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/upload/service_upload.dart';
import '../../../shared/modeles/contenu.dart';
import '../../catalogue/data/modeles_catalogue.dart';

/// Statuts d'un produit côté vendeur. L'API passe seule un brouillon complet
/// (description, prix, au moins une image prête) en [publie], et l'inverse.
enum StatutProduit { brouillon, enTraitement, publie, rejete, archive }

StatutProduit statutProduitDepuis(Object? valeur) => switch (valeur) {
  'PUBLIE' => StatutProduit.publie,
  'PROCESSING' => StatutProduit.enTraitement,
  'REJETE' => StatutProduit.rejete,
  'ARCHIVE' => StatutProduit.archive,
  _ => StatutProduit.brouillon,
};

/// Ligne de « Mes produits » (`GET /boutique/produits`).
class ProduitVendeur {
  const ProduitVendeur({
    required this.id,
    required this.nom,
    required this.statut,
    required this.prixBase,
    required this.stockTotal,
    required this.nombreVariantes,
    this.vignetteUrl,
  });

  final String id;
  final String nom;
  final StatutProduit statut;
  final num prixBase;
  final int stockTotal;
  final int nombreVariantes;
  final String? vignetteUrl;

  /// Un produit archivé ou rejeté ne peut pas être lié à une publication.
  bool get liable =>
      statut != StatutProduit.archive && statut != StatutProduit.rejete;

  factory ProduitVendeur.fromJson(Map<String, dynamic> json) => ProduitVendeur(
    id: json['id'] as String,
    nom: json['nom'] as String,
    statut: statutProduitDepuis(json['statut']),
    prixBase: lireMontant(json['prixBase']),
    stockTotal: (json['stockTotal'] as num? ?? 0).toInt(),
    nombreVariantes: (json['nombreVariantes'] as num? ?? 0).toInt(),
    vignetteUrl: json['vignetteUrl'] as String?,
  );
}

/// Fiche complète d'un produit de la boutique, quel que soit son statut
/// (`GET /boutique/produits/:id`).
class FicheProduitVendeur {
  const FicheProduitVendeur({required this.produit, required this.statut});

  final ProduitDetail produit;
  final StatutProduit statut;

  factory FicheProduitVendeur.fromJson(Map<String, dynamic> json) =>
      FicheProduitVendeur(
        produit: ProduitDetail.fromJson(json),
        statut: statutProduitDepuis(json['statut']),
      );
}

/// Variante saisie dans le formulaire d'ajout.
class SaisieVariante {
  const SaisieVariante({
    required this.nom,
    required this.stock,
    this.attributs = const {},
    this.prix,
  });

  final String nom;
  final Map<String, String> attributs;

  /// `null` : prix de base du produit.
  final num? prix;
  final int stock;
}

final produitsVendeurRepositoryProvider = Provider<ProduitsVendeurRepository>(
  (ref) => ProduitsVendeurRepository(
    ref.watch(apiClientProvider),
    ref.watch(serviceUploadProvider),
  ),
);

/// Routes `/boutique/produits` et `/boutique/medias` (vendeur actif).
/// Toute erreur est une `ApiException`.
class ProduitsVendeurRepository {
  ProduitsVendeurRepository(this._api, this._upload);

  final ApiClient _api;
  final ServiceUpload _upload;

  /// Tous les produits de la boutique, les plus récents d'abord.
  Future<List<ProduitVendeur>> lister() async {
    final json = await _api.get<List<dynamic>>('/boutique/produits');
    return json
        .cast<Map<String, dynamic>>()
        .map(ProduitVendeur.fromJson)
        .toList();
  }

  Future<FicheProduitVendeur> fiche(String id) async =>
      FicheProduitVendeur.fromJson(
        await _api.get<Map<String, dynamic>>('/boutique/produits/$id'),
      );

  /// Crée le produit en brouillon et renvoie son id.
  Future<String> creer({
    required String nom,
    required String description,
    required String categorieId,
    required num prixBase,
  }) async {
    final json = await _api.post<Map<String, dynamic>>(
      '/boutique/produits',
      data: {
        'nom': nom,
        'description': description,
        'categorieId': categorieId,
        'prixBase': prixBase,
      },
    );
    return json['id'] as String;
  }

  /// [sku] doit être unique sur toute la plateforme.
  Future<void> ajouterVariante(
    String produitId,
    SaisieVariante variante, {
    required String sku,
  }) => _api.post<void>(
    '/boutique/produits/$produitId/variantes',
    data: {
      'sku': sku,
      'nom': variante.nom,
      'attributs': variante.attributs,
      'prix': ?variante.prix,
      'stockDisponible': variante.stock,
    },
  );

  /// Ajustement atomique : refusé si le stock deviendrait négatif. Renvoie
  /// le nouveau stock.
  Future<int> ajusterStock(
    String produitId,
    String varianteId, {
    required int delta,
    required String raison,
  }) async {
    final json = await _api.patch<Map<String, dynamic>>(
      '/boutique/produits/$produitId/variantes/$varianteId/stock',
      data: {'delta': delta, 'raison': raison},
    );
    return (json['stockDisponible'] as num).toInt();
  }

  Future<void> archiver(String id) =>
      _api.post<void>('/boutique/produits/$id/archiver');

  Future<void> restaurer(String id) =>
      _api.post<void>('/boutique/produits/$id/restaurer');

  Future<void> supprimer(String id) =>
      _api.delete<void>('/boutique/produits/$id');

  /// Signature, envoi vers R2 puis confirmation (10 médias au plus par
  /// produit). Renvoie l'id du média.
  Future<String> envoyerMedia(
    String produitId,
    FichierLocal fichier, {
    void Function(double progression)? surProgression,
    CancelToken? annulation,
  }) => _upload.envoyer(
    fichier,
    demanderSignature: (typeMime, taille) async => SignatureUpload.fromJson(
      await _api.post<Map<String, dynamic>>(
        '/boutique/medias/signature',
        data: {'produitId': produitId, 'typeMime': typeMime, 'taille': taille},
      ),
    ),
    confirmer: (envoye) async {
      final json = await _api.post<Map<String, dynamic>>(
        '/boutique/medias/confirmer',
        data: {
          'cleStockage': envoye.cleStockage,
          'typeMime': envoye.typeMime,
          'taille': envoye.taille,
          'produitId': produitId,
        },
      );
      return json['id'] as String;
    },
    surProgression: surProgression,
    annulation: annulation,
  );

  Future<void> retirerMedia(String produitId, String mediaId) =>
      _api.delete<void>('/boutique/produits/$produitId/medias/$mediaId');
}

/// Produits de la boutique (rafraîchis après chaque ajout ou modification).
final mesProduitsProvider = FutureProvider.autoDispose<List<ProduitVendeur>>(
  (ref) => ref.watch(produitsVendeurRepositoryProvider).lister(),
);

final ficheProduitVendeurProvider = FutureProvider.autoDispose
    .family<FicheProduitVendeur, String>(
      (ref, id) => ref.watch(produitsVendeurRepositoryProvider).fiche(id),
    );
