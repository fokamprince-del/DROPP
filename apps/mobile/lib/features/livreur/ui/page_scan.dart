import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/l10n/contexte_l10n.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/couleurs_metier.dart';
import '../../../shared/theme/espacements.dart';
import '../../../shared/theme/icons.dart';
import '../../../shared/theme/rayons.dart';
import '../../../shared/widgets/messages_erreurs.dart';
import '../data/missions.dart';

/// Un même QR n'est pas renvoyé au serveur avant ce délai.
const delaiRelecture = Duration(milliseconds: 2500);

String libelleEtapeScan(AppLocalizations l10n, EtapeScan e) => switch (e) {
  EtapeScan.collecte => l10n.livreurScannerCollecte,
  EtapeScan.hub => l10n.livreurScannerHub,
  EtapeScan.remise => l10n.livreurScannerRemise,
};

enum _Ton { succes, neutre, erreur }

/// Scan des étiquettes d'une mission pour une étape (collecte, hub, remise).
/// Chaque QR lu est envoyé une fois ; la saisie manuelle sert si l'étiquette
/// est abîmée ou si la caméra est indisponible.
class PageScan extends ConsumerStatefulWidget {
  const PageScan({super.key, required this.missionId, required this.etape});

  final String missionId;
  final EtapeScan etape;

  @override
  ConsumerState<PageScan> createState() => _PageScanState();
}

class _PageScanState extends ConsumerState<PageScan> {
  final _camera = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  String? _dernierCode;
  DateTime _dernierInstant = DateTime(2000);
  bool _envoi = false;
  ({String texte, _Ton ton})? _retour;

  @override
  void dispose() {
    unawaited(_camera.dispose());
    super.dispose();
  }

  void _surDetection(BarcodeCapture capture) {
    final code = capture.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .firstOrNull;
    if (code == null) return;
    final maintenant = DateTime.now();
    if (code == _dernierCode &&
        maintenant.difference(_dernierInstant) < delaiRelecture) {
      return;
    }
    _dernierCode = code;
    _dernierInstant = maintenant;
    unawaited(_envoyer(code));
  }

  Future<void> _envoyer(String code) async {
    if (_envoi) return;
    final l10n = context.l10n;
    setState(() => _envoi = true);
    try {
      final r = await ref
          .read(livreurRepositoryProvider)
          .scanner(code, widget.etape);
      unawaited(HapticFeedback.mediumImpact());
      _afficher(
        r.deja
            ? l10n.livreurScanDeja(r.colis.nom)
            : l10n.livreurScanOk(r.colis.nom),
        r.deja ? _Ton.neutre : _Ton.succes,
      );
      ref.invalidate(missionProvider(widget.missionId));
    } on ApiException catch (e) {
      unawaited(HapticFeedback.heavyImpact());
      _afficher(
        messageErreurApi(
          l10n,
          e,
          specifiques: {
            TypeErreurApi.introuvable: l10n.livreurScanInconnu,
            TypeErreurApi.interdit: l10n.livreurScanAutreMission,
            TypeErreurApi.conflit: l10n.livreurScanMauvaiseEtape,
            TypeErreurApi.requeteInvalide: l10n.livreurScanInconnu,
          },
        ),
        _Ton.erreur,
      );
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  void _afficher(String texte, _Ton ton) {
    if (mounted) setState(() => _retour = (texte: texte, ton: ton));
  }

  Future<void> _saisir() async {
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _FeuilleSaisie(),
    );
    if (code != null && code.trim().isNotEmpty) await _envoyer(code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final metier = context.couleursMetier;
    final mission = ref.watch(missionProvider(widget.missionId)).value;
    final cible = widget.etape.etatApres;
    final colis = mission?.colis ?? const <Colis>[];
    final faits = colis.where((c) => c.etat.index >= cible.index).length;
    final termine = mission != null && mission.tousAu(cible);
    final retour = _retour;

    return Scaffold(
      appBar: AppBar(
        title: Text(libelleEtapeScan(l10n, widget.etape)),
        actions: [
          IconButton(
            tooltip: l10n.livreurLampe,
            icon: const FaIcon(IconesDropp.lampe),
            onPressed: () => unawaited(_camera.toggleTorch()),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _camera,
                  onDetect: _surDetection,
                  errorBuilder: (context, erreur) =>
                      _CameraIndisponible(surSaisie: _saisir),
                ),
                // Viseur.
                Center(
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                if (_envoi)
                  const Align(
                    alignment: Alignment.topCenter,
                    child: LinearProgressIndicator(),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Espacements.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (retour != null)
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.all(Espacements.m),
                      decoration: BoxDecoration(
                        color: switch (retour.ton) {
                          _Ton.succes => metier.succesFond,
                          _Ton.neutre =>
                            theme.colorScheme.surfaceContainerHighest,
                          _Ton.erreur => metier.erreurFond,
                        },
                        borderRadius: Rayons.borduresCarte,
                      ),
                      child: Text(
                        retour.texte,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: Espacements.m),
                Text(
                  termine
                      ? l10n.livreurScanTermine
                      : l10n.livreurScanProgression(faits, colis.length),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: Espacements.m),
                Row(
                  spacing: Espacements.s,
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _envoi ? null : _saisir,
                        icon: const FaIcon(IconesDropp.clavier, size: 16),
                        label: Text(l10n.livreurSaisieManuelle),
                      ),
                    ),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          termine
                              ? l10n.livreurContinuer
                              : l10n.livreurTerminerScan,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraIndisponible extends StatelessWidget {
  const _CameraIndisponible({required this.surSaisie});

  final VoidCallback surSaisie;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(Espacements.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FaIcon(IconesDropp.photo, color: Colors.white, size: 32),
              const SizedBox(height: Espacements.m),
              Text(
                l10n.livreurCameraIndisponible,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: Espacements.m),
              FilledButton(
                onPressed: surSaisie,
                child: Text(l10n.livreurSaisieManuelle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeuilleSaisie extends StatefulWidget {
  const _FeuilleSaisie();

  @override
  State<_FeuilleSaisie> createState() => _FeuilleSaisieState();
}

class _FeuilleSaisieState extends State<_FeuilleSaisie> {
  final _code = TextEditingController(text: 'DRP-');

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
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
            l10n.livreurSaisieManuelle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: Espacements.l),
          TextField(
            controller: _code,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            maxLength: 12,
            decoration: InputDecoration(labelText: l10n.livreurCodeEtiquette),
            onSubmitted: (v) => Navigator.pop(context, v),
          ),
          const SizedBox(height: Espacements.m),
          FilledButton(
            onPressed: () => Navigator.pop(context, _code.text),
            child: Text(l10n.livreurValiderCode),
          ),
        ],
      ),
    );
  }
}
