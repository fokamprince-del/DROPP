import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/session.dart';
import '../../../core/l10n/contexte_l10n.dart';
import '../../../core/router/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/forms/champ_dropp.dart';
import '../../../shared/forms/libelles_erreurs.dart';
import '../../../shared/theme/espacements.dart';
import '../../../shared/theme/rayons.dart';
import '../../../shared/widgets/bandeau_message.dart';
import '../../../shared/widgets/bouton_action.dart';
import '../../../shared/widgets/messages_erreurs.dart';
import '../../../utils/format.dart';
import '../../../utils/telephone.dart';
import '../../adresses/data/adresses.dart';
import '../../auth/domain/validateurs.dart';
import '../../livraison/data/livraison.dart';
import '../../panier/application/panier.dart';
import '../data/commandes.dart';

String libelleCreneau(AppLocalizations l10n, Creneau c) => switch (c) {
  Creneau.matin => l10n.creneauMatin,
  Creneau.apresMidi => l10n.creneauApresMidi,
  Creneau.soir => l10n.creneauSoir,
};

String libelleMoyen(AppLocalizations l10n, MoyenPaiement m) => switch (m) {
  MoyenPaiement.mtn => l10n.moyenMtn,
  MoyenPaiement.orange => l10n.moyenOrange,
};

/// « Finaliser la commande » : quartier et repère de livraison, créneau,
/// moyen Mobile Money et numéro, récapitulatif avec les frais par boutique.
///
/// « Payer » crée la commande (stock réservé 30 min) puis lance le paiement,
/// et ouvre l'écran de validation. Si le lancement du paiement échoue, la
/// commande existe déjà : l'écran de validation permet de réessayer.
class PageFinaliserCommande extends ConsumerStatefulWidget {
  const PageFinaliserCommande({super.key});

  @override
  ConsumerState<PageFinaliserCommande> createState() =>
      _PageFinaliserCommandeState();
}

