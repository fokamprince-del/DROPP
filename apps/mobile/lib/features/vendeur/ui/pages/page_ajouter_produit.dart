import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/api/api_exception.dart';
import '../../../../core/l10n/contexte_l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/forms/champ_dropp.dart';
import '../../../../shared/forms/erreur_champ.dart';
import '../../../../shared/forms/libelles_erreurs.dart';
import '../../../../shared/theme/espacements.dart';
import '../../../../shared/theme/icons.dart';
import '../../../../shared/theme/rayons.dart';
import '../../../../shared/widgets/bandeau_message.dart';
import '../../../../shared/widgets/bouton_action.dart';
import '../../../../shared/widgets/message_temporaire.dart';
import '../../../../shared/widgets/messages_erreurs.dart';
import '../../../catalogue/application/catalogue_providers.dart';
import '../../../catalogue/data/modeles_catalogue.dart';
import '../../data/produits_vendeur.dart';
import '../../domain/validateurs_produit.dart';
import '../widgets/medias_a_envoyer.dart';

/// Médias d'un produit (limite de l'API).
const maxMediasProduit = 10;

/// Variantes saisies au plus depuis ce formulaire.
const maxVariantes = 20;

/// « Ajouter un produit » : médias (10 au plus, la première image sert de
/// couverture), informations, prix, stock ou variantes.
///
/// L'enregistrement se fait en trois temps : création du produit, de ses
/// variantes, puis envoi des médias. Si une étape échoue, « Réessayer »
/// reprend là où l'envoi s'est arrêté, sans recréer ce qui est déjà fait.
/// L'API met le produit en ligne dès qu'il a une description, un prix et une
/// image.
class PageAjouterProduit extends ConsumerStatefulWidget {
  const PageAjouterProduit({super.key});

  @override
  ConsumerState<PageAjouterProduit> createState() => _PageAjouterProduitState();
}

class _PageAjouterProduitState extends ConsumerState<PageAjouterProduit> {
  final _cle = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _description = TextEditingController();
  final _prix = TextEditingController();
  final _stock = TextEditingController(text: '1');
  final _medias = <MediaAEnvoyer>[];
  final _variantes = <_LigneVariante>[];

  String? _categorieId;
  bool _avecVariantes = false;

  /// Renseigné dès que le produit existe côté API.
  String? _produitId;

  /// Variante unique créée (mode sans variantes).
  bool _varianteStandardCreee = false;

  bool _envoi = false;
  String? _erreur;
  String? _etape;
  double? _progression;

  bool get _infosVerrouillees => _produitId != null || _envoi;

  @override
  void dispose() {
    for (final c in [_nom, _description, _prix, _stock]) {
      c.dispose();
    }
    for (final v in _variantes) {
      v.dispose();
    }
    super.dispose();
  }

  Future<void> _ajouterMedia() async {
    final media = await choisirMediaVendeur(context);
    if (media != null && mounted) setState(() => _medias.add(media));
  }

  void _ajouterVariante() => setState(() => _variantes.add(_LigneVariante()));

  void _basculerVariantes(bool actif) => setState(() {
    _avecVariantes = actif;
    if (actif && _variantes.isEmpty) _variantes.add(_LigneVariante());
  });

  /// Variantes à créer, dans l'ordre du formulaire.
  List<(SaisieVariante, _LigneVariante?)> _saisiesVariantes() {
    final l10n = context.l10n;
    if (!_avecVariantes) {
      return [
        (
          SaisieVariante(
            nom: l10n.vendeurVarianteStandard,
            stock: int.parse(_stock.text.trim()),
          ),
          null,
        ),
      ];
    }
    return [
      for (final (i, ligne) in _variantes.indexed)
        (ligne.saisie(numero: i + 1, l10n: l10n), ligne),
    ];
  }

  /// SKU unique : début de l'id du produit, rang et suffixe aléatoire.
  String _sku(String produitId, int rang) {
    final aleatoire = Random.secure().nextInt(0xFFFFFF).toRadixString(36);
    return 'P${produitId.substring(0, 8)}-$rang-$aleatoire'.toUpperCase();
  }

