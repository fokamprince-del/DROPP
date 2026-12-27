import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/l10n/contexte_l10n.dart';
import '../../../core/router/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/couleurs_metier.dart';
import '../../../shared/theme/espacements.dart';
import '../../../shared/theme/icons.dart';
import '../../../shared/theme/rayons.dart';
import '../../../shared/widgets/appeler.dart';
import '../../../shared/widgets/message_temporaire.dart';
import '../../../shared/widgets/messages_erreurs.dart';
import '../../../shared/widgets/vue_erreur.dart';
import '../../../utils/format.dart';
import '../../commandes/data/commandes.dart';
import '../../commandes/ui/libelles_livraison.dart';
import '../../commandes/ui/page_finaliser_commande.dart';
import '../data/missions.dart';

/// Prochaine action du livreur sur la mission, d'après l'état des colis.
enum ActionMission { attendre, collecter, deposer, scannerRemise, code, fini }

ActionMission prochaineAction(Mission m) {
  if (m.livree || m.statut == StatutLivraison.annulee) {
    return ActionMission.fini;
  }
  if (m.colis.any((c) => c.etat == EtatArticle.aCollecter)) {
    return ActionMission.collecter;
  }
  if (m.colis.any((c) => c.etat == EtatArticle.collecte)) {
    return ActionMission.deposer;
  }
  // Tout est au hub, mais une boutique n'a pas encore confirmé.
  if (!m.tousAu(EtatArticle.auHub)) return ActionMission.attendre;
  if (m.colis.any((c) => c.etat == EtatArticle.auHub)) {
    return ActionMission.scannerRemise;
  }
  return ActionMission.code;
}

/// Tournée d'une mission : collecte chez chaque boutique, hub, remise.
class PageMission extends ConsumerWidget {
  const PageMission({super.key, required this.id});

  final String id;

  Future<void> _scanner(
    BuildContext context,
    WidgetRef ref,
    EtapeScan e,
  ) async {
    await context.push<void>(
      Uri(
        path: Routes.scanMission(id),
        queryParameters: {'etape': e.valeur},
      ).toString(),
    );
    ref.invalidate(missionProvider(id));
  }

