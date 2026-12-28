import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/api/api_exception.dart';
import '../../../../core/l10n/contexte_l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/theme/espacements.dart';
import '../../../../shared/theme/icons.dart';
import '../../../../shared/theme/rayons.dart';
import '../../../../shared/widgets/bandeau_message.dart';
import '../../../../shared/widgets/etat_vide.dart';
import '../../../../shared/widgets/image_reseau.dart';
import '../../../../shared/widgets/message_temporaire.dart';
import '../../../../shared/widgets/messages_erreurs.dart';
import '../../../../shared/widgets/squelette.dart';
import '../../../../shared/widgets/vue_erreur.dart';
import '../../../../utils/format.dart';
import '../../../catalogue/data/modeles_catalogue.dart';
import '../../data/produits_vendeur.dart';
import '../../domain/validateurs_produit.dart';

String libelleStatutProduit(AppLocalizations l10n, StatutProduit s) =>
    switch (s) {
      StatutProduit.publie => l10n.vendeurStatutPublie,
      StatutProduit.brouillon => l10n.vendeurStatutBrouillon,
      StatutProduit.enTraitement => l10n.vendeurStatutEnTraitement,
      StatutProduit.rejete => l10n.vendeurStatutRejete,
      StatutProduit.archive => l10n.vendeurStatutArchive,
    };

enum _Filtre { enVente, brouillons, archives }

/// « Mes produits » : en vente, brouillons (incomplets) et archivés.
class PageMesProduits extends ConsumerStatefulWidget {
  const PageMesProduits({super.key});

  @override
  ConsumerState<PageMesProduits> createState() => _PageMesProduitsState();
}

class _PageMesProduitsState extends ConsumerState<PageMesProduits> {
  _Filtre _filtre = _Filtre.enVente;

  bool _garder(ProduitVendeur p) => switch (_filtre) {
    _Filtre.enVente => p.statut == StatutProduit.publie,
    _Filtre.brouillons =>
      p.statut == StatutProduit.brouillon ||
          p.statut == StatutProduit.enTraitement ||
          p.statut == StatutProduit.rejete,
    _Filtre.archives => p.statut == StatutProduit.archive,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final etat = ref.watch(mesProduitsProvider);

    final Widget corps = switch (etat) {
      AsyncData(:final value) => () {
        final produits = value.where(_garder).toList();
        if (produits.isEmpty) {
          return ListView(
            children: [
              EtatVide(
                icone: IconesDropp.shoppingBasket,
                titre: l10n.vendeurAucunProduit,
                texte: _filtre == _Filtre.enVente
                    ? l10n.vendeurAucunProduitTexte
                    : null,
              ),
            ],
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(Espacements.l),
          itemCount: produits.length,
          separatorBuilder: (_, _) => const SizedBox(height: Espacements.s),
          itemBuilder: (context, i) => _LigneProduit(produit: produits[i]),
        );
      }(),
      AsyncError(:final error) => Center(
        child: VueErreur(
          erreur: ApiException.depuis(error),
          reessayer: () => ref.invalidate(mesProduitsProvider),
        ),
      ),
      _ => ListView(
        padding: const EdgeInsets.all(Espacements.l),
        children: const [
          Squelette(hauteur: 80, rayon: 16),
          SizedBox(height: Espacements.s),
          Squelette(hauteur: 80, rayon: 16),
          SizedBox(height: Espacements.s),
          Squelette(hauteur: 80, rayon: 16),
        ],
      ),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.vendeurMesProduits)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(context.push<void>(Routes.nouveauProduit)),
        icon: const FaIcon(IconesDropp.add),
        label: Text(l10n.vendeurAjouterProduit),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Espacements.l,
              Espacements.s,
              Espacements.l,
              0,
            ),
            child: SegmentedButton<_Filtre>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: _Filtre.enVente,
                  label: Text(l10n.vendeurFiltreEnVente),
                ),
                ButtonSegment(
                  value: _Filtre.brouillons,
                  label: Text(l10n.vendeurFiltreBrouillons),
                ),
                ButtonSegment(
                  value: _Filtre.archives,
                  label: Text(l10n.vendeurFiltreArchives),
                ),
              ],
              selected: {_filtre},
              onSelectionChanged: (s) => setState(() => _filtre = s.first),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(mesProduitsProvider.future),
              child: corps,
            ),
          ),
        ],
      ),
    );
  }
}

class _LigneProduit extends StatelessWidget {
  const _LigneProduit({required this.produit});

