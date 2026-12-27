import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/api/api_exception.dart';
import '../../../../core/l10n/contexte_l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/theme/couleurs_metier.dart';
import '../../../../shared/theme/espacements.dart';
import '../../../../shared/theme/icons.dart';
import '../../../../shared/theme/rayons.dart';
import '../../../../shared/widgets/etat_vide.dart';
import '../../../../shared/widgets/liste_paginee.dart';
import '../../../../shared/widgets/message_temporaire.dart';
import '../../../../shared/widgets/messages_erreurs.dart';
import '../../../../shared/widgets/vue_erreur.dart';
import '../../../../utils/format.dart';
import '../../../commandes/data/commandes.dart';
import '../../../commandes/ui/commandes_ui.dart';
import '../../../commandes/ui/page_finaliser_commande.dart';
import '../../data/ventes_vendeur.dart';

/// Temps restant avant `echeance`, rafraîchi chaque minute (`null` si passé).
class _Restant extends StatefulWidget {
  const _Restant({required this.echeance, required this.builder});

  final DateTime echeance;
  final Widget Function(BuildContext, Duration?) builder;

  @override
  State<_Restant> createState() => _RestantState();
}

class _RestantState extends State<_Restant> {
  late final Timer _minuterie;

  @override
  void initState() {
    super.initState();
    _minuterie = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _minuterie.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reste = widget.echeance.difference(DateTime.now());
    return widget.builder(context, reste.isNegative ? null : reste);
  }
}

String _date(BuildContext context, DateTime d) =>
    DateFormat.yMMMd(context.l10n.localeName).add_Hm().format(d.toLocal());

String _formaterRestant(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  return h > 0 ? '${h}h${m.toString().padLeft(2, '0')}' : '$m min';
}

/// « Commandes à traiter » : ventes payées, les plus récentes en premier.
/// Les commandes à confirmer portent le temps restant.
class PageVentes extends ConsumerStatefulWidget {
  const PageVentes({super.key});

  @override
  ConsumerState<PageVentes> createState() => _PageVentesState();
}

