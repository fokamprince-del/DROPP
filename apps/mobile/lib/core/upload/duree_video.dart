import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:video_player/video_player.dart';

/// Durée d'une vidéo locale, ou `null` si elle ne peut pas être lue.
Future<Duration?> lireDureeVideo(XFile fichier) async {
  final controleur = VideoPlayerController.file(File(fichier.path));
  try {
    await controleur.initialize();
    final duree = controleur.value.duration;
    return duree > Duration.zero ? duree : null;
  } on Object {
    return null;
  } finally {
    await controleur.dispose();
  }
}