  Future<void> _enregistrer() async {
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    if (_envoi) return;
    if (!_cle.currentState!.validate()) return;
    if (!_medias.any((m) => !m.fichier.estVideo)) {
      setState(() => _erreur = l10n.vendeurProduitImageRequise);
      return;
    }
    final categorieId = _categorieId;
    if (categorieId == null) return;

    final depot = ref.read(produitsVendeurRepositoryProvider);
    final variantes = _saisiesVariantes();
    final etapesTotal = 1 + variantes.length + _medias.length;
    var etapesFaites = 0;

    setState(() {
      _envoi = true;
      _erreur = null;
    });
    void avancer(String etape, [double fraction = 0]) {
      if (!mounted) return;
      setState(() {
        _etape = etape;
        _progression = (etapesFaites + fraction) / etapesTotal;
      });
    }

    try {
      // 1. Le produit.
      var produitId = _produitId;
      avancer(l10n.vendeurEtapeProduit);
      if (produitId == null) {
        produitId = await depot.creer(
          nom: _nom.text.trim(),
          description: _description.text.trim(),
          categorieId: categorieId,
          prixBase: int.parse(_prix.text.trim()),
        );
        _produitId = produitId;
      }
      etapesFaites++;

      // 2. Les variantes.
      for (final (i, (saisie, ligne)) in variantes.indexed) {
        avancer(l10n.vendeurEtapeVariantes(i + 1, variantes.length));
        final dejaCreee = ligne?.creee ?? _varianteStandardCreee;
        if (!dejaCreee) {
          await depot.ajouterVariante(
            produitId,
            saisie,
            sku: _sku(produitId, i + 1),
          );
          if (ligne != null) {
            ligne.creee = true;
          } else {
            _varianteStandardCreee = true;
          }
        }
        etapesFaites++;
      }

      // 3. Les médias, dans l'ordre (le premier sert de couverture).
      for (final (i, media) in _medias.indexed) {
        final etape = l10n.vendeurEtapeMedias(i + 1, _medias.length);
        avancer(etape);
        if (!media.envoye) {
          await depot.envoyerMedia(
            produitId,
            media.fichier,
            surProgression: (p) {
              media.progression = p;
              avancer(etape, p);
            },
          );
          media.envoye = true;
        }
        etapesFaites++;
      }

      ref.invalidate(mesProduitsProvider);
      if (!mounted) return;
      afficherMessageTemporaire(context, l10n.vendeurProduitPublie);
      context.pushReplacement(Routes.produitVendeur(produitId));
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _erreur = _produitId == null
              ? messageErreurApi(l10n, e)
              : '${messageErreurApi(l10n, e)} ${l10n.vendeurReprendreEnvoi}';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _envoi = false;
          _etape = null;
          _progression = null;
          for (final m in _medias) {
            if (!m.envoye) m.progression = 0;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final erreur = _erreur;
    final categories = ref.watch(categoriesProvider);

    return PopScope(
      canPop: !_envoi,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.vendeurAjouterProduit)),
        body: Form(
          key: _cle,
          child: ListView(
            padding: const EdgeInsets.all(Espacements.l),
            children: [
              if (erreur != null) ...[
                BandeauMessage(message: erreur),
                const SizedBox(height: Espacements.l),
              ],
              _Titre(l10n.vendeurMedias, aide: l10n.vendeurMediasAide),
              GrilleMedias(
                medias: _medias,
                maximum: maxMediasProduit,
                actif: !_envoi,
                surAjout: _ajouterMedia,
                surRetrait: (m) => setState(() => _medias.remove(m)),
              ),
              const SizedBox(height: Espacements.xl),
              _Titre(l10n.vendeurInformations),
              ChampDropp(
                libelle: l10n.vendeurNomProduit,
                controleur: _nom,
                validateur: validerNomProduit,
                capitalisation: TextCapitalization.sentences,
                longueurMax: longueurMaxNomProduit,
                actif: !_infosVerrouillees,
              ),
              const SizedBox(height: Espacements.l),
              ChampDropp(
                libelle: l10n.vendeurDescription,
                controleur: _description,
                validateur: validerDescription,
                capitalisation: TextCapitalization.sentences,
                longueurMax: longueurMaxDescription,
                lignes: 6,
                actionClavier: TextInputAction.newline,
                placeholder: l10n.vendeurDescriptionAide,
                actif: !_infosVerrouillees,
              ),
              const SizedBox(height: Espacements.l),
              Text(l10n.vendeurCategorie, style: theme.textTheme.labelMedium),
              const SizedBox(height: Espacements.xs),
              DropdownButtonFormField<String>(
                initialValue: _categorieId,
                isExpanded: true,
                hint: Text(
                  categories.isLoading
                      ? l10n.vendeurCategoriesChargement
                      : l10n.vendeurChoisirCategorie,
                ),
                items: [
                  for (final c in categories.value ?? const <Categorie>[]) ...[
                    _optionCategorie(c, 0),
                    for (final enfant in c.enfants) _optionCategorie(enfant, 1),
                  ],
                ],
                validator: (v) =>
                    v == null ? ErreurChamp.requis.libelle(l10n) : null,
                onChanged: _infosVerrouillees
                    ? null
                    : (v) => setState(() => _categorieId = v),
              ),
              if (categories.hasError)
                TextButton(
                  onPressed: () => ref.invalidate(categoriesProvider),
                  child: Text(l10n.reessayer),
                ),
              const SizedBox(height: Espacements.l),
              ChampDropp(
                libelle: l10n.vendeurPrix,
                controleur: _prix,
                validateur: validerPrix,
                typeClavier: TextInputType.number,
                formateurs: [FilteringTextInputFormatter.digitsOnly],
                longueurMax: 9,
                suffixe: const _Unite('FCFA'),
                actif: !_infosVerrouillees,
              ),
              const SizedBox(height: Espacements.xl),
              _Titre(l10n.vendeurStockEtVariantes),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.vendeurAvecVariantes),
                subtitle: Text(l10n.vendeurAvecVariantesAide),
                value: _avecVariantes,
                onChanged: _produitId != null || _envoi
                    ? null
                    : _basculerVariantes,
              ),
              const SizedBox(height: Espacements.s),
              if (!_avecVariantes)
                ChampDropp(
                  libelle: l10n.vendeurStock,
                  controleur: _stock,
                  validateur: validerStock,
                  typeClavier: TextInputType.number,
                  formateurs: [FilteringTextInputFormatter.digitsOnly],
                  longueurMax: 6,
                  actif: !_varianteStandardCreee && !_envoi,
                )
              else ...[
                for (final (i, v) in _variantes.indexed)
                  _CarteVariante(
                    key: ObjectKey(v),
                    ligne: v,
                    numero: i + 1,
                    actif: !v.creee && !_envoi,
                    surRetrait: _variantes.length > 1 && !v.creee && !_envoi
                        ? () => setState(() {
                            _variantes.remove(v);
                            v.dispose();
                          })
                        : null,
                  ),
                if (_variantes.length < maxVariantes)
                  OutlinedButton.icon(
                    onPressed: _envoi ? null : _ajouterVariante,
                    icon: const FaIcon(IconesDropp.add, size: 16),
                    label: Text(l10n.vendeurAjouterVariante),
                  ),
              ],
              const SizedBox(height: Espacements.xl),
              if (_etape != null) ...[
                Text(_etape!, style: theme.textTheme.bodySmall),
                const SizedBox(height: Espacements.xs),
                LinearProgressIndicator(value: _progression),
                const SizedBox(height: Espacements.l),
              ],
              BoutonAction(
                libelle: _produitId == null
                    ? l10n.vendeurPublierLeProduit
                    : l10n.reessayer,
                enCours: _envoi,
                surAppui: _enregistrer,
              ),
            ],
          ),
        ),
      ),
    );
  }

  DropdownMenuItem<String> _optionCategorie(Categorie c, int niveau) =>
      DropdownMenuItem(
        value: c.id,
        child: Padding(
          padding: EdgeInsets.only(left: niveau * Espacements.l),
          child: Text(
            c.nom,
            overflow: TextOverflow.ellipsis,
            style: niveau == 0
                ? const TextStyle(fontWeight: FontWeight.w600)
                : null,
          ),
        ),
      );
}