class _PageVentesState extends ConsumerState<PageVentes> {
  bool _aConfirmerSeulement = true;
  int _generation = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final depot = ref.watch(ventesRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.ventesTitre)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Espacements.l,
              Espacements.s,
              Espacements.l,
              Espacements.s,
            ),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: true, label: Text(l10n.ventesAConfirmer)),
                ButtonSegment(value: false, label: Text(l10n.ventesToutes)),
              ],
              selected: {_aConfirmerSeulement},
              onSelectionChanged: (s) => setState(() {
                _aConfirmerSeulement = s.first;
                _generation++;
              }),
            ),
          ),
          Expanded(
            child: ListePaginee<Vente>(
              key: ValueKey((_aConfirmerSeulement, _generation)),
              charger: (page) => depot.lister(
                page,
                statut: _aConfirmerSeulement ? StatutCommande.nouvelle : null,
              ),
              elementBuilder: (context, vente, _) => _CarteVente(
                vente: vente,
                surRetour: () => setState(() => _generation++),
              ),
              vide: EtatVide(
                icone: IconesDropp.receipt,
                titre: _aConfirmerSeulement
                    ? l10n.ventesVideAConfirmer
                    : l10n.ventesVide,
                texte: l10n.ventesVideTexte,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CarteVente extends ConsumerWidget {
  const _CarteVente({required this.vente, required this.surRetour});

  final Vente vente;
  final VoidCallback surRetour;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final echeance = vente.dateLimiteConfirmation;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Espacements.l,
        vertical: Espacements.xs,
      ),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: Rayons.borduresCarte,
        child: InkWell(
          borderRadius: Rayons.borduresCarte,
          onTap: () async {
            await context.push<void>(Routes.vente(vente.id));
            ref.invalidate(ventesAConfirmerProvider);
            surRetour();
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
                  radius: 24,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: FaIcon(
                    IconesDropp.receipt,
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
                        vente.clientNom.isEmpty
                            ? l10n.ventesClient
                            : vente.clientNom,
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        [
                          l10n.ventesArticles(vente.nombreArticles),
                          ?vente.quartier,
                        ].join(' · '),
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: Espacements.xs),
                      if (vente.aConfirmer && echeance != null)
                        _Restant(
                          echeance: echeance,
                          builder: (context, reste) => Text(
                            reste == null
                                ? l10n.ventesDelaiDepasse
                                : l10n.ventesRestant(_formaterRestant(reste)),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: context.couleursMetier.attente,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        PastilleStatut(statut: vente.statut),
                    ],
                  ),
                ),
                Text(
                  formaterPrix(vente.montantNetVendeur),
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

/// Détail d'une vente : articles, livraison, ce que la boutique reçoit,
/// et « Confirmer » / « Refuser » tant que le délai court.
class PageVente extends ConsumerStatefulWidget {
  const PageVente({super.key, required this.id});

  final String id;

  @override
  ConsumerState<PageVente> createState() => _PageVenteState();
}

class _PageVenteState extends ConsumerState<PageVente> {
  bool _envoi = false;

  Future<void> _agir(Future<Vente> Function() action, String succes) async {
    final l10n = context.l10n;
    setState(() => _envoi = true);
    try {
      await action();
      ref.invalidate(venteProvider(widget.id));
      ref.invalidate(ventesAConfirmerProvider);
      ref.invalidate(argentVendeurProvider);
      if (mounted) afficherMessageTemporaire(context, succes);
    } on ApiException catch (e) {
      ref.invalidate(venteProvider(widget.id));
      if (mounted) {
        afficherMessageTemporaire(
          context,
          messageErreurApi(
            l10n,
            e,
            specifiques: {
              TypeErreurApi.conflit: l10n.venteDejaTraitee,
              TypeErreurApi.expire: l10n.ventesDelaiDepasse,
            },
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  Future<void> _confirmer() async {
    final l10n = context.l10n;
    final depot = ref.read(ventesRepositoryProvider);
    await _agir(() => depot.confirmer(widget.id), l10n.venteConfirmee);
  }

  Future<void> _refuser() async {
    final l10n = context.l10n;
    final depot = ref.read(ventesRepositoryProvider);
    final motif = await showDialog<String>(
      context: context,
      builder: (context) => const _DialogueRefus(),
    );
    if (motif == null || !mounted) return;
    await _agir(() => depot.refuser(widget.id, motif), l10n.venteRefusee);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final asynchrone = ref.watch(venteProvider(widget.id));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.venteTitre)),
      body: asynchrone.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: VueErreur(
            erreur: ApiException.depuis(e),
            reessayer: () => ref.invalidate(venteProvider(widget.id)),
          ),
        ),
        data: (v) {
          final echeance = v.dateLimiteConfirmation;
          final creneau = v.creneau;
          Widget ligneMontant(
            String libelle,
            num montant, {
            bool fort = false,
          }) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(child: Text(libelle)),
                Text(
                  formaterPrix(montant),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: fort ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
          return ListView(
            padding: const EdgeInsets.all(Espacements.l),
            children: [
              Row(
                children: [
                  PastilleStatut(statut: v.statut),
                  const Spacer(),
                  Text(
                    _date(context, v.dateCreation),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              if (v.aConfirmer && echeance != null) ...[
                const SizedBox(height: Espacements.m),
                _Restant(
                  echeance: echeance,
                  builder: (context, reste) => _Bandeau(
                    texte: reste == null
                        ? l10n.ventesDelaiDepasse
                        : l10n.venteAConfirmerAvant(_formaterRestant(reste)),
                  ),
                ),
              ],
              if (v.motifRefus != null) ...[
                const SizedBox(height: Espacements.m),
                _Bandeau(texte: l10n.venteMotifRefus(v.motifRefus!)),
              ],
              const SizedBox(height: Espacements.l),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const FaIcon(IconesDropp.user),
                title: Text(
                  v.clientNom.isEmpty ? l10n.ventesClient : v.clientNom,
                ),
                subtitle: Text(
                  [
                    ?v.quartier,
                    if (creneau != null) libelleCreneau(l10n, creneau),
                  ].join(' · '),
                ),
              ),
              const Divider(),
              for (final l in v.lignes)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.nom),
                  subtitle: Text([?l.variante, '× ${l.quantite}'].join(' · ')),
                  trailing: Text(formaterPrix(l.total)),
                ),
              if (v.statut == StatutCommande.enCours &&
                  v.lignes.any((l) => l.etiquette != null)) ...[
                const SizedBox(height: Espacements.s),
                _Etiquettes(lignes: v.lignes),
              ],
              const Divider(),
              ligneMontant(l10n.panierSousTotal, v.sousTotal),
              ligneMontant(l10n.venteCommission, -v.montantCommission),
              ligneMontant(l10n.venteNet, v.montantNetVendeur, fort: true),
              const SizedBox(height: Espacements.s),
              Text(
                l10n.venteSequestreTexte,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (v.aConfirmer) ...[
                const SizedBox(height: Espacements.xl),
                FilledButton(
                  onPressed: _envoi ? null : _confirmer,
                  child: Text(l10n.venteConfirmer),
                ),
                const SizedBox(height: Espacements.s),
                OutlinedButton(
                  onPressed: _envoi ? null : _refuser,
                  child: Text(l10n.venteRefuser),
                ),
              ],
            ],
          );
        },
      ),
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
        color: metier.attenteFond,
        borderRadius: Rayons.borduresCarte,
      ),
      child: Row(
        children: [
          FaIcon(IconesDropp.timer, size: 18, color: metier.attente),
          const SizedBox(width: Espacements.s),
          Expanded(child: Text(texte)),
        ],
      ),
    );
  }
}

/// Motif obligatoire : il est montré au client avec son remboursement.
class _DialogueRefus extends StatefulWidget {
  const _DialogueRefus();

  @override
  State<_DialogueRefus> createState() => _DialogueRefusState();
}

class _DialogueRefusState extends State<_DialogueRefus> {
  static const _motifsRapides = ['rupture', 'indisponible', 'zone'];
  final _motif = TextEditingController();

  @override
  void dispose() {
    _motif.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String libelle(String cle) => switch (cle) {
      'rupture' => l10n.refusMotifRupture,
      'indisponible' => l10n.refusMotifIndisponible,
      _ => l10n.refusMotifZone,
    };
    return AlertDialog(
      title: Text(l10n.venteRefuserTitre),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.venteRefuserTexte),
            const SizedBox(height: Espacements.m),
            Wrap(
              spacing: Espacements.s,
              runSpacing: Espacements.s,
              children: [
                for (final m in _motifsRapides)
                  ActionChip(
                    label: Text(libelle(m)),
                    onPressed: () => setState(() => _motif.text = libelle(m)),
                  ),
              ],
            ),
            const SizedBox(height: Espacements.m),
            TextField(
              controller: _motif,
              maxLength: 500,
              maxLines: 3,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.venteMotif),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.annuler),
        ),
        FilledButton(
          onPressed: _motif.text.trim().length < 3
              ? null
              : () => Navigator.pop(context, _motif.text.trim()),
          child: Text(l10n.venteRefuser),
        ),
      ],
    );
  }
}

/// Étiquettes QR à coller sur chaque article avant la collecte : le livreur
/// les scanne chez la boutique, au hub et chez le client.
class _Etiquettes extends StatelessWidget {
  const _Etiquettes({required this.lignes});

  final List<LigneCommande> lignes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(Espacements.m),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: Rayons.borduresCarte,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.venteEtiquettesTitre, style: theme.textTheme.titleSmall),
          const SizedBox(height: Espacements.xs),
          Text(l10n.venteEtiquettesTexte, style: theme.textTheme.bodySmall),
          const SizedBox(height: Espacements.m),
          for (final l in lignes)
            if (l.etiquette case final e?)
              Padding(
                padding: const EdgeInsets.only(bottom: Espacements.m),
                child: Row(
                  children: [
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(4),
                      child: QrImageView(
                        data: e.code,
                        size: 96,
                        padding: EdgeInsets.zero,
                        semanticsLabel: e.code,
                      ),
                    ),
                    const SizedBox(width: Espacements.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SelectableText(
                            e.code,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          Text(
                            [l.nom, ?l.variante, '× ${l.quantite}'].join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
