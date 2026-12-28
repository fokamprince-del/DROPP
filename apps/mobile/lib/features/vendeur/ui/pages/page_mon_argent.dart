import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/api_exception.dart';
import '../../../../core/l10n/contexte_l10n.dart';
import '../../../../shared/theme/couleurs_metier.dart';
import '../../../../shared/theme/espacements.dart';
import '../../../../shared/theme/icons.dart';
import '../../../../shared/theme/rayons.dart';
import '../../../../shared/widgets/etat_vide.dart';
import '../../../../shared/widgets/vue_erreur.dart';
import '../../../../utils/format.dart';
import '../../data/ventes_vendeur.dart';

String _jour(BuildContext context, DateTime d) =>
    DateFormat.yMMMd(context.l10n.localeName).format(d.toLocal());

/// « Mon argent » (lecture seule) : argent en séquestre, libéré, remboursé,
/// versé, et les derniers mouvements.
class PageMonArgent extends ConsumerWidget {
  const PageMonArgent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final metier = context.couleursMetier;
    final argent = ref.watch(argentVendeurProvider);

    Widget total(String libelle, num montant, Color couleur, Color fond) =>
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(Espacements.m),
            decoration: BoxDecoration(
              color: fond,
              borderRadius: Rayons.borduresCarte,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(libelle, style: theme.textTheme.labelMedium),
                const SizedBox(height: Espacements.xs),
                Text(
                  formaterPrix(montant),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: couleur,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.argentTitre)),
      body: argent.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: VueErreur(
            erreur: ApiException.depuis(e),
            reessayer: () => ref.invalidate(argentVendeurProvider),
          ),
        ),
        data: (a) => RefreshIndicator(
          onRefresh: () => ref.refresh(argentVendeurProvider.future),
          child: ListView(
            padding: const EdgeInsets.all(Espacements.l),
            children: [
              Row(
                spacing: Espacements.s,
                children: [
                  total(
                    l10n.argentEnSequestre,
                    a.enSequestre,
                    metier.attente,
                    metier.attenteFond,
                  ),
                  total(
                    l10n.argentLibere,
                    a.libere,
                    metier.succes,
                    metier.succesFond,
                  ),
                ],
              ),
              const SizedBox(height: Espacements.m),
              Text(
                l10n.argentExplication,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (a.commissionTotale > 0 || a.rembourse > 0 || a.verse > 0) ...[
                const SizedBox(height: Espacements.s),
                Text(
                  [
                    if (a.verse > 0) l10n.argentVerse(formaterPrix(a.verse)),
                    l10n.argentCommission(formaterPrix(a.commissionTotale)),
                    if (a.rembourse > 0)
                      l10n.argentRembourse(formaterPrix(a.rembourse)),
                  ].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: Espacements.xl),
              Text(l10n.argentMouvements, style: theme.textTheme.titleMedium),
              const SizedBox(height: Espacements.s),
              if (a.mouvements.isEmpty)
                EtatVide(
                  icone: IconesDropp.wallet,
                  titre: l10n.argentVide,
                  texte: l10n.argentVideTexte,
                )
              else
                for (final m in a.mouvements)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: FaIcon(
                      switch (m.statut) {
                        'LIBERE' => IconesDropp.valide,
                        'REMBOURSE' => IconesDropp.ban,
                        _ => IconesDropp.lock,
                      },
                      color: switch (m.statut) {
                        'LIBERE' => metier.succes,
                        'REMBOURSE' => metier.erreur,
                        _ => metier.attente,
                      },
                    ),
                    title: Text(switch (m.statut) {
                      'LIBERE' =>
                        m.dateVersement == null
                            ? l10n.argentStatutLibere
                            : l10n.argentStatutVerse,
                      'REMBOURSE' => l10n.argentStatutRembourse,
                      _ => l10n.argentStatutSequestre,
                    }),
                    subtitle: Text(
                      m.statut == 'BLOQUE' && m.dateLiberation != null
                          ? l10n.argentLiberationPrevue(
                              _jour(context, m.dateLiberation!),
                            )
                          : _jour(context, m.dateVersement ?? m.date),
                    ),
                    trailing: Text(
                      formaterPrix(m.montantNet),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        decoration: m.statut == 'REMBOURSE'
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
