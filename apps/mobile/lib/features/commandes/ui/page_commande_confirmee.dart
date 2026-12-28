import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/contexte_l10n.dart';
import '../../../core/router/routes.dart';
import '../../../shared/theme/couleurs_metier.dart';
import '../../../shared/theme/espacements.dart';
import '../../../shared/theme/icons.dart';
import '../../../utils/format.dart';
import '../data/commandes.dart';
import 'commandes_ui.dart';
import 'page_finaliser_commande.dart';

/// « Commande confirmée » : paiement reçu, récapitulatif court et suite.
class PageCommandeConfirmee extends ConsumerWidget {
  const PageCommandeConfirmee({super.key, required this.id, this.initiale});

  final String id;
  final Commande? initiale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = ref.watch(commandeProvider(id)).value ?? initiale;
    final creneau = c?.creneau;

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Espacements.xl),
          children: [
            const SizedBox(height: Espacements.xl),
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: context.couleursMetier.succes,
                child: const FaIcon(
                  IconesDropp.check,
                  size: 40,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: Espacements.xl),
            Text(
              l10n.confirmeeTitre,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: Espacements.s),
            Text(
              l10n.confirmeeTexte,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (c != null) ...[
              const SizedBox(height: Espacements.xl),
              ListTile(
                leading: const FaIcon(IconesDropp.receipt),
                title: Text(formaterPrix(c.montantTotal)),
                subtitle: Text(l10n.confirmeeBoutiques(c.sousCommandes.length)),
              ),
              if (c.adresse != null)
                ListTile(
                  leading: const FaIcon(IconesDropp.location),
                  title: Text(c.adresse!.quartier ?? c.adresse!.ville),
                  subtitle: Text(c.adresse!.lieu),
                ),
              if (creneau != null)
                ListTile(
                  leading: const FaIcon(IconesDropp.truck),
                  title: Text(libelleCreneau(l10n, creneau)),
                ),
            ],
            const SizedBox(height: Espacements.xl),
            FilledButton(
              onPressed: () =>
                  context.pushReplacement(Routes.commande(id), extra: c),
              child: Text(l10n.confirmeeSuivre),
            ),
            const SizedBox(height: Espacements.s),
            TextButton(
              onPressed: () => context.go(Routes.accueil),
              child: Text(l10n.confirmeeContinuer),
            ),
          ],
        ),
      ),
    );
  }
}