/// Saisie d'une variante (taille, couleur, prix facultatif, stock).
class _LigneVariante {
  final taille = TextEditingController();
  final couleur = TextEditingController();
  final prix = TextEditingController();
  final stock = TextEditingController(text: '1');

  /// Déjà créée côté API : ne plus la modifier ni la renvoyer.
  bool creee = false;

  SaisieVariante saisie({required int numero, required AppLocalizations l10n}) {
    final attributs = {
      if (taille.text.trim().isNotEmpty) 'taille': taille.text.trim(),
      if (couleur.text.trim().isNotEmpty) 'couleur': couleur.text.trim(),
    };
    final prixSaisi = prix.text.trim();
    return SaisieVariante(
      nom: nomVariante(
        attributs,
        numero: numero,
        standard: l10n.vendeurVarianteStandard,
        numerotee: l10n.vendeurVarianteNumero,
      ),
      attributs: attributs,
      prix: prixSaisi.isEmpty ? null : int.parse(prixSaisi),
      stock: int.parse(stock.text.trim()),
    );
  }

  void dispose() {
    for (final c in [taille, couleur, prix, stock]) {
      c.dispose();
    }
  }
}

class _CarteVariante extends StatelessWidget {
  const _CarteVariante({
    super.key,
    required this.ligne,
    required this.numero,
    required this.actif,
    required this.surRetrait,
  });

