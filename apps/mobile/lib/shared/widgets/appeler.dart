import 'package:url_launcher/url_launcher.dart';

/// Ouvre le composeur avec ce numéro (rien n'est appelé sans l'utilisateur).
Future<bool> appeler(String numero) =>
    launchUrl(Uri(scheme: 'tel', path: numero.replaceAll(' ', '')));
