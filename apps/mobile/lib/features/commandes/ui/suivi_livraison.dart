import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/l10n/contexte_l10n.dart';
import '../../../shared/theme/couleurs_metier.dart';
import '../../../shared/theme/espacements.dart';
import '../../../shared/theme/icons.dart';
import '../../../shared/theme/rayons.dart';
import '../../../shared/widgets/appeler.dart';
import '../../../shared/widgets/bandeau_message.dart';
import '../../../shared/widgets/messages_erreurs.dart';
import '../data/commandes.dart';
import 'libelles_livraison.dart';

/// Étapes montrées au client (les statuts intermédiaires se regroupent).
const _etapes = [
  StatutLivraison.attribuee,
  StatutLivraison.enCollecte,
  StatutLivraison.auHub,
  StatutLivraison.livree,
];

int _rang(StatutLivraison s) => switch (s) {
  StatutLivraison.aAttribuer || StatutLivraison.attribuee => 0,
  StatutLivraison.enCollecte => 1,
  StatutLivraison.auHub || StatutLivraison.enRemise => 2,
  StatutLivraison.livree => 3,
  StatutLivraison.annulee => -1,
};

/// Suivi de livraison : étape, livreur, code de remise à lui donner.
class CarteSuiviLivraison extends StatelessWidget {
  const CarteSuiviLivraison({super.key, required this.suivi});

  final SuiviLivraison suivi;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final schema = theme.colorScheme;
    final metier = context.couleursMetier;
    final s = suivi;
    final rang = _rang(s.statut);
    final code = s.codeRemise;
    final tel = s.livreurTelephone;

    return Container(
      padding: const EdgeInsets.all(Espacements.m),
      decoration: BoxDecoration(
        color: schema.surface,
        borderRadius: Rayons.borduresCarte,
        border: Border.all(color: schema.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              FaIcon(IconesDropp.solidTruck, size: 18, color: schema.primary),
              const SizedBox(width: Espacements.s),
              Expanded(
                child: Text(
                  libelleStatutLivraison(l10n, s.statut),
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: Espacements.m),
          Row(
            children: [
              for (var i = 0; i < _etapes.length; i++) ...[
                if (i > 0)
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i <= rang ? metier.succes : schema.outlineVariant,
                    ),
                  ),
                CircleAvatar(
                  radius: 7,
                  backgroundColor: i <= rang
                      ? metier.succes
                      : schema.outlineVariant,
                ),
              ],
            ],
          ),
          const SizedBox(height: Espacements.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final e in _etapes)
                Text(switch (e) {
                  StatutLivraison.attribuee => l10n.suiviPreparation,
                  StatutLivraison.enCollecte => l10n.suiviCollecte,
                  StatutLivraison.auHub => l10n.suiviHub,
                  _ => l10n.suiviLivree,
                }, style: theme.textTheme.labelSmall),
            ],
          ),
          if (code != null) ...[
            const SizedBox(height: Espacements.l),
            Text(l10n.suiviCodeTitre, style: theme.textTheme.labelLarge),
            const SizedBox(height: Espacements.xs),
            Semantics(
              label: l10n.suiviCodeTitre,
              value: code.split('').join(' '),
              child: ExcludeSemantics(
                child: Text(
                  code,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displaySmall?.copyWith(
                    letterSpacing: 16,
                    fontWeight: FontWeight.w800,
                    color: schema.primary,
                  ),
                ),
              ),
            ),
            Text(
              l10n.suiviCodeTexte,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: schema.onSurfaceVariant,
              ),
            ),
          ],
          if (s.livreurPrenom case final prenom?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const FaIcon(IconesDropp.user),
              title: Text(l10n.suiviLivreur(prenom)),
              trailing: tel == null
                  ? null
                  : IconButton(
                      tooltip: l10n.livreurAppeler,
                      icon: const FaIcon(IconesDropp.appeler, size: 18),
                      onPressed: () => unawaited(appeler(tel)),
                    ),
            ),
        ],
      ),
    );
  }
}

/// « Signaler un problème » sur la part d'une boutique. Renvoie `true` si le
/// signalement est envoyé.
Future<bool> ouvrirSignalement(
  BuildContext context, {
  required String commandeId,
  required SousCommande sousCommande,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FeuilleSignalement(
        commandeId: commandeId,
        sousCommande: sousCommande,
      ),
    ) ??
    false;

class _FeuilleSignalement extends ConsumerStatefulWidget {
  const _FeuilleSignalement({
    required this.commandeId,
    required this.sousCommande,
  });

  final String commandeId;
  final SousCommande sousCommande;

  @override
  ConsumerState<_FeuilleSignalement> createState() =>
      _FeuilleSignalementState();
}

class _FeuilleSignalementState extends ConsumerState<_FeuilleSignalement> {
  final _description = TextEditingController();
  MotifProbleme? _motif;
  bool _envoi = false;
  String? _erreur;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  bool get _valide =>
      _motif != null && _description.text.trim().length >= 10 && !_envoi;

  Future<void> _envoyer() async {
    final l10n = context.l10n;
    final motif = _motif;
    if (motif == null || !_valide) return;
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      await ref
          .read(commandesRepositoryProvider)
          .signalerProbleme(
            widget.commandeId,
            sousCommandeId: widget.sousCommande.id,
            motif: motif,
            description: _description.text,
          );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) {
        setState(
          () => _erreur = messageErreurApi(
            l10n,
            e,
            specifiques: {TypeErreurApi.conflit: l10n.problemeImpossible},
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
    final erreur = _erreur;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Espacements.l,
        0,
        Espacements.l,
        MediaQuery.viewInsetsOf(context).bottom + Espacements.l,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.problemeTitre, style: theme.textTheme.titleLarge),
            Text(
              widget.sousCommande.boutiqueNom ?? '',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: Espacements.m),
            if (erreur != null) ...[
              BandeauMessage(message: erreur),
              const SizedBox(height: Espacements.m),
            ],
            Wrap(
              spacing: Espacements.s,
              runSpacing: Espacements.s,
              children: [
                for (final m in MotifProbleme.values)
                  ChoiceChip(
                    label: Text(libelleMotifProbleme(l10n, m)),
                    selected: _motif == m,
                    onSelected: _envoi
                        ? null
                        : (_) => setState(() => _motif = m),
                  ),
              ],
            ),
            const SizedBox(height: Espacements.l),
            TextField(
              controller: _description,
              enabled: !_envoi,
              minLines: 3,
              maxLines: 6,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.problemeDescription,
                helperText: l10n.problemeDescriptionAide,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Espacements.s),
            Text(
              l10n.problemeArgentBloque,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Espacements.l),
            FilledButton(
              onPressed: _valide ? _envoyer : null,
              child: _envoi
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.problemeEnvoyer),
            ),
          ],
        ),
      ),
    );
  }
}
