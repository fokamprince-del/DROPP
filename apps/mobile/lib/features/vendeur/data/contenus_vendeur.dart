import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/upload/service_upload.dart';
import '../../../shared/modeles/contenu.dart';

/// Type d'une publication, déduit de ses médias : l'API exige une image
/// unique (IMAGE), une vidéo unique (VIDEO) ou 2 à 10 médias (CARROUSEL).
enum TypePublication { image, video, carrousel }

TypePublication? typePublicationPour(List<FichierLocal> medias) {
  if (medias.isEmpty) return null;
  if (medias.length > 1) return TypePublication.carrousel;
  return medias.single.estVideo ? TypePublication.video : TypePublication.image;
}

String _visibiliteApi(Visibilite v) =>
    v == Visibilite.abonnes ? 'ABONNES' : 'PUBLIC';

final publicationsVendeurRepositoryProvider =
    Provider<PublicationsVendeurRepository>(
      (ref) => PublicationsVendeurRepository(
        ref.watch(apiClientProvider),
        ref.watch(serviceUploadProvider),
      ),
    );

/// Routes `/boutique/publications` : création en brouillon, ajout des
/// médias, puis mise en ligne. Toute erreur est une `ApiException`.
class PublicationsVendeurRepository {
  PublicationsVendeurRepository(this._api, this._upload);

  final ApiClient _api;
  final ServiceUpload _upload;

  /// Maximum de produits liés à une publication.
  static const maxProduitsLies = 5;

  /// Maximum de médias d'une publication.
  static const maxMedias = 10;

  /// Crée le brouillon et renvoie son id.
  Future<String> creer({
    required TypePublication type,
    required Visibilite visibilite,
    String? legende,
    List<String> produitIds = const [],
  }) async {
    final texte = legende?.trim();
    final json = await _api.post<Map<String, dynamic>>(
      '/boutique/publications',
      data: {
        'type': type.name.toUpperCase(),
        'visibilite': _visibiliteApi(visibilite),
        if (texte != null && texte.isNotEmpty) 'contenu': texte,
        'produitIds': produitIds,
      },
    );
    return json['id'] as String;
  }

  /// Ajoute un média au brouillon (dans l'ordre d'envoi).
  Future<void> envoyerMedia(
    String publicationId,
    FichierLocal fichier, {
    Duration? duree,
    void Function(double progression)? surProgression,
    CancelToken? annulation,
  }) => _upload.envoyer<void>(
    fichier,
    demanderSignature: (typeMime, taille) async => SignatureUpload.fromJson(
      await _api.post<Map<String, dynamic>>(
        '/boutique/publications/$publicationId/media/signature',
        data: {'typeMime': typeMime, 'taille': taille},
      ),
    ),
    confirmer: (envoye) => _api.post<void>(
      '/boutique/publications/$publicationId/media',
      data: {
        ...envoye.toJson(),
        if (duree != null && duree.inSeconds > 0) 'duree': duree.inSeconds,
      },
    ),
    surProgression: surProgression,
    annulation: annulation,
  );

  /// Brouillon → en ligne (tous les médias doivent être arrivés).
  Future<void> publier(String publicationId) =>
      _api.post<void>('/boutique/publications/$publicationId/publier');

  Future<void> supprimer(String publicationId) =>
      _api.delete<void>('/boutique/publications/$publicationId');
}

final storiesVendeurRepositoryProvider = Provider<StoriesVendeurRepository>(
  (ref) => StoriesVendeurRepository(
    ref.watch(apiClientProvider),
    ref.watch(serviceUploadProvider),
  ),
);

/// Routes `/boutique/stories`. Toute erreur est une `ApiException`.
class StoriesVendeurRepository {
  StoriesVendeurRepository(this._api, this._upload);

  final ApiClient _api;
  final ServiceUpload _upload;

  /// Durée maximale d'une vidéo de story (règle produit, maquette v5).
  static const dureeMaxVideo = Duration(seconds: 15);

  /// Crée la story (en traitement), envoie le fichier puis la met en ligne
  /// pour 24 h. En cas d'échec, la story inachevée est supprimée.
  Future<void> publier(
    FichierLocal fichier, {
    required Visibilite visibilite,
    String? produitId,
    Duration? duree,
    void Function(double progression)? surProgression,
    CancelToken? annulation,
  }) async {
    final creation = await _api.post<Map<String, dynamic>>(
      '/boutique/stories',
      data: {
        'typeMime': fichier.typeMime,
        'taille': fichier.taille,
        'visibilite': _visibiliteApi(visibilite),
        'produitId': ?produitId,
      },
    );
    final storyId = (creation['story'] as Map<String, dynamic>)['id'] as String;
    final signature = SignatureUpload.fromJson(
      creation['signature'] as Map<String, dynamic>,
    );
    try {
      await _upload.envoyer<void>(
        fichier,
        // La signature est déjà fournie par la création.
        demanderSignature: (_, _) async => signature,
        confirmer: (envoye) => _api.post<void>(
          '/boutique/stories/$storyId/media',
          data: {
            ...envoye.toJson(),
            if (duree != null && duree.inSeconds > 0) 'duree': duree.inSeconds,
          },
        ),
        surProgression: surProgression,
        annulation: annulation,
      );
    } catch (_) {
      await _api
          .delete<void>('/boutique/stories/$storyId')
          .catchError((Object _) {});
      rethrow;
    }
  }
}