  final ProduitVendeur produit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = produit;
    final vignette = p.vignetteUrl;
    final rupture = p.stockTotal == 0;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: Rayons.borduresCarte,
      child: InkWell(
        borderRadius: Rayons.borduresCarte,
        onTap: () => unawaited(context.push<void>(Routes.produitVendeur(p.id))),
        child: Container(
          padding: const EdgeInsets.all(Espacements.s),
          decoration: BoxDecoration(
            borderRadius: Rayons.borduresCarte,
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Rayons.bouton),
                child: SizedBox.square(
                  dimension: 64,
                  child: vignette == null
                      ? ColoredBox(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Center(
                            child: FaIcon(IconesDropp.imagesGalery),
                          ),
                        )
                      : ImageReseau(url: vignette),
                ),
              ),
              const SizedBox(width: Espacements.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      formaterPrix(p.prixBase),
                      style: theme.textTheme.bodyMedium,
                    ),
                    Text(
                      [
                        libelleStatutProduit(l10n, p.statut),
                        if (rupture)
                          l10n.vendeurRupture
                        else
                          l10n.vendeurEnStock(p.stockTotal),
                      ].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: rupture
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const FaIcon(IconesDropp.chevronRigth, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fiche d'un produit de la boutique : stock de chaque variante, mise en
/// vente (archiver / restaurer) et suppression.
class PageProduitVendeur extends ConsumerStatefulWidget {
  const PageProduitVendeur({super.key, required this.id});

  final String id;

  @override
  ConsumerState<PageProduitVendeur> createState() => _PageProduitVendeurState();
}

class _PageProduitVendeurState extends ConsumerState<PageProduitVendeur> {
  bool _envoi = false;
  String? _erreur;

  ProduitsVendeurRepository get _depot =>
      ref.read(produitsVendeurRepositoryProvider);

  void _rafraichir() {
    ref
      ..invalidate(ficheProduitVendeurProvider(widget.id))
      ..invalidate(mesProduitsProvider);
  }

  Future<void> _action(
    Future<void> Function() action, {
    String? succes,
    bool quitter = false,
  }) async {
    final l10n = context.l10n;
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      await action();
      _rafraichir();
      if (!mounted) return;
      if (succes != null) afficherMessageTemporaire(context, succes);
      if (quitter) context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _erreur = messageErreurApi(l10n, e));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  Future<void> _modifierStock(Variante v) async {
    final l10n = context.l10n;
    final nouveau = await showDialog<int>(
      context: context,
      builder: (context) => _DialogueStock(stockActuel: v.stock),
    );
    if (nouveau == null || nouveau == v.stock || !mounted) return;
    await _action(
      () => _depot.ajusterStock(
        widget.id,
        v.id,
        delta: nouveau - v.stock,
        raison: l10n.vendeurRaisonAjustement,
      ),
      succes: l10n.vendeurStockMisAJour,
    );
  }

  Future<void> _supprimer() async {
    final l10n = context.l10n;
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.vendeurSupprimerProduitTitre),
        content: Text(l10n.vendeurSupprimerProduitTexte),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.annuler),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.supprimer),
          ),
        ],
      ),
    );
    if (confirme != true || !mounted) return;
    await _action(
      () => _depot.supprimer(widget.id),
      succes: l10n.vendeurProduitSupprime,
      quitter: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final etat = ref.watch(ficheProduitVendeurProvider(widget.id));
    final erreur = _erreur;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.vendeurMonProduit),
        actions: [
          if (etat.hasValue)
            IconButton(
              tooltip: l10n.vendeurVoirCommeClient,
              onPressed: etat.value!.statut == StatutProduit.publie
                  ? () =>
                        unawaited(context.push<void>(Routes.produit(widget.id)))
                  : null,
              icon: const FaIcon(IconesDropp.storeFront),
            ),
          IconButton(
            tooltip: l10n.supprimer,
            onPressed: _envoi || !etat.hasValue ? null : _supprimer,
            icon: const FaIcon(IconesDropp.delete),
          ),
        ],
      ),
      body: switch (etat) {
        AsyncData(:final value) => RefreshIndicator(
          onRefresh: () =>
              ref.refresh(ficheProduitVendeurProvider(widget.id).future),
          child: ListView(
            padding: const EdgeInsets.all(Espacements.l),
            children: [
              if (erreur != null) ...[
                BandeauMessage(message: erreur),
                const SizedBox(height: Espacements.l),
              ],
              _Apercu(fiche: value),
              const SizedBox(height: Espacements.l),
              if (value.statut == StatutProduit.brouillon)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espacements.l),
                  child: BandeauMessage(
                    message: l10n.vendeurBrouillonAide,
                    erreur: false,
                  ),
                ),
              Text(
                l10n.vendeurStockEtVariantes,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: Espacements.s),
              for (final v in value.produit.variantes)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(v.nom ?? l10n.vendeurVarianteStandard),
                  subtitle: Text(formaterPrix(value.produit.prixDe(v))),
                  trailing: TextButton.icon(
                    onPressed: _envoi ? null : () => _modifierStock(v),
                    icon: const FaIcon(IconesDropp.slider, size: 14),
                    label: Text(
                      v.stock == 0
                          ? l10n.vendeurRupture
                          : l10n.vendeurEnStock(v.stock),
                    ),
                  ),
                ),
              const SizedBox(height: Espacements.xl),
              if (value.statut == StatutProduit.archive)
                FilledButton.icon(
                  onPressed: _envoi
                      ? null
                      : () => _action(
                          () => _depot.restaurer(widget.id),
                          succes: l10n.vendeurProduitRestaure,
                        ),
                  icon: const FaIcon(IconesDropp.unlock, size: 16),
                  label: Text(l10n.vendeurRestaurer),
                )
              else if (value.statut != StatutProduit.rejete)
                OutlinedButton.icon(
                  onPressed: _envoi
                      ? null
                      : () => _action(
                          () => _depot.archiver(widget.id),
                          succes: l10n.vendeurProduitArchive,
                        ),
                  icon: const FaIcon(IconesDropp.lock, size: 16),
                  label: Text(l10n.vendeurArchiver),
                ),
              const SizedBox(height: Espacements.xs),
              Text(
                value.statut == StatutProduit.archive
                    ? l10n.vendeurRestaurerAide
                    : l10n.vendeurArchiverAide,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        AsyncError(:final error) => Center(
          child: VueErreur(
            erreur: ApiException.depuis(error),
            reessayer: _rafraichir,
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Apercu extends StatelessWidget {
  const _Apercu({required this.fiche});

  final FicheProduitVendeur fiche;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = fiche.produit;
    final images = p.medias.where((m) => !m.estVideo).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (p.medias.isNotEmpty)
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: p.medias.length,
              separatorBuilder: (_, _) => const SizedBox(width: Espacements.s),
              itemBuilder: (context, i) {
                final m = p.medias[i];
                return ClipRRect(
                  borderRadius: Rayons.borduresCarte,
                  child: SizedBox.square(
                    dimension: 120,
                    child: m.estVideo
                        ? ColoredBox(
                            color: theme.colorScheme.inverseSurface,
                            child: Center(
                              child: FaIcon(
                                IconesDropp.play,
                                color: theme.colorScheme.onInverseSurface,
                              ),
                            ),
                          )
                        : ImageReseau(url: m.url),
                  ),
                );
              },
            ),
          ),
        if (images.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Espacements.s),
            child: BandeauMessage(message: l10n.vendeurProduitImageRequise),
          ),
        const SizedBox(height: Espacements.m),
        Text(p.nom, style: theme.textTheme.titleLarge),
        Text(
          '${formaterPrix(p.prixBase)} · ${libelleStatutProduit(l10n, fiche.statut)}',
          style: theme.textTheme.bodyMedium,
        ),
        if (p.description != null) ...[
          const SizedBox(height: Espacements.s),
          Text(p.description!, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }
}

class _DialogueStock extends StatefulWidget {
  const _DialogueStock({required this.stockActuel});

  final int stockActuel;

  @override
  State<_DialogueStock> createState() => _DialogueStockState();
}

class _DialogueStockState extends State<_DialogueStock> {
  late final _controleur = TextEditingController(text: '${widget.stockActuel}');

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  int? get _valeur {
    final v = int.tryParse(_controleur.text.trim());
    return v == null || v < 0 || v > stockMax ? null : v;
  }

  void _changer(int delta) {
    final v = (_valeur ?? widget.stockActuel) + delta;
    if (v < 0 || v > stockMax) return;
    setState(() => _controleur.text = '$v');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.vendeurModifierStock),
      content: Row(
        children: [
          IconButton.outlined(
            tooltip: l10n.vendeurRetirerUn,
            onPressed: () => _changer(-1),
            icon: const Icon(Icons.remove),
          ),
          Expanded(
            child: TextField(
              controller: _controleur,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 6,
              decoration: const InputDecoration(counterText: ''),
              onChanged: (_) => setState(() {}),
            ),
          ),
          IconButton.outlined(
            tooltip: l10n.vendeurAjouterUn,
            onPressed: () => _changer(1),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.annuler),
        ),
        TextButton(
          onPressed: _valeur == null
              ? null
              : () => Navigator.pop(context, _valeur),
          child: Text(l10n.enregistrer),
        ),
      ],
    );
  }
}