class _PageFinaliserCommandeState extends ConsumerState<PageFinaliserCommande> {
  final _cle = GlobalKey<FormState>();
  final _lieu = TextEditingController();
  final _indications = TextEditingController();
  late final _telephone = TextEditingController(
    text: _telephoneLocal(ref.read(utilisateurConnecteProvider)?.telephone),
  );
  Creneau _creneau = Creneau.matin;
  MoyenPaiement? _moyen;
  bool _moyenChoisiALaMain = false;
  bool _envoi = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _devinerMoyen(_telephone.text);
    // Repère prérempli avec l'adresse principale, s'il y en a une.
    ref.read(adressesProvider.future).then((adresses) {
      final principale = adresses.where((a) => a.estPrincipale).firstOrNull;
      if (principale != null && mounted && _lieu.text.isEmpty) {
        _lieu.text = [principale.ligne1, ?principale.ligne2].join(', ');
      }
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    for (final c in [_lieu, _indications, _telephone]) {
      c.dispose();
    }
    super.dispose();
  }

  /// `+237690123456` → `690123456` (le champ affiche le numéro local).
  static String _telephoneLocal(String? international) =>
      (international ?? '').replaceFirst(RegExp(r'^\+237'), '');

  void _devinerMoyen(String saisie) {
    if (_moyenChoisiALaMain) return;
    final numero = normaliserTelephone(saisie);
    final operateur = numero == null ? null : operateurProbable(numero);
    final moyen = switch (operateur) {
      'mtn' => MoyenPaiement.mtn,
      'orange' => MoyenPaiement.orange,
      _ => null,
    };
    if (moyen != null && moyen != _moyen) setState(() => _moyen = moyen);
  }

  Future<void> _payer() async {
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    if (_envoi || !_cle.currentState!.validate()) return;
    final zoneId = ref.read(zoneChoisieProvider).value;
    final moyen = _moyen;
    final telephone = normaliserTelephone(_telephone.text);
    if (zoneId == null) {
      setState(() => _erreur = l10n.finaliserChoisirQuartier);
      return;
    }
    if (moyen == null || telephone == null) {
      setState(() => _erreur = l10n.finaliserChoisirMoyen);
      return;
    }

    final depot = ref.read(commandesRepositoryProvider);
    final routeur = GoRouter.of(context);
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      var commande = await depot.passer(
        zoneId: zoneId,
        lieu: _lieu.text,
        indications: _indications.text,
        creneau: _creneau,
      );
      ref.read(panierProvider.notifier).recharger();
      try {
        commande = await depot.payer(
          commande.id,
          moyen: moyen,
          telephone: telephone,
        );
      } on ApiException {
        // La commande existe : la validation proposera de relancer.
      }
      unawaited(
        routeur.pushReplacement<void>(
          Routes.paiementCommande(commande.id),
          extra: (commande: commande, moyen: moyen, telephone: telephone),
        ),
      );
    } on ApiException catch (e) {
      ref.read(panierProvider.notifier).recharger();
      ref.invalidate(estimationLivraisonProvider);
      if (mounted) {
        setState(
          () => _erreur = messageErreurApi(
            l10n,
            e,
            specifiques: {
              TypeErreurApi.requeteInvalide: l10n.commanderPanierChange,
            },
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final zones = ref.watch(zonesLivraisonProvider);
    final zoneId = ref.watch(zoneChoisieProvider).value;
    final estimation = ref.watch(estimationLivraisonProvider);
    final erreur = _erreur;
    final total = estimation.value?.total;

    Widget titre(String texte) => Padding(
      padding: const EdgeInsets.only(
        top: Espacements.xl,
        bottom: Espacements.m,
      ),
      child: Text(texte, style: theme.textTheme.titleMedium),
    );

    return PopScope(
      canPop: !_envoi,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.finaliserTitre)),
        body: Form(
          key: _cle,
          child: ListView(
            padding: const EdgeInsets.all(Espacements.l),
            children: [
              if (erreur != null) BandeauMessage(message: erreur),
              titre(l10n.finaliserLivraison),
              Text(l10n.finaliserQuartier, style: theme.textTheme.labelMedium),
              const SizedBox(height: Espacements.xs),
              DropdownButtonFormField<String>(
                initialValue: zones.value?.any((z) => z.id == zoneId) ?? false
                    ? zoneId
                    : null,
                isExpanded: true,
                hint: Text(l10n.finaliserChoisirQuartier),
                items: [
                  for (final z in zones.value ?? const <ZoneLivraison>[])
                    DropdownMenuItem(
                      value: z.id,
                      child: Text(
                        z.supplement > 0
                            ? '${z.nom} (+${formaterPrix(z.supplement)})'
                            : z.nom,
                      ),
                    ),
                ],
                validator: (v) =>
                    v == null ? ErreurChamp.requis.libelle(l10n) : null,
                onChanged: _envoi
                    ? null
                    : (v) {
                        if (v != null) {
                          ref.read(zoneChoisieProvider.notifier).choisir(v);
                        }
                      },
              ),
              if (zones.hasError)
                TextButton(
                  onPressed: () => ref.invalidate(zonesLivraisonProvider),
                  child: Text(l10n.reessayer),
                ),
              const SizedBox(height: Espacements.l),
              ChampDropp(
                libelle: l10n.finaliserLieu,
                controleur: _lieu,
                validateur: validerRequis,
                capitalisation: TextCapitalization.sentences,
                longueurMax: 255,
                placeholder: l10n.finaliserLieuExemple,
                actif: !_envoi,
              ),
              const SizedBox(height: Espacements.l),
              ChampDropp(
                libelle: l10n.finaliserIndications,
                controleur: _indications,
                capitalisation: TextCapitalization.sentences,
                longueurMax: 500,
                lignes: 3,
                actionClavier: TextInputAction.newline,
                placeholder: l10n.finaliserIndicationsExemple,
                actif: !_envoi,
              ),
              titre(l10n.finaliserCreneau),
              Wrap(
                spacing: Espacements.s,
                runSpacing: Espacements.s,
                children: [
                  for (final c in Creneau.values)
                    ChoiceChip(
                      label: Text(libelleCreneau(l10n, c)),
                      selected: _creneau == c,
                      onSelected: _envoi
                          ? null
                          : (_) => setState(() => _creneau = c),
                    ),
                ],
              ),
              titre(l10n.finaliserPaiement),
              Row(
                spacing: Espacements.s,
                children: [
                  for (final m in MoyenPaiement.values)
                    Expanded(
                      child: _CarteMoyen(
                        moyen: m,
                        choisi: _moyen == m,
                        surChoix: _envoi
                            ? null
                            : () => setState(() {
                                _moyen = m;
                                _moyenChoisiALaMain = true;
                              }),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Espacements.l),
              ChampDropp(
                libelle: l10n.finaliserNumero,
                controleur: _telephone,
                validateur: validerTelephone,
                typeClavier: TextInputType.phone,
                formateurs: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d+ ]')),
                ],
                longueurMax: 16,
                placeholder: '6XX XX XX XX',
                aide: l10n.finaliserNumeroAide,
                surChangement: _devinerMoyen,
                actif: !_envoi,
              ),
              titre(l10n.finaliserRecapitulatif),
              _Recapitulatif(estimation: estimation),
              const SizedBox(height: Espacements.s),
              Text(
                l10n.finaliserDelai(delaiPaiementCommande.inMinutes),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Espacements.xl),
              BoutonAction(
                libelle: total == null
                    ? l10n.finaliserPayer
                    : l10n.finaliserPayerMontant(formaterPrix(total)),
                enCours: _envoi,
                surAppui: _payer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CarteMoyen extends StatelessWidget {
  const _CarteMoyen({
    required this.moyen,
    required this.choisi,
    required this.surChoix,
  });

  final MoyenPaiement moyen;
  final bool choisi;
  final VoidCallback? surChoix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final schema = theme.colorScheme;
    // Couleurs de marque des opérateurs, pour les reconnaître d'un coup d'œil.
    final pastille = moyen == MoyenPaiement.mtn
        ? const Color(0xFFFFCC00)
        : const Color(0xFFFF7900);
    return Semantics(
      selected: choisi,
      button: true,
      child: Material(
        color: choisi ? schema.primaryContainer : schema.surface,
        borderRadius: Rayons.borduresCarte,
        child: InkWell(
          onTap: surChoix,
          borderRadius: Rayons.borduresCarte,
          child: Container(
            padding: const EdgeInsets.all(Espacements.m),
            decoration: BoxDecoration(
              borderRadius: Rayons.borduresCarte,
              border: Border.all(
                color: choisi ? schema.primary : schema.outline,
                width: choisi ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: pastille,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: Espacements.s),
                Expanded(
                  child: Text(
                    libelleMoyen(context.l10n, moyen),
                    style: theme.textTheme.labelLarge,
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

class _Recapitulatif extends StatelessWidget {
  const _Recapitulatif({required this.estimation});

  final AsyncValue<EstimationLivraison?> estimation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final schema = theme.colorScheme;
    final e = estimation.value;

    Widget ligne(String libelle, String valeur, {bool fort = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              libelle,
              style: fort
                  ? theme.textTheme.titleSmall
                  : theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            valeur,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: fort ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(Espacements.m),
      decoration: BoxDecoration(
        color: schema.surface,
        borderRadius: Rayons.borduresCarte,
        border: Border.all(color: schema.outline),
      ),
      child: e == null
          ? Text(
              estimation.isLoading
                  ? l10n.finaliserCalcul
                  : l10n.finaliserChoisirQuartierPourFrais,
              style: theme.textTheme.bodyMedium,
            )
          : Column(
              children: [
                for (final b in e.boutiques) ...[
                  ligne(
                    l10n.finaliserBoutique(b.boutiqueNom, b.nombreArticles),
                    formaterPrix(b.sousTotal),
                  ),
                  ligne(
                    l10n.finaliserLivraisonBoutique,
                    formaterPrix(b.fraisLivraison),
                  ),
                ],
                const Divider(),
                ligne(l10n.panierSousTotal, formaterPrix(e.sousTotal)),
                ligne(l10n.panierLivraison, formaterPrix(e.fraisLivraison)),
                ligne(l10n.panierTotal, formaterPrix(e.total), fort: true),
              ],
            ),
    );
  }
}
