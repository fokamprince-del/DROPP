import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/l10n/contexte_l10n.dart';
import '../../../core/router/routes.dart';
import '../../../shared/theme/couleurs_metier.dart';
import '../../../shared/theme/espacements.dart';
import '../../../shared/theme/icons.dart';
import '../../../shared/theme/rayons.dart';
import '../../../shared/widgets/bandeau_message.dart';
import '../../../shared/widgets/messages_erreurs.dart';
import '../../../utils/format.dart';
import '../../../utils/telephone.dart';
import '../data/commandes.dart';
import 'commandes_ui.dart';
import 'page_finaliser_commande.dart';

/// Ce que l'écran de finalisation transmet (évite un aller-retour réseau).
typedef ContextePaiement = ({
  Commande commande,
  MoyenPaiement moyen,
  String telephone,
});

/// Fréquence de mise à jour pendant l'attente.
const intervalleSuivi = Duration(seconds: 3);

/// « Validation Mobile Money » : le client valide la demande sur son
/// téléphone (ou sur la page Orange Money). L'écran se met à jour seul ;
/// en cas d'échec, il propose de relancer, avec un autre numéro au besoin.
class PageValidationPaiement extends ConsumerStatefulWidget {
  const PageValidationPaiement({super.key, required this.id, this.contexte});

  final String id;
  final ContextePaiement? contexte;

  @override
  ConsumerState<PageValidationPaiement> createState() =>
      _PageValidationPaiementState();
}

