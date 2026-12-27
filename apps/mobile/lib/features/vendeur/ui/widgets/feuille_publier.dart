import 'dart:async';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/contexte_l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/theme/espacements.dart';
import '../../../../shared/theme/icons.dart';
import '../../../../shared/theme/rayons.dart';

/// Bouton « + » : ouvre « Publier sur DROPP » (produit, publication, story).
class BoutonPublier extends StatelessWidget {
  const BoutonPublier({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.vendeurPublierTitre,
    onPressed: () => unawaited(ouvrirFeuillePublier(context)),
    icon: const FaIcon(IconesDropp.add),
  );
}

/// Feuille « Publier sur DROPP » de la maquette vendeur.
Future<void> ouvrirFeuillePublier(BuildContext context) async {
  final route = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => const _FeuillePublier(),
  );
  if (route != null && context.mounted) {
    unawaited(context.push<void>(route));
  }
}

class _FeuillePublier extends StatelessWidget {
  const _FeuillePublier();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    Widget choix(FaIconData icone, String titre, String texte, String route) =>
        Padding(
          padding: const EdgeInsets.only(bottom: Espacements.s),
          child: Material(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: Rayons.borduresCarte,
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: Rayons.borduresCarte),
              leading: FaIcon(icone, color: theme.colorScheme.primary),
              title: Text(titre, style: theme.textTheme.titleSmall),
              subtitle: Text(texte),
              trailing: const FaIcon(IconesDropp.chevronRigth, size: 16),
              onTap: () => Navigator.pop(context, route),
            ),
          ),
        );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Espacements.l,
          0,
          Espacements.l,
          Espacements.l,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.vendeurPublierTitre, style: theme.textTheme.titleLarge),
            const SizedBox(height: Espacements.l),
            choix(
              IconesDropp.shoppingBasket,
              l10n.vendeurPublierProduit,
              l10n.vendeurPublierProduitTexte,
              Routes.nouveauProduit,
            ),
            choix(
              IconesDropp.imagesGalery,
              l10n.vendeurPublierPublication,
              l10n.vendeurPublierPublicationTexte,
              Routes.nouvellePublication,
            ),
            choix(
              IconesDropp.circleDot,
              l10n.vendeurPublierStory,
              l10n.vendeurPublierStoryTexte,
              Routes.nouvelleStory,
            ),
          ],
        ),
      ),
    );
  }
}
