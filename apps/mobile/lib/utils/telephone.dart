import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// Pays supposé quand le numéro est saisi sans indicatif.
const paysParDefaut = IsoCode.CM;
const indicatifParDefaut = '+237 ';

/// Renvoie le numéro au format international (`+237670000001`), ou `null`
/// s'il est vide ou invalide. C'est ce format qui est envoyé à l'API, à
/// l'inscription comme à la connexion.
String? normaliserTelephone(String saisie, {IsoCode pays = paysParDefaut}) {
  var brut = saisie.replaceAll(RegExp(r'[\s().-]'), '');
  if (brut.isEmpty) return null;
  if (brut.startsWith('00')) brut = '+${brut.substring(2)}';

  try {
    final numero = brut.startsWith('+')
        ? PhoneNumber.parse(brut)
        : PhoneNumber.parse(brut, destinationCountry: pays);
    return numero.isValid() ? numero.international : null;
  } on Exception {
    return null;
  }
}

/// `+237670000001` → `+237670 •• •• 01`. Les numéros trop courts restent tels quels.
String masquerTelephone(String international) {
  if (international.length < 9) return international;
  final fin = international.length;
  return '${international.substring(0, fin - 6)} •• •• ${international.substring(fin - 2)}';
}

/// Opérateur probable d'un mobile camerounais au format international
/// (`+2376…`) : `'mtn'`, `'orange'` ou `null` si inconnu. Indicatif seulement
/// (portabilité) : le client peut toujours choisir l'autre moyen.
String? operateurProbable(String international) {
  final m = RegExp(r'^\+2376(\d)(\d)').firstMatch(international);
  if (m == null) return null;
  final a = int.parse(m.group(1)!);
  final b = int.parse(m.group(2)!);
  if (a == 7) return 'mtn';
  if (a == 9) return 'orange';
  if (a == 5) return b <= 4 ? 'mtn' : 'orange';
  if (a == 8) {
    if (b <= 4) return 'mtn';
    if (b >= 6) return 'orange';
  }
  return null;
}