class _PageValidationPaiementState
    extends ConsumerState<PageValidationPaiement> {
  late Commande? _commande = widget.contexte?.commande;
  late MoyenPaiement? _moyen = widget.contexte?.moyen;
  late String? _telephone = widget.contexte?.telephone;
  Timer? _suivi;
  bool _relance = false;
  bool _pageOuverte = false;
  String? _erreur;

  CommandesRepository get _depot => ref.read(commandesRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _suivi = Timer.periodic(intervalleSuivi, (_) => _actualiser());
    unawaited(_actualiser());
  }

  @override
  void dispose() {
    _suivi?.cancel();
    super.dispose();
  }

  Future<void> _actualiser() async {
    if (_relance) return;
    try {
      final c = await _depot.etatPaiement(widget.id);
      if (!mounted) return;
      setState(() {
        _commande = c;
        _moyen ??= c.paiement?.moyen;
        _telephone ??= c.paiement?.telephone;
      });
      _reagir(c);
    } on ApiException {
      // Réseau instable : on réessaie au prochain tour.
    }
  }

  void _reagir(Commande c) {
    if (c.statut != StatutCommande.enAttentePaiement) {
      _suivi?.cancel();
      if (c.statut != StatutCommande.annulee) {
        ref.invalidate(commandeProvider(c.id));
        context.pushReplacement(Routes.commandeConfirmee(c.id), extra: c);
      }
      return;
    }
    // Orange Money : la page de paiement s'ouvre une fois d'elle-même.
    final url = c.paiement?.urlPaiement;
    if (url != null &&
        c.paiement?.statut == StatutPaiement.enAttente &&
        !_pageOuverte) {
      _pageOuverte = true;
      unawaited(_ouvrir(url));
    }
  }

  Future<void> _ouvrir(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _relancer({MoyenPaiement? moyen, String? telephone}) async {
    final l10n = context.l10n;
    final m = moyen ?? _moyen;
    final t = telephone ?? _telephone;
    if (m == null || t == null) return _changer();
    setState(() {
      _relance = true;
      _erreur = null;
    });
    try {
      final c = await _depot.payer(widget.id, moyen: m, telephone: t);
      if (!mounted) return;
      setState(() {
        _commande = c;
        _moyen = m;
        _telephone = t;
        _pageOuverte = false;
      });
      _reagir(c);
    } on ApiException catch (e) {
      if (mounted) {
        setState(
          () => _erreur = messageErreurApi(
            l10n,
            e,
            specifiques: {TypeErreurApi.conflit: l10n.validationDejaTraitee},
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _relance = false);
    }
  }

  Future<void> _changer() async {
    final choix = await showModalBottomSheet<(MoyenPaiement, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          _FeuilleNumero(moyen: _moyen, telephone: _telephone),
    );
    if (choix != null && mounted) {
      await _relancer(moyen: choix.$1, telephone: choix.$2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final metier = context.couleursMetier;
    final c = _commande;
    final paiement = c?.paiement;
    final erreur = _erreur;
    final annulee = c?.statut == StatutCommande.annulee;
    final echec =
        paiement == null ||
        paiement.statut == StatutPaiement.echoue ||
        paiement.statut == StatutPaiement.annule;
    final moyen = _moyen;

    final Widget etat;
    if (c == null) {
      etat = const Center(child: CircularProgressIndicator());
    } else if (annulee) {
      etat = _Etat(
        icone: IconesDropp.timer,
        couleur: metier.erreur,
        titre: l10n.validationExpireeTitre,
        texte: l10n.validationExpireeTexte,
      );
    } else if (echec) {
      etat = _Etat(
        icone: IconesDropp.erreur,
        couleur: metier.erreur,
        titre: l10n.validationEchecTitre,
        texte: l10n.validationEchecTexte,
      );
    } else {
      etat = _Etat(
        icone: IconesDropp.phoneScreen,
        couleur: theme.colorScheme.primary,
        titre: l10n.validationAttenteTitre,
        texte: _telephone == null
            ? l10n.validationAttenteTexteSansNumero
            : l10n.validationAttenteTexte(masquerTelephone(_telephone!)),
        chargement: true,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.validationTitre)),
      body: ListView(
        padding: const EdgeInsets.all(Espacements.l),
        children: [
          if (erreur != null) ...[
            BandeauMessage(message: erreur),
            const SizedBox(height: Espacements.l),
          ],
          if (c != null && !annulee) ...[
            MinuteurPaiement(echeance: c.echeancePaiement, surFin: _actualiser),
            const SizedBox(height: Espacements.l),
          ],
          etat,
          if (c != null) ...[
            const SizedBox(height: Espacements.l),
            Center(
              child: Text(
                formaterPrix(c.montantTotal),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (moyen != null)
              Center(
                child: Text(
                  libelleMoyen(l10n, moyen),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
          ],
          const SizedBox(height: Espacements.xl),
          if (c != null && !annulee && !echec) ...[
            if (paiement.urlPaiement != null)
              FilledButton.icon(
                onPressed: () => _ouvrir(paiement.urlPaiement!),
                icon: const FaIcon(IconesDropp.link, size: 16),
                label: Text(l10n.validationOuvrirPage),
              ),
            _Aide(moyen: moyen),
            const SizedBox(height: Espacements.m),
            TextButton(
              onPressed: _relance ? null : _changer,
              child: Text(l10n.validationChangerNumero),
            ),
          ],
          if (c != null && !annulee && echec) ...[
            FilledButton(
              onPressed: _relance ? null : () => _relancer(),
              child: _relance
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.reessayer),
            ),
            const SizedBox(height: Espacements.s),
            OutlinedButton(
              onPressed: _relance ? null : _changer,
              child: Text(l10n.validationChangerNumero),
            ),
          ],
          if (annulee)
            FilledButton(
              onPressed: () => context.go(Routes.panier),
              child: Text(l10n.validationRetourPanier),
            ),
          if (c != null && !annulee) ...[
            const SizedBox(height: Espacements.l),
            TextButton(
              onPressed: () =>
                  context.pushReplacement(Routes.commande(c.id), extra: c),
              child: Text(l10n.validationVoirCommande),
            ),
          ],
        ],
      ),
    );
  }
}

class _Etat extends StatelessWidget {
  const _Etat({
    required this.icone,
    required this.couleur,
    required this.titre,
    required this.texte,
    this.chargement = false,
  });

  final FaIconData icone;
  final Color couleur;
  final String titre;
  final String texte;
  final bool chargement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          SizedBox.square(
            dimension: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (chargement)
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: couleur,
                    ),
                  ),
                FaIcon(icone, size: 36, color: couleur),
              ],
            ),
          ),
          const SizedBox(height: Espacements.l),
          Text(
            titre,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: Espacements.s),
          Text(
            texte,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// « Pas reçu la demande ? » : code USSD de l'opérateur, copiable.
class _Aide extends StatelessWidget {
  const _Aide({required this.moyen});

  final MoyenPaiement? moyen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final code = moyen == MoyenPaiement.orange ? '#150*50#' : '*126#';
    return Container(
      margin: const EdgeInsets.only(top: Espacements.m),
      padding: const EdgeInsets.all(Espacements.m),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: Rayons.borduresCarte,
      ),
      child: Row(
        children: [
          FaIcon(IconesDropp.help, color: theme.colorScheme.primary),
          const SizedBox(width: Espacements.m),
          Expanded(
            child: Text(
              l10n.validationAide(code),
              style: theme.textTheme.bodySmall,
            ),
          ),
          IconButton(
            tooltip: l10n.validationCopierCode,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
            },
            icon: const Icon(Icons.copy, size: 18),
          ),
        ],
      ),
    );
  }
}

/// Changer de moyen ou de numéro avant de relancer.
class _FeuilleNumero extends StatefulWidget {
  const _FeuilleNumero({this.moyen, this.telephone});

  final MoyenPaiement? moyen;
  final String? telephone;

  @override
  State<_FeuilleNumero> createState() => _FeuilleNumeroState();
}

class _FeuilleNumeroState extends State<_FeuilleNumero> {
  late MoyenPaiement _moyen = widget.moyen ?? MoyenPaiement.mtn;
  late final _numero = TextEditingController(
    text: (widget.telephone ?? '').replaceFirst(RegExp(r'^\+237'), ''),
  );
  String? _erreur;

  @override
  void dispose() {
    _numero.dispose();
    super.dispose();
  }

  void _valider() {
    final t = normaliserTelephone(_numero.text);
    if (t == null) {
      setState(() => _erreur = context.l10n.erreurTelephoneInvalide);
      return;
    }
    Navigator.pop(context, (_moyen, t));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Espacements.l,
        0,
        Espacements.l,
        MediaQuery.viewInsetsOf(context).bottom + Espacements.l,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.validationChangerNumero,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: Espacements.l),
          SegmentedButton<MoyenPaiement>(
            showSelectedIcon: false,
            segments: [
              for (final m in MoyenPaiement.values)
                ButtonSegment(value: m, label: Text(libelleMoyen(l10n, m))),
            ],
            selected: {_moyen},
            onSelectionChanged: (s) => setState(() => _moyen = s.first),
          ),
          const SizedBox(height: Espacements.l),
          TextField(
            controller: _numero,
            autofocus: true,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: l10n.finaliserNumero,
              errorText: _erreur,
            ),
            onSubmitted: (_) => _valider(),
          ),
          const SizedBox(height: Espacements.l),
          FilledButton(
            onPressed: _valider,
            child: Text(l10n.validationRelancer),
          ),
        ],
      ),
    );
  }
}
