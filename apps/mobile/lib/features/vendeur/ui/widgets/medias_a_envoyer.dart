import 'dart:io';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/l10n/contexte_l10n.dart';
import '../../../../core/upload/choix_media.dart';
import '../../../../core/upload/duree_video.dart';
import '../../../../core/upload/service_upload.dart';
import '../../../../shared/theme/espacements.dart';
import '../../../../shared/theme/icons.dart';
import '../../../../shared/theme/rayons.dart';
import '../../../../shared/widgets/message_temporaire.dart';
import '../../../../utils/format.dart';

/// Photo ou vidéo choisie dans un formulaire vendeur, avec son état d'envoi.
/// Un média [envoye] n'est jamais renvoyé quand on relance l'enregistrement.
class MediaAEnvoyer {
  MediaAEnvoyer(this.fichier, {this.duree});

  final FichierLocal fichier;

  /// Vidéos seulement.
  final Duration? duree;

  /// De 0 à 1 pendant l'envoi.
  double progression = 0;
  bool envoye = false;
}

/// Ouvre le choix galerie / caméra et vérifie le fichier (format, taille et,
/// pour une vidéo, [dureeMaxVideo]). Affiche la raison d'un refus et renvoie
/// `null` dans ce cas comme en cas d'annulation.
Future<MediaAEnvoyer?> choisirMediaVendeur(
  BuildContext context, {
  bool video = true,
  Duration? dureeMaxVideo,
}) async {
  final l10n = context.l10n;
  try {
    final fichier = await choisirMedia(
      context,
      video: video,
      dureeMaxVideo: dureeMaxVideo ?? const Duration(minutes: 3),
    );
    if (fichier == null) return null;
    if (!fichier.estVideo) return MediaAEnvoyer(fichier);

    final duree = await lireDureeVideo(fichier.fichier);
    // Tolérance d'une demi-seconde : la caméra coupe rarement pile.
    if (dureeMaxVideo != null &&
        duree != null &&
        duree > dureeMaxVideo + const Duration(milliseconds: 500)) {
      if (context.mounted) {
        afficherMessageTemporaire(
          context,
          l10n.vendeurVideoTropLongue(dureeMaxVideo.inSeconds),
        );
      }
      return null;
    }
    return MediaAEnvoyer(fichier, duree: duree);
  } on FichierRefuse catch (e) {
    if (context.mounted) {
      afficherMessageTemporaire(context, switch (e.raison) {
        FichierRefuseRaison.formatNonSupporte => l10n.kycFormatNonSupporte,
        FichierRefuseRaison.indisponible => l10n.kycCameraIndisponible,
        _ => l10n.fichierTropGros(e.tailleMaxMo ?? 0),
      });
    }
    return null;
  }
}

/// Grille des médias d'un formulaire : vignettes, retrait, progression
/// d'envoi et case « ajouter » tant que [maximum] n'est pas atteint.
class GrilleMedias extends StatelessWidget {
  const GrilleMedias({
    super.key,
    required this.medias,
    required this.maximum,
    required this.surAjout,
    required this.surRetrait,
    this.actif = true,
  });

  final List<MediaAEnvoyer> medias;
  final int maximum;
  final VoidCallback surAjout;
  final ValueChanged<MediaAEnvoyer> surRetrait;
  final bool actif;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final schema = Theme.of(context).colorScheme;
    final peutAjouter = actif && medias.length < maximum;

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: Espacements.s,
      crossAxisSpacing: Espacements.s,
      children: [
        for (final (i, m) in medias.indexed)
          _Vignette(
            media: m,
            couverture: i == 0,
            // Un média déjà arrivé chez l'API ne se retire plus d'ici.
            surRetrait: actif && !m.envoye ? () => surRetrait(m) : null,
          ),
        if (medias.length < maximum)
          Semantics(
            button: true,
            label: l10n.vendeurAjouterMedia,
            excludeSemantics: true,
            child: InkWell(
              onTap: peutAjouter ? surAjout : null,
              borderRadius: Rayons.borduresCarte,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: Rayons.borduresCarte,
                  border: Border.all(color: schema.outline),
                  color: schema.surfaceContainerHighest,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FaIcon(IconesDropp.add, color: schema.primary),
                    const SizedBox(height: Espacements.xs),
                    Text(
                      '${medias.length}/$maximum',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Vignette extends StatelessWidget {
  const _Vignette({
    required this.media,
    required this.couverture,
    required this.surRetrait,
  });

  final MediaAEnvoyer media;
  final bool couverture;
  final VoidCallback? surRetrait;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final schema = Theme.of(context).colorScheme;
    final enCours = media.progression > 0 && !media.envoye;

    return ClipRRect(
      borderRadius: Rayons.borduresCarte,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (media.fichier.estVideo)
            ColoredBox(
              color: schema.inverseSurface,
              child: Center(
                child: FaIcon(IconesDropp.play, color: schema.onInverseSurface),
              ),
            )
          else
            Image.file(
              File(media.fichier.fichier.path),
              fit: BoxFit.cover,
              cacheWidth: 300,
            ),
          if (media.fichier.estVideo && media.duree != null)
            Positioned(
              right: Espacements.xs,
              bottom: Espacements.xs,
              child: _Pastille(formaterDuree(media.duree!)),
            ),
          if (couverture)
            Positioned(
              left: Espacements.xs,
              bottom: Espacements.xs,
              child: _Pastille(l10n.vendeurCouverture),
            ),
          if (enCours)
            ColoredBox(
              color: Colors.black45,
              child: Center(
                child: CircularProgressIndicator(
                  value: media.progression,
                  color: Colors.white,
                ),
              ),
            ),
          if (media.envoye)
            const Positioned(
              right: Espacements.xs,
              top: Espacements.xs,
              child: FaIcon(IconesDropp.valide, color: Colors.white, size: 18),
            ),
          if (surRetrait != null)
            Positioned(
              right: 0,
              top: 0,
              child: IconButton(
                tooltip: l10n.vendeurRetirerMedia,
                onPressed: surRetrait,
                style: IconButton.styleFrom(backgroundColor: Colors.black45),
                icon: const FaIcon(
                  IconesDropp.close,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Pastille extends StatelessWidget {
  const _Pastille(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      texte,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: Colors.white),
    ),
  );
}
