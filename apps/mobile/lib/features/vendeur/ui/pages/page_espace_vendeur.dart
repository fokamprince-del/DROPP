import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/session.dart';
import '../../../../core/l10n/contexte_l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/theme/espacements.dart';
import '../../../../shared/theme/icons.dart';
import '../../../../shared/theme/rayons.dart';
import '../../data/produits_vendeur.dart';
import '../../data/ventes_vendeur.dart';
import '../widgets/feuille_publier.dart';

/// Accueil de l'espace vendeur : « Publier sur DROPP », produits, boutique.
/// Les commandes payées à confirmer portent une pastille.
class PageEspaceVendeur extends ConsumerWidget {
  const PageEspaceVendeur({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final utilisateur = ref.watch(utilisateurConnecteProvider);
    final produits = ref.watch(mesProduitsProvider);
    final enVente = produits.value
        ?.where((p) => p.statut == StatutProduit.publie)
        .length;
    final aConfirmer = ref.watch(ventesAConfirmerProvider).value ?? 0;
    final ruptures = produits.value
        ?.where((p) => p.statut == StatutProduit.publie && p.stockTotal == 0)
        .length;

    Widget tuile(
      FaIconData icone,
      String titre,
      String? sousTitre,
      VoidCallback surTouche, {
      int pastille = 0,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: Espacements.s),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: Rayons.borduresCarte,
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: Rayons.borduresCarte,
            side: BorderSide(color: theme.colorScheme.outline),
          ),
          leading: FaIcon(icone, color: theme.colorScheme.primary),
          title: Text(titre, style: theme.textTheme.titleSmall),
          subtitle: sousTitre == null ? null : Text(sousTitre),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (pastille > 0)
                Badge(
                  label: Text('$pastille'),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
              const SizedBox(width: Espacements.s),
              const FaIcon(IconesDropp.chevronRigth, size: 16),
            ],
          ),
          onTap: surTouche,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.vendeurEspaceTitre),
        actions: const [BoutonPublier()],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(ventesAConfirmerProvider);
          await ref.refresh(mesProduitsProvider.future).then((_) {});
        },
        child: ListView(
          padding: const EdgeInsets.all(Espacements.l),
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => unawaited(ouvrirFeuillePublier(context)),
              icon: const FaIcon(IconesDropp.add, size: 18),
              label: Text(l10n.vendeurPublierTitre),
            ),
            const SizedBox(height: Espacements.xl),
            tuile(
              IconesDropp.receipt,
              l10n.ventesTitre,
              aConfirmer > 0 ? l10n.vendeurNombreAConfirmer(aConfirmer) : null,
              () async {
                await context.push<void>(Routes.ventes);
                ref.invalidate(ventesAConfirmerProvider);
              },
              pastille: aConfirmer,
            ),
            tuile(
              IconesDropp.wallet,
              l10n.argentTitre,
              null,
              () => unawaited(context.push<void>(Routes.monArgent)),
            ),
            tuile(
              IconesDropp.shoppingBasket,
              l10n.vendeurMesProduits,
              enVente == null
                  ? null
                  : [
                      l10n.vendeurNombreEnVente(enVente),
                      if (ruptures != null && ruptures > 0)
                        l10n.vendeurNombreRuptures(ruptures),
                    ].join(' · '),
              () => unawaited(context.push<void>(Routes.mesProduits)),
            ),
            if (utilisateur != null)
              tuile(
                IconesDropp.storeFront,
                l10n.vendeurVoirMaBoutique,
                null,
                () => unawaited(
                  context.push<void>(Routes.boutique(utilisateur.id)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
