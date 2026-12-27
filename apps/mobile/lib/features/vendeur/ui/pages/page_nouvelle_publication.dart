import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/api/api_exception.dart';
import '../../../../core/l10n/contexte_l10n.dart';
import '../../../../shared/forms/champ_dropp.dart';
import '../../../../shared/modeles/contenu.dart';
import '../../../../shared/theme/espacements.dart';
import '../../../../shared/theme/icons.dart';
import '../../../../shared/widgets/bandeau_message.dart';
import '../../../../shared/widgets/bouton_action.dart';
import '../../../../shared/widgets/image_reseau.dart';
import '../../../../shared/widgets/message_temporaire.dart';
import '../../../../shared/widgets/messages_erreurs.dart';
import '../../data/contenus_vendeur.dart';
import '../../data/produits_vendeur.dart';
import '../widgets/medias_a_envoyer.dart';

/// Longueur maximale d'une légende (limite de l'API).
const longueurMaxLegende = 5000;

/// « Nouvelle publication » : couverture et médias (une image, une vidéo ou
/// un carrousel de 2 à 10), légende, visibilité et 5 produits liés au plus.
///
/// Le brouillon est créé, les médias envoyés un à un, puis la publication
/// est mise en ligne. Si l'envoi échoue, « Réessayer » reprend au même point.
class PageNouvellePublication extends ConsumerStatefulWidget {
  const PageNouvellePublication({super.key});

  @override
  ConsumerState<PageNouvellePublication> createState() =>
      _PageNouvellePublicationState();
}

