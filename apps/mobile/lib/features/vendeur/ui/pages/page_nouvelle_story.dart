import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/api/api_exception.dart';
import '../../../../core/l10n/contexte_l10n.dart';
import '../../../../shared/modeles/contenu.dart';
import '../../../../shared/theme/espacements.dart';
import '../../../../shared/theme/icons.dart';
import '../../../../shared/theme/rayons.dart';
import '../../../../shared/widgets/bandeau_message.dart';
import '../../../../shared/widgets/bouton_action.dart';
import '../../../../shared/widgets/message_temporaire.dart';
import '../../../../shared/widgets/messages_erreurs.dart';
import '../../../stories/application/barre_stories.dart';
import '../../data/contenus_vendeur.dart';
import '../../data/produits_vendeur.dart';
import '../widgets/feuille_produits.dart';
import '../widgets/medias_a_envoyer.dart';

/// « Créer une story » : une photo ou une vidéo de 15 s au plus, visible
/// 24 h par tous ou par les abonnés seulement.
class PageNouvelleStory extends ConsumerStatefulWidget {
  const PageNouvelleStory({super.key});

  @override
  ConsumerState<PageNouvelleStory> createState() => _PageNouvelleStoryState();
}

class _PageNouvelleStoryState extends ConsumerState<PageNouvelleStory> {
  MediaAEnvoyer? _media;
  VideoPlayerController? _video;
  Visibilite _visibilite = Visibilite.public;
  String? _produitId;
  bool _envoi = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    // Le choix s'ouvre tout de suite : c'est la première action attendue.
    WidgetsBinding.instance.addPostFrameCallback((_) => _choisir());
  }

  @override
  void dispose() {
    unawaited(_video?.dispose());
    super.dispose();
  }

  Future<void> _choisir() async {
    final media = await choisirMediaVendeur(
      context,
      dureeMaxVideo: StoriesVendeurRepository.dureeMaxVideo,
    );
    if (media == null || !mounted) return;

    final ancienne = _video;
    VideoPlayerController? video;
    if (media.fichier.estVideo) {
      video = VideoPlayerController.file(File(media.fichier.fichier.path));
      try {
        await video.initialize();
        await video.setLooping(true);
        await video.setVolume(0);
        await video.play();
      } on Object {
        // Aperçu impossible : l'envoi reste possible.
      }
    }
    if (!mounted) {
      await video?.dispose();
      return;
    }
    setState(() {
      _media = media;
      _video = video;
      _erreur = null;
    });
    await ancienne?.dispose();
  }

  Future<void> _choisirProduit() async {
    final choix = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          FeuilleProduits(selection: [?_produitId], maximum: 1),
    );
    if (choix != null && mounted) {
      setState(() => _produitId = choix.firstOrNull);
    }
  }

  Future<void> _publier() async {
    final media = _media;
    if (media == null || _envoi) return;
    final l10n = context.l10n;
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      await ref
          .read(storiesVendeurRepositoryProvider)
          .publier(
            media.fichier,
            visibilite: _visibilite,
            produitId: _produitId,
            duree: media.duree,
            surProgression: (p) {
              if (mounted) setState(() => media.progression = p);
            },
          );
      ref.invalidate(barreStoriesProvider);
      if (!mounted) return;
      afficherMessageTemporaire(context, l10n.vendeurStoryEnLigne);
      context.pop();
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _erreur = messageErreurApi(l10n, e);
          media.progression = 0;
        });
      }
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final media = _media;
    final erreur = _erreur;
    final produitId = _produitId;
    final produit = produitId == null
        ? null
        : (ref.watch(mesProduitsProvider).value ?? const <ProduitVendeur>[])
              .where((p) => p.id == produitId)
              .firstOrNull;

    return PopScope(
      canPop: !_envoi,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.vendeurNouvelleStory)),
        body: ListView(
          padding: const EdgeInsets.all(Espacements.l),
          children: [
            if (erreur != null) ...[
              BandeauMessage(message: erreur),
              const SizedBox(height: Espacements.l),
            ],
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: Material(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: Rayons.borduresCarte,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _envoi ? null : _choisir,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (media == null)
                            _Invitation(texte: l10n.vendeurStoryChoisir)
                          else if (media.fichier.estVideo)
                            _ApercuVideo(controleur: _video)
                          else
                            Image.file(
                              File(media.fichier.fichier.path),
                              fit: BoxFit.cover,
                            ),
                          if (_envoi)
                            ColoredBox(
                              color: Colors.black45,
                              child: Center(
                                child: CircularProgressIndicator(
                                  value: media?.progression == 0
                                      ? null
                                      : media?.progression,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (media != null) ...[
              const SizedBox(height: Espacements.s),
              Center(
                child: TextButton.icon(
                  onPressed: _envoi ? null : _choisir,
                  icon: const FaIcon(IconesDropp.imagesGalery, size: 14),
                  label: Text(l10n.vendeurStoryChanger),
                ),
              ),
            ],
            const SizedBox(height: Espacements.l),
            Text(l10n.vendeurVisibilite, style: theme.textTheme.labelMedium),
            const SizedBox(height: Espacements.xs),
            SegmentedButton<Visibilite>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: Visibilite.public,
                  label: Text(l10n.vendeurVisibilitePublic),
                ),
                ButtonSegment(
                  value: Visibilite.abonnes,
                  label: Text(l10n.vendeurVisibiliteAbonnes),
                ),
              ],
              selected: {_visibilite},
              onSelectionChanged: _envoi
                  ? null
                  : (s) => setState(() => _visibilite = s.first),
            ),
            const SizedBox(height: Espacements.s),
            Text(
              l10n.vendeurStoryAide(
                StoriesVendeurRepository.dureeMaxVideo.inSeconds,
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Espacements.l),
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: !_envoi,
              onTap: _choisirProduit,
              leading: produit == null
                  ? const FaIcon(IconesDropp.add, size: 16)
                  : VignetteProduit(url: produit.vignetteUrl),
              title: Text(
                produit?.nom ?? l10n.vendeurStoryLierProduit,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: produit == null || _envoi
                  ? null
                  : IconButton(
                      tooltip: l10n.vendeurRetirerProduit,
                      onPressed: () => setState(() => _produitId = null),
                      icon: const FaIcon(IconesDropp.close, size: 14),
                    ),
            ),
            const SizedBox(height: Espacements.xl),
            BoutonAction(
              libelle: l10n.vendeurPublierStoryBouton,
              enCours: _envoi,
              surAppui: media == null ? _choisir : _publier,
            ),
          ],
        ),
      ),
    );
  }
}

class _Invitation extends StatelessWidget {
  const _Invitation({required this.texte});

  final String texte;

  @override
  Widget build(BuildContext context) {
    final schema = Theme.of(context).colorScheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FaIcon(IconesDropp.add, size: 32, color: schema.primary),
        const SizedBox(height: Espacements.s),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Espacements.l),
          child: Text(texte, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

class _ApercuVideo extends StatelessWidget {
  const _ApercuVideo({required this.controleur});

  final VideoPlayerController? controleur;

  @override
  Widget build(BuildContext context) {
    final c = controleur;
    if (c == null || !c.value.isInitialized) {
      return ColoredBox(
        color: Theme.of(context).colorScheme.inverseSurface,
        child: Center(
          child: FaIcon(
            IconesDropp.play,
            color: Theme.of(context).colorScheme.onInverseSurface,
          ),
        ),
      );
    }
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: c.value.size.width,
        height: c.value.size.height,
        child: VideoPlayer(c),
      ),
    );
  }
}