  final _LigneVariante ligne;
  final int numero;
  final bool actif;
  final VoidCallback? surRetrait;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: Espacements.m),
      padding: const EdgeInsets.all(Espacements.m),
      decoration: BoxDecoration(
        borderRadius: Rayons.borduresCarte,
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.vendeurVarianteNumero(numero),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (ligne.creee)
                FaIcon(
                  IconesDropp.valide,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
              if (surRetrait != null)
                IconButton(
                  tooltip: l10n.supprimer,
                  onPressed: surRetrait,
                  icon: const FaIcon(IconesDropp.delete, size: 16),
                ),
            ],
          ),
          const SizedBox(height: Espacements.s),
          Row(
            spacing: Espacements.m,
            children: [
              Expanded(
                child: ChampDropp(
                  libelle: l10n.vendeurTaille,
                  controleur: ligne.taille,
                  longueurMax: 100,
                  placeholder: l10n.vendeurTailleExemple,
                  actif: actif,
                ),
              ),
              Expanded(
                child: ChampDropp(
                  libelle: l10n.vendeurCouleur,
                  controleur: ligne.couleur,
                  capitalisation: TextCapitalization.sentences,
                  longueurMax: 100,
                  placeholder: l10n.vendeurCouleurExemple,
                  actif: actif,
                ),
              ),
            ],
          ),
          const SizedBox(height: Espacements.m),
          Row(
            spacing: Espacements.m,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ChampDropp(
                  libelle: l10n.vendeurPrixVariante,
                  controleur: ligne.prix,
                  validateur: validerPrixFacultatif,
                  typeClavier: TextInputType.number,
                  formateurs: [FilteringTextInputFormatter.digitsOnly],
                  longueurMax: 9,
                  placeholder: l10n.vendeurPrixDeBase,
                  actif: actif,
                ),
              ),
              Expanded(
                child: ChampDropp(
                  libelle: l10n.vendeurStock,
                  controleur: ligne.stock,
                  validateur: validerStock,
                  typeClavier: TextInputType.number,
                  formateurs: [FilteringTextInputFormatter.digitsOnly],
                  longueurMax: 6,
                  actif: actif,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Titre extends StatelessWidget {
  const _Titre(this.texte, {this.aide});

  final String texte;
  final String? aide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacements.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(texte, style: theme.textTheme.titleMedium),
          if (aide != null)
            Text(
              aide!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _Unite extends StatelessWidget {
  const _Unite(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: Espacements.m),
    child: Center(
      widthFactor: 1,
      child: Text(texte, style: Theme.of(context).textTheme.labelMedium),
    ),
  );
}