  Future<void> _code(BuildContext context, WidgetRef ref, Mission m) async {
    final livree = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DialogueCode(mission: m),
    );
    ref.invalidate(missionProvider(id));
    if (livree == true && context.mounted) {
      afficherMessageTemporaire(context, context.l10n.livreurRemiseReussie);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final etat = ref.watch(missionProvider(id));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.livreurTourneeTitre)),
      body: etat.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: VueErreur(
            erreur: ApiException.depuis(e),
            reessayer: () => ref.invalidate(missionProvider(id)),
          ),
        ),
        data: (m) {
          final action = prochaineAction(m);
          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref.refresh(missionProvider(id).future),
                  child: ListView(
                    padding: const EdgeInsets.all(Espacements.l),
                    children: [
                      _EnTete(mission: m),
                      const SizedBox(height: Espacements.l),
                      _Etape(
                        numero: 1,
                        titre: l10n.livreurEtapeCollecte,
                        faite: m.tousAu(EtatArticle.collecte),
                        enCours: action == ActionMission.collecter,
                        children: [
                          for (final a in m.collectes) _ArretBoutique(arret: a),
                        ],
                      ),
                      _Etape(
                        numero: 2,
                        titre: l10n.livreurEtapeHub,
                        faite: m.tousAu(EtatArticle.auHub),
                        enCours: action == ActionMission.deposer,
                        children: [
                          _Ligne(
                            icone: IconesDropp.hub,
                            titre: m.hubNom,
                            sousTitre: m.hubAdresse,
                          ),
                        ],
                      ),
                      _Etape(
                        numero: 3,
                        titre: l10n.livreurEtapeRemise,
                        faite: m.livree,
                        enCours:
                            action == ActionMission.scannerRemise ||
                            action == ActionMission.code,
                        children: [_ArretClient(mission: m)],
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(Espacements.l),
                  child: _BoutonAction(
                    action: action,
                    surScan: (e) => _scanner(context, ref, e),
                    surCode: () => _code(context, ref, m),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BoutonAction extends StatelessWidget {
  const _BoutonAction({
    required this.action,
    required this.surScan,
    required this.surCode,
  });

  final ActionMission action;
  final ValueChanged<EtapeScan> surScan;
  final VoidCallback surCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget scan(String libelle, EtapeScan e) => FilledButton.icon(
      onPressed: () => surScan(e),
      icon: const FaIcon(IconesDropp.qrCode, size: 18),
      label: Text(libelle),
    );
    return switch (action) {
      ActionMission.collecter => scan(
        l10n.livreurScannerCollecte,
        EtapeScan.collecte,
      ),
      ActionMission.deposer => scan(l10n.livreurScannerHub, EtapeScan.hub),
      ActionMission.scannerRemise => scan(
        l10n.livreurScannerRemise,
        EtapeScan.remise,
      ),
      ActionMission.code => FilledButton.icon(
        onPressed: surCode,
        icon: const FaIcon(IconesDropp.clavier, size: 18),
        label: Text(l10n.livreurSaisirCode),
      ),
      ActionMission.attendre => FilledButton(
        onPressed: null,
        child: Text(l10n.livreurAttenteVendeur),
      ),
      ActionMission.fini => FilledButton.icon(
        onPressed: null,
        icon: const FaIcon(IconesDropp.check, size: 18),
        label: Text(l10n.livraisonLivree),
      ),
    };
  }
}

class _EnTete extends StatelessWidget {
  const _EnTete({required this.mission});

  final Mission mission;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final m = mission;
    final restants = m.colis.where((c) => c.etat != EtatArticle.remis).length;
    return Container(
      padding: const EdgeInsets.all(Espacements.m),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: Rayons.borduresCarte,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  libelleStatutLivraison(l10n, m.statut),
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  [
                    l10n.livreurColis(m.colis.length),
                    if (!m.livree) l10n.livreurColisRestants(restants),
                    if (m.creneau case final c?) libelleCreneau(l10n, c),
                  ].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            formaterPrix(m.montantLivreur),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Etape extends StatelessWidget {
  const _Etape({
    required this.numero,
    required this.titre,
    required this.faite,
    required this.enCours,
    required this.children,
  });

  final int numero;
  final String titre;
  final bool faite;
  final bool enCours;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final schema = theme.colorScheme;
    final couleur = faite
        ? context.couleursMetier.succes
        : enCours
        ? schema.primary
        : schema.outline;
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacements.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: couleur,
                child: faite
                    ? const FaIcon(
                        IconesDropp.check,
                        size: 12,
                        color: Colors.white,
                      )
                    : Text(
                        '$numero',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(width: Espacements.s),
              Text(
                titre,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: enCours ? schema.primary : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: Espacements.s),
          ...children,
        ],
      ),
    );
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne({
    required this.icone,
    required this.titre,
    this.sousTitre,
    this.telephone,
  });

  final FaIconData icone;
  final String titre;
  final String? sousTitre;
  final String? telephone;

  @override
  Widget build(BuildContext context) {
    final tel = telephone;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: FaIcon(icone, color: Theme.of(context).colorScheme.primary),
      title: Text(titre),
      subtitle: sousTitre == null || sousTitre!.isEmpty
          ? null
          : Text(sousTitre!),
      trailing: tel == null
          ? null
          : IconButton(
              tooltip: context.l10n.livreurAppeler,
              icon: const FaIcon(IconesDropp.appeler, size: 18),
              onPressed: () => unawaited(appeler(tel)),
            ),
    );
  }
}

class _ArretBoutique extends StatelessWidget {
  const _ArretBoutique({required this.arret});

  final ArretCollecte arret;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = arret;
    return Container(
      margin: const EdgeInsets.only(bottom: Espacements.s),
      padding: const EdgeInsets.symmetric(horizontal: Espacements.m),
      decoration: BoxDecoration(
        borderRadius: Rayons.borduresCarte,
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Column(
        children: [
          _Ligne(
            icone: IconesDropp.storeFront,
            titre: a.boutiqueNom ?? '—',
            sousTitre: [?a.quartier, ?a.ville].join(', '),
            telephone: a.telephone,
          ),
          if (!a.venteConfirmee)
            Padding(
              padding: const EdgeInsets.only(bottom: Espacements.m),
              child: Text(
                l10n.livreurVenteNonConfirmee,
                style: TextStyle(color: context.couleursMetier.attente),
              ),
            ),
          for (final c in a.colis) LigneColis(colis: c),
        ],
      ),
    );
  }
}

/// Un colis et son avancement (utilisé aussi sur l'écran de scan).
class LigneColis extends StatelessWidget {
  const LigneColis({super.key, required this.colis});

  final Colis colis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = colis;
    final fait = c.etat == EtatArticle.remis;
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacements.s),
      child: Row(
        children: [
          FaIcon(
            IconesDropp.qrCode,
            size: 14,
            color: fait
                ? context.couleursMetier.succes
                : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: Espacements.s),
          Expanded(
            child: Text(
              ['${c.quantite} × ${c.nom}', ?c.variante].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
          ),
          Text(
            '${c.code} · ${libelleEtatArticle(l10n, c.etat)}',
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _ArretClient extends StatelessWidget {
  const _ArretClient({required this.mission});

  final Mission mission;

  @override
  Widget build(BuildContext context) {
    final m = mission;
    final a = m.adresse;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Ligne(
          icone: IconesDropp.user,
          titre: m.clientNom.isEmpty ? '—' : m.clientNom,
          sousTitre: m.clientTelephone,
          telephone: m.livree ? null : m.clientTelephone,
        ),
        if (a != null)
          _Ligne(
            icone: IconesDropp.location,
            titre: [?a.quartier, a.ville].join(', '),
            sousTitre: [
              a.lieu,
              if (a.indications case final i? when i.isNotEmpty) i,
            ].join('\n'),
          ),
      ],
    );
  }
}

/// Code à 4 chiffres donné par le client. Renvoie `true` si la commande
/// est livrée.
class _DialogueCode extends ConsumerStatefulWidget {
  const _DialogueCode({required this.mission});

  final Mission mission;

  @override
  ConsumerState<_DialogueCode> createState() => _DialogueCodeState();
}

class _DialogueCodeState extends ConsumerState<_DialogueCode> {
  final _code = TextEditingController();
  bool _envoi = false;
  String? _erreur;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _valider() async {
    final l10n = context.l10n;
    if (_code.text.length != 4 || _envoi) return;
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      await ref
          .read(livreurRepositoryProvider)
          .remettre(widget.mission.id, _code.text);
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _code.clear();
        _erreur = _messageCode(l10n, e);
      });
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  static String _messageCode(AppLocalizations l10n, ApiException e) =>
      messageErreurApi(
        l10n,
        e,
        specifiques: {
          TypeErreurApi.requeteInvalide: l10n.livreurCodeIncorrect,
          TypeErreurApi.conflit: l10n.livreurRemiseBloquee,
        },
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final erreur = _erreur;
    return AlertDialog(
      title: Text(l10n.livreurCodeTitre),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.livreurCodeTexte),
          const SizedBox(height: Espacements.l),
          TextField(
            controller: _code,
            autofocus: true,
            enabled: !_envoi,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 4,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(letterSpacing: 12, fontWeight: FontWeight.w800),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(counterText: '', errorText: erreur),
            onChanged: (v) {
              if (v.length == 4) unawaited(_valider());
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _envoi ? null : () => Navigator.pop(context, false),
          child: Text(l10n.annuler),
        ),
        FilledButton(
          onPressed: _envoi ? null : _valider,
          child: Text(l10n.livreurValiderRemise),
        ),
      ],
    );
  }
}
