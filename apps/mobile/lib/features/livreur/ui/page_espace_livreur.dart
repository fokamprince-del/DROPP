import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/l10n/contexte_l10n.dart';
import '../../../core/router/routes.dart';
import '../../../shared/theme/couleurs_metier.dart';
import '../../../shared/theme/espacements.dart';
import '../../../shared/theme/icons.dart';
import '../../../shared/theme/rayons.dart';
import '../../../shared/widgets/etat_vide.dart';
import '../../../shared/widgets/messages_erreurs.dart';
import '../../../shared/widgets/vue_erreur.dart';
import '../../../utils/format.dart';
import '../../commandes/ui/libelles_livraison.dart';
import '../../commandes/ui/page_finaliser_commande.dart';
import '../data/missions.dart';

/// Accueil livreur : missions du jour (en cours puis livrées aujourd'hui).
class PageEspaceLivreur extends ConsumerWidget {
  const PageEspaceLivreur({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final missions = ref.watch(missionsDuJourProvider);
    final gains = ref.watch(gainsLivreurProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.livreurEspaceTitre),
        actions: [
          IconButton(
            tooltip: l10n.livreurGainsTitre,
            icon: const FaIcon(IconesDropp.wallet),
            onPressed: () => unawaited(context.push<void>(Routes.gainsLivreur)),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(gainsLivreurProvider)
            ..invalidate(enServiceProvider);
          await ref.refresh(missionsDuJourProvider.future).then((_) {});
        },
        child: missions.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            children: [
              VueErreur(
                erreur: ApiException.depuis(e),
                reessayer: () => ref.invalidate(missionsDuJourProvider),
              ),
            ],
          ),
          data: (liste) {
            final enCours = liste.where((m) => !m.terminee).toList();
            final livrees = liste.where((m) => m.terminee).toList();
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(Espacements.l),
              children: [
                const _InterrupteurService(),
                const SizedBox(height: Espacements.s),
                if (gains != null)
                  _Bandeau(
                    texte: l10n.livreurGainsDuJour(
                      formaterPrix(gains.aujourdhui),
                      livrees.length,
                    ),
                  ),
                const SizedBox(height: Espacements.l),
                if (liste.isEmpty)
                  EtatVide(
                    icone: IconesDropp.solidTruck,
                    titre: l10n.livreurAucuneMission,
                    texte: l10n.livreurAucuneMissionTexte,
                  ),
                for (final m in enCours) _CarteMission(mission: m),
                if (livrees.isNotEmpty) ...[
                  const SizedBox(height: Espacements.m),
                  Text(
                    l10n.livreurLivreesAujourdhui,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: Espacements.s),
                  for (final m in livrees) _CarteMission(mission: m),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// En service / hors service : dit à l'équipe qui peut recevoir une mission.
class _InterrupteurService extends ConsumerStatefulWidget {
  const _InterrupteurService();

  @override
  ConsumerState<_InterrupteurService> createState() =>
      _InterrupteurServiceState();
}

class _InterrupteurServiceState extends ConsumerState<_InterrupteurService> {
  bool _envoi = false;

  Future<void> _changer(bool valeur) async {
    final l10n = context.l10n;
    final messager = ScaffoldMessenger.of(context);
    setState(() => _envoi = true);
    try {
      await ref
          .read(livreurRepositoryProvider)
          .changerService(enService: valeur);
      if (!mounted) return;
      ref.invalidate(enServiceProvider);
      await ref.read(enServiceProvider.future);
    } on ApiException catch (e) {
      messager.showSnackBar(SnackBar(content: Text(messageErreurApi(l10n, e))));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enService = ref.watch(enServiceProvider).value;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      value: enService ?? false,
      onChanged: enService == null || _envoi ? null : _changer,
      title: Text(
        enService ?? false ? l10n.livreurEnService : l10n.livreurHorsService,
      ),
      subtitle: Text(l10n.livreurServiceAide),
    );
  }
}

class _Bandeau extends StatelessWidget {
  const _Bandeau({required this.texte});

  final String texte;

  @override
  Widget build(BuildContext context) {
    final metier = context.couleursMetier;
    return Container(
      padding: const EdgeInsets.all(Espacements.m),
      decoration: BoxDecoration(
        color: metier.succesFond,
        borderRadius: Rayons.borduresCarte,
      ),
      child: Row(
        children: [
          FaIcon(IconesDropp.wallet, size: 18, color: metier.succes),
          const SizedBox(width: Espacements.s),
          Expanded(child: Text(texte)),
        ],
      ),
    );
  }
}

class _CarteMission extends ConsumerWidget {
  const _CarteMission({required this.mission});

  final MissionResume mission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final m = mission;
    final creneau = m.creneau;
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacements.s),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: Rayons.borduresCarte,
        child: InkWell(
          borderRadius: Rayons.borduresCarte,
          onTap: () async {
            await context.push<void>(Routes.mission(m.id));
            ref.invalidate(missionsDuJourProvider);
            ref.invalidate(gainsLivreurProvider);
          },
          child: Container(
            padding: const EdgeInsets.all(Espacements.m),
            decoration: BoxDecoration(
              borderRadius: Rayons.borduresCarte,
              border: Border.all(color: theme.colorScheme.outline),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: FaIcon(
                    m.terminee ? IconesDropp.check : IconesDropp.solidTruck,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: Espacements.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.quartier ?? '—',
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        [
                          l10n.livreurBoutiques(m.nombreBoutiques),
                          l10n.livreurColis(m.nombreColis),
                          if (creneau != null) libelleCreneau(l10n, creneau),
                        ].join(' · '),
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: Espacements.xs),
                      Text(
                        libelleStatutLivraison(l10n, m.statut),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  formaterPrix(m.montantLivreur),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// « Mes gains » (lecture) : en attente de versement, déjà versé.
class PageGainsLivreur extends ConsumerWidget {
  const PageGainsLivreur({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final metier = context.couleursMetier;
    final gains = ref.watch(gainsLivreurProvider);
    final date = DateFormat.yMMMd(l10n.localeName).add_Hm();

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
      appBar: AppBar(title: Text(l10n.livreurGainsTitre)),
      body: gains.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: VueErreur(
            erreur: ApiException.depuis(e),
            reessayer: () => ref.invalidate(gainsLivreurProvider),
          ),
        ),
        data: (g) => RefreshIndicator(
          onRefresh: () => ref.refresh(gainsLivreurProvider.future),
          child: ListView(
            padding: const EdgeInsets.all(Espacements.l),
            children: [
              Row(
                spacing: Espacements.s,
                children: [
                  total(
                    l10n.livreurGainsEnAttente,
                    g.enAttente,
                    metier.attente,
                    metier.attenteFond,
                  ),
                  total(
                    l10n.livreurGainsVerses,
                    g.verse,
                    metier.succes,
                    metier.succesFond,
                  ),
                ],
              ),
              const SizedBox(height: Espacements.m),
              Text(
                l10n.livreurGainsExplication,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Espacements.xl),
              Text(
                l10n.livreurLivraisons(g.livraisons),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: Espacements.s),
              for (final m in g.missions)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: FaIcon(
                    m.verse ? IconesDropp.valide : IconesDropp.timer,
                    color: m.verse ? metier.succes : metier.attente,
                  ),
                  title: Text(m.quartier ?? '—'),
                  subtitle: Text(
                    [
                      if (m.dateLivraison case final d?)
                        date.format(d.toLocal()),
                      m.verse
                          ? l10n.livreurGainVerse
                          : l10n.livreurGainEnAttente,
                    ].join(' · '),
                  ),
                  trailing: Text(
                    formaterPrix(m.montant),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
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
