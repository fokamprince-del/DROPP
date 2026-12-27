import '../../../shared/forms/erreur_champ.dart';

/// Mêmes bornes que l'API (`CreerProduitDto`).
const longueurMinNomProduit = 3;
const longueurMaxNomProduit = 200;
const longueurMinDescription = 10;
const longueurMaxDescription = 5000;

/// Prix maximal accepté par l'app (la base stocke 12 chiffres).
const prixMax = 100000000;

/// Stock maximal par variante saisi depuis l'app.
const stockMax = 100000;

ErreurChamp? validerNomProduit(String? valeur) {
  final texte = valeur?.trim() ?? '';
  if (texte.isEmpty) return ErreurChamp.requis;
  return texte.length < longueurMinNomProduit ? ErreurChamp.nomTropCourt : null;
}

ErreurChamp? validerDescription(String? valeur) {
  final texte = valeur?.trim() ?? '';
  if (texte.isEmpty) return ErreurChamp.requis;
  return texte.length < longueurMinDescription
      ? ErreurChamp.descriptionTropCourte
      : null;
}

/// Prix en FCFA, entier strictement positif.
ErreurChamp? validerPrix(String? valeur) {
  final texte = valeur?.trim() ?? '';
  if (texte.isEmpty) return ErreurChamp.requis;
  final prix = int.tryParse(texte);
  return prix == null || prix <= 0 || prix > prixMax
      ? ErreurChamp.montantInvalide
      : null;
}

/// Prix facultatif d'une variante (vide : prix de base).
ErreurChamp? validerPrixFacultatif(String? valeur) {
  final texte = valeur?.trim() ?? '';
  return texte.isEmpty ? null : validerPrix(texte);
}

/// Stock : entier de 0 à [stockMax].
ErreurChamp? validerStock(String? valeur) {
  final texte = valeur?.trim() ?? '';
  if (texte.isEmpty) return ErreurChamp.requis;
  final stock = int.tryParse(texte);
  return stock == null || stock < 0 || stock > stockMax
      ? ErreurChamp.montantInvalide
      : null;
}

/// Nom d'une variante d'après ses attributs (« M / Rouge »), sinon
/// « Standard » ou le numéro de la variante.
String nomVariante(
  Map<String, String> attributs, {
  required int numero,
  required String standard,
  required String Function(int) numerotee,
}) {
  if (attributs.isNotEmpty) return attributs.values.join(' / ');
  return numero == 1 ? standard : numerotee(numero);
}