class _PageNouvellePublicationState
    extends ConsumerState<PageNouvellePublication> {
  final _legende = TextEditingController();
  final _medias = <MediaAEnvoyer>[];
  final _produitIds = <String>[];
  Visibilite _visibilite = Visibilite.public;

  String? _publicationId;
  bool _envoi = false;
  String? _erreur;
  double? _progression;

  bool get _brouillonCree => _publicationId != null;

  @override
  void dispose() {
    _legende.dispose();
    super.dispose();
  }

  Future<void> _ajouterMedia() async {
    final media = await choisirMediaVendeur(context);
    if (media != null && mounted) setState(() => _medias.add(media));
  }

  Future<void> _choisirProduits() async {
    final choix = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _FeuilleProduits(selection: _produitIds),
    );
    if (choix != null && mounted) {
      setState(
        () => _produitIds
          ..clear()
          ..addAll(choix),
      );
    }
  }

  Future<void> _publier() async {
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    final type = typePublicationPour([for (final m in _medias) m.fichier]);
    if (_envoi) return;
    if (type == null) {
      setState(() => _erreur = l10n.vendeurPublicationMediaRequis);
      return;
    }
    final depot = ref.read(publicationsVendeurRepositoryProvider);
    final total = _medias.length + 2;
    var faites = 0;
    void avancer([double fraction = 0]) {
      if (mounted) setState(() => _progression = (faites + fraction) / total);
    }

    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      var id = _publicationId;
      avancer();
      if (id == null) {
        id = await depot.creer(
          type: type,
          visibilite: _visibilite,
          legende: _legende.text,
          produitIds: List.of(_produitIds),
        );
        _publicationId = id;
      }
      faites++;

      for (final media in _medias) {
        avancer();
        if (!media.envoye) {
          await depot.envoyerMedia(
            id,
            media.fichier,
            duree: media.duree,
            surProgression: (p) {
              media.progression = p;
              avancer(p);
            },
          );
          media.envoye = true;
        }
        faites++;
      }

      avancer();
      await depot.publier(id);
      // Brouillon publié : ne plus le supprimer en quittant la page.
      _publicationId = null;
      if (!mounted) return;
      afficherMessageTemporaire(context, l10n.vendeurPublicationEnLigne);
      context.pop();
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _erreur = _brouillonCree
              ? '${messageErreurApi(l10n, e)} ${l10n.vendeurReprendreEnvoi}'
              : messageErreurApi(l10n, e);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _envoi = false;
          _progression = null;
          for (final m in _medias) {
            if (!m.envoye) m.progression = 0;
          }
        });
      }
    }
  }

  /// Quitter un brouillon déjà créé : il est supprimé côté API.
  Future<void> _abandonner() async {
    final id = _publicationId;
    if (id != null) {
      await ref
          .read(publicationsVendeurRepositoryProvider)
          .supprimer(id)
          .catchError((Object _) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final erreur = _erreur;
    final produits = ref.watch(mesProduitsProvider).value ?? const [];
    final lies = [
      for (final id in _produitIds)
        ?produits.where((p) => p.id == id).firstOrNull,
    ];
    // Les médias ne se changent plus une fois le brouillon créé : son type
    // (image, vidéo, carrousel) est fixé.
    final mediasModifiables = !_envoi && !_brouillonCree;

    return PopScope(
      canPop: !_envoi,
      onPopInvokedWithResult: (sorti, _) {
        if (sorti) _abandonner();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.vendeurNouvellePublication)),
        body: ListView(
          padding: const EdgeInsets.all(Espacements.l),
          children: [
            if (erreur != null) ...[
              BandeauMessage(message: erreur),
              const SizedBox(height: Espacements.l),
            ],
            Text(l10n.vendeurMedias, style: theme.textTheme.titleMedium),
            Text(
              l10n.vendeurPublicationMediasAide,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Espacements.m),
            GrilleMedias(
              medias: _medias,
              maximum: PublicationsVendeurRepository.maxMedias,
              actif: mediasModifiables,
              surAjout: _ajouterMedia,
              surRetrait: (m) => setState(() => _medias.remove(m)),
            ),
            const SizedBox(height: Espacements.xl),
            ChampDropp(
              libelle: l10n.vendeurLegende,
              controleur: _legende,
              capitalisation: TextCapitalization.sentences,
              longueurMax: longueurMaxLegende,
              lignes: 5,
              actionClavier: TextInputAction.newline,
              placeholder: l10n.vendeurLegendeAide,
              actif: !_envoi && !_brouillonCree,
            ),
            const SizedBox(height: Espacements.l),
            Text(l10n.vendeurVisibilite, style: theme.textTheme.labelMedium),
            const SizedBox(height: Espacements.xs),
            _ChoixVisibilite(
              valeur: _visibilite,
              actif: !_envoi && !_brouillonCree,
              surChoix: (v) => setState(() => _visibilite = v),
            ),
            const SizedBox(height: Espacements.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.vendeurProduitsLies(
                      _produitIds.length,
                      PublicationsVendeurRepository.maxProduitsLies,
                    ),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                TextButton.icon(
                  onPressed: _envoi || _brouillonCree ? null : _choisirProduits,
                  icon: const FaIcon(IconesDropp.add, size: 14),
                  label: Text(l10n.vendeurLierProduits),
                ),
              ],
            ),
            for (final p in lies)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: _Vignette(url: p.vignetteUrl),
                title: Text(
                  p.nom,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: _envoi || _brouillonCree
                    ? null
                    : IconButton(
                        tooltip: l10n.vendeurRetirerProduit,
                        onPressed: () =>
                            setState(() => _produitIds.remove(p.id)),
                        icon: const FaIcon(IconesDropp.close, size: 14),
                      ),
              ),
            const SizedBox(height: Espacements.xl),
            if (_progression != null) ...[
              LinearProgressIndicator(value: _progression),
              const SizedBox(height: Espacements.l),
            ],
            BoutonAction(
              libelle: _brouillonCree ? l10n.reessayer : l10n.vendeurPublier,
              enCours: _envoi,
              surAppui: _publier,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoixVisibilite extends StatelessWidget {
  const _ChoixVisibilite({
    required this.valeur,
    required this.actif,
    required this.surChoix,
  });

  final Visibilite valeur;
  final bool actif;
  final ValueChanged<Visibilite> surChoix;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SegmentedButton<Visibilite>(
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
      selected: {valeur},
      onSelectionChanged: actif ? (s) => surChoix(s.first) : null,
    );
  }
}

/// Choix des produits liés (5 au plus, archivés et rejetés exclus).
class _FeuilleProduits extends ConsumerStatefulWidget {
  const _FeuilleProduits({required this.selection});

  final List<String> selection;

  @override
  ConsumerState<_FeuilleProduits> createState() => _FeuilleProduitsState();
}

class _FeuilleProduitsState extends ConsumerState<_FeuilleProduits> {
  late final _choix = List.of(widget.selection);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final etat = ref.watch(mesProduitsProvider);
    final plein =
        _choix.length >= PublicationsVendeurRepository.maxProduitsLies;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      builder: (context, defilement) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Espacements.l),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.vendeurProduitsLies(
                      _choix.length,
                      PublicationsVendeurRepository.maxProduitsLies,
                    ),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, _choix),
                  child: Text(l10n.vendeurValider),
                ),
              ],
            ),
          ),
          Expanded(
            child: switch (etat) {
              AsyncData(:final value) => () {
                final liables = value.where((p) => p.liable).toList();
                if (liables.isEmpty) {
                  return Center(child: Text(l10n.vendeurAucunProduit));
                }
                return ListView.builder(
                  controller: defilement,
                  itemCount: liables.length,
                  itemBuilder: (context, i) {
                    final p = liables[i];
                    final coche = _choix.contains(p.id);
                    return CheckboxListTile(
                      value: coche,
                      onChanged: !coche && plein
                          ? null
                          : (v) => setState(
                              () => v == true
                                  ? _choix.add(p.id)
                                  : _choix.remove(p.id),
                            ),
                      secondary: _Vignette(url: p.vignetteUrl),
                      title: Text(
                        p.nom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  },
                );
              }(),
              AsyncError() => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(mesProduitsProvider),
                  child: Text(l10n.reessayer),
                ),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}

class _Vignette extends StatelessWidget {
  const _Vignette({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.square(
        dimension: 44,
        child: url == null
            ? ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Center(
                  child: FaIcon(IconesDropp.imagesGalery, size: 16),
                ),
              )
            : ImageReseau(url: url),
      ),
    );
  }
}
