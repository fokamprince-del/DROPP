import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @nomApp.
  ///
  /// In fr, this message translates to:
  /// **'DROPP'**
  String get nomApp;

  /// No description provided for @navAccueil.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navAccueil;

  /// No description provided for @navDecouvrir.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir'**
  String get navDecouvrir;

  /// No description provided for @navPanier.
  ///
  /// In fr, this message translates to:
  /// **'Panier'**
  String get navPanier;

  /// No description provided for @navMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navProfil.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfil;

  /// No description provided for @baselineApp.
  ///
  /// In fr, this message translates to:
  /// **'Le marché camerounais dans ta poche'**
  String get baselineApp;

  /// No description provided for @navPanierArticles.
  ///
  /// In fr, this message translates to:
  /// **'Panier, {count, plural, =1{1 article} other{{count} articles}}'**
  String navPanierArticles(int count);

  /// No description provided for @navMessagesNonLus.
  ///
  /// In fr, this message translates to:
  /// **'Messages, {count, plural, =1{1 non lu} other{{count} non lus}}'**
  String navMessagesNonLus(int count);

  /// No description provided for @champPrenom.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get champPrenom;

  /// No description provided for @champNom.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get champNom;

  /// No description provided for @champSexe.
  ///
  /// In fr, this message translates to:
  /// **'Sexe'**
  String get champSexe;

  /// No description provided for @sexeMasculin.
  ///
  /// In fr, this message translates to:
  /// **'Homme'**
  String get sexeMasculin;

  /// No description provided for @sexeFeminin.
  ///
  /// In fr, this message translates to:
  /// **'Femme'**
  String get sexeFeminin;

  /// No description provided for @sexeAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get sexeAutre;

  /// No description provided for @champTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get champTelephone;

  /// No description provided for @champEmailFacultatif.
  ///
  /// In fr, this message translates to:
  /// **'Email (facultatif)'**
  String get champEmailFacultatif;

  /// No description provided for @champMotDePasse.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get champMotDePasse;

  /// No description provided for @champIdentifiantPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'+2376******** '**
  String get champIdentifiantPlaceholder;

  /// No description provided for @erreurRequis.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire'**
  String get erreurRequis;

  /// No description provided for @erreurTelephoneInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone invalide'**
  String get erreurTelephoneInvalide;

  /// No description provided for @erreurEmailInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email invalide'**
  String get erreurEmailInvalide;

  /// No description provided for @erreurMotDePasseCourt.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum'**
  String get erreurMotDePasseCourt;

  /// No description provided for @erreurCodeIncomplet.
  ///
  /// In fr, this message translates to:
  /// **'Saisis les 6 chiffres du code'**
  String get erreurCodeIncomplet;

  /// No description provided for @forceMotDePasse1.
  ///
  /// In fr, this message translates to:
  /// **'Faible. Utilise 8 caractères minimum, avec lettres et chiffres.'**
  String get forceMotDePasse1;

  /// No description provided for @forceMotDePasse2.
  ///
  /// In fr, this message translates to:
  /// **'Moyen. Ajoute des chiffres ou des majuscules.'**
  String get forceMotDePasse2;

  /// No description provided for @forceMotDePasse3.
  ///
  /// In fr, this message translates to:
  /// **'Solide. Ajoute un symbole pour le rendre très solide.'**
  String get forceMotDePasse3;

  /// No description provided for @forceMotDePasse4.
  ///
  /// In fr, this message translates to:
  /// **'Très solide.'**
  String get forceMotDePasse4;

  /// No description provided for @champCode.
  ///
  /// In fr, this message translates to:
  /// **'Code de vérification'**
  String get champCode;

  /// No description provided for @motDePasseAfficher.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get motDePasseAfficher;

  /// No description provided for @motDePasseMasquer.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get motDePasseMasquer;

  /// No description provided for @champIdentifiant.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone ou email'**
  String get champIdentifiant;

  /// No description provided for @champNouveauMotDePasse.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get champNouveauMotDePasse;

  /// No description provided for @erreurIdentifiantInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Numéro ou email invalide'**
  String get erreurIdentifiantInvalide;

  /// No description provided for @erreurReseau.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion internet.'**
  String get erreurReseau;

  /// No description provided for @erreurDelai.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur met trop de temps à répondre. Réessaie.'**
  String get erreurDelai;

  /// No description provided for @erreurTropDeTentatives.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Patiente une minute avant de réessayer.'**
  String get erreurTropDeTentatives;

  /// No description provided for @erreurServeur.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur rencontre un problème. Réessaie plus tard.'**
  String get erreurServeur;

  /// No description provided for @erreurInterdit.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte ne peut pas être utilisé pour le moment.'**
  String get erreurInterdit;

  /// No description provided for @erreurRequeteInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Vérifie les informations saisies.'**
  String get erreurRequeteInvalide;

  /// No description provided for @erreurInconnue.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessaie.'**
  String get erreurInconnue;

  /// No description provided for @erreurIdentifiantsIncorrects.
  ///
  /// In fr, this message translates to:
  /// **'Identifiants incorrects.'**
  String get erreurIdentifiantsIncorrects;

  /// No description provided for @erreurCompteExistant.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec ce numéro ou cet email.'**
  String get erreurCompteExistant;

  /// No description provided for @erreurCodeIncorrect.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect ou expiré. Vérifie-le ou demande-en un nouveau.'**
  String get erreurCodeIncorrect;

  /// No description provided for @erreurCodeExpire.
  ///
  /// In fr, this message translates to:
  /// **'Code expiré ou trop d\'essais. Demande un nouveau code.'**
  String get erreurCodeExpire;

  /// No description provided for @erreurVerificationExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Vérification expirée. Recommence depuis le début.'**
  String get erreurVerificationExpiree;

  /// No description provided for @erreurRequeteEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Une demande identique est en cours. Patiente un instant.'**
  String get erreurRequeteEnCours;

  /// No description provided for @sessionExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Ta session a expiré. Reconnecte-toi.'**
  String get sessionExpiree;

  /// No description provided for @inscriptionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Crée ton compte'**
  String get inscriptionTitre;

  /// No description provided for @inscriptionSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Un code d\'activation te sera envoyé par SMS.'**
  String get inscriptionSousTitre;

  /// No description provided for @inscriptionBouton.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir le code par SMS'**
  String get inscriptionBouton;

  /// No description provided for @inscriptionConditions.
  ///
  /// In fr, this message translates to:
  /// **'En continuant, tu acceptes les conditions d\'utilisation.'**
  String get inscriptionConditions;

  /// No description provided for @continuer.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continuer;

  /// No description provided for @inscriptionSousTitreIdentite.
  ///
  /// In fr, this message translates to:
  /// **'Dis-nous qui tu es.'**
  String get inscriptionSousTitreIdentite;

  /// No description provided for @inscriptionSousTitreCompte.
  ///
  /// In fr, this message translates to:
  /// **'Choisis comment te connecter. Un code d\'activation te sera envoyé par SMS.'**
  String get inscriptionSousTitreCompte;

  /// No description provided for @jaiDejaUnCompte.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà un compte'**
  String get jaiDejaUnCompte;

  /// No description provided for @connexionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Content de te revoir'**
  String get connexionTitre;

  /// No description provided for @connexionSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Connecte-toi avec ton numéro ou ton email.'**
  String get connexionSousTitre;

  /// No description provided for @connexionBouton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get connexionBouton;

  /// No description provided for @creerUnCompte.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get creerUnCompte;

  /// No description provided for @motDePasseOublieLien.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get motDePasseOublieLien;

  /// No description provided for @ouSeparateur.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get ouSeparateur;

  /// No description provided for @googleSeConnecter.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter avec Google'**
  String get googleSeConnecter;

  /// No description provided for @googleSInscrire.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire avec Google'**
  String get googleSInscrire;

  /// No description provided for @fonctionnaliteBientot.
  ///
  /// In fr, this message translates to:
  /// **'Cette fonctionnalité n\'est pas encore disponible.'**
  String get fonctionnaliteBientot;

  /// No description provided for @codeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Entre le code reçu par SMS'**
  String get codeTitre;

  /// No description provided for @codeEnvoyeA.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé au {numero}. Valable 5 minutes.'**
  String codeEnvoyeA(String numero);

  /// No description provided for @codeEnvoyeAuCompte.
  ///
  /// In fr, this message translates to:
  /// **'Un code vient d\'être envoyé par SMS au numéro de ton compte. Valable 5 minutes.'**
  String get codeEnvoyeAuCompte;

  /// No description provided for @codeVerifier.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get codeVerifier;

  /// No description provided for @renvoyerCode.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code'**
  String get renvoyerCode;

  /// No description provided for @renvoyerCodeDans.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code dans {duree}'**
  String renvoyerCodeDans(String duree);

  /// No description provided for @oubliTitre.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get oubliTitre;

  /// No description provided for @oubliSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Saisis ton numéro ou ton email. Si un compte existe, un code te sera envoyé.'**
  String get oubliSousTitre;

  /// No description provided for @oubliSecurite.
  ///
  /// In fr, this message translates to:
  /// **'Par sécurité, toutes tes sessions seront déconnectées après le changement.'**
  String get oubliSecurite;

  /// No description provided for @oubliBouton.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir un code'**
  String get oubliBouton;

  /// No description provided for @reinitTitre.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get reinitTitre;

  /// No description provided for @reinitSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Saisis le code reçu, puis choisis un nouveau mot de passe.'**
  String get reinitSousTitre;

  /// No description provided for @reinitBouton.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get reinitBouton;

  /// No description provided for @reessayer.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get reessayer;

  /// No description provided for @rienAAfficher.
  ///
  /// In fr, this message translates to:
  /// **'Rien à afficher pour le moment.'**
  String get rienAAfficher;

  /// No description provided for @tempsInstant.
  ///
  /// In fr, this message translates to:
  /// **'à l\'instant'**
  String get tempsInstant;

  /// No description provided for @tempsMinutes.
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} min'**
  String tempsMinutes(int n);

  /// No description provided for @tempsHeures.
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} h'**
  String tempsHeures(int n);

  /// No description provided for @tempsJours.
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} j'**
  String tempsJours(int n);

  /// No description provided for @filPourToi.
  ///
  /// In fr, this message translates to:
  /// **'Pour toi'**
  String get filPourToi;

  /// No description provided for @filAbonnements.
  ///
  /// In fr, this message translates to:
  /// **'Abonnements'**
  String get filAbonnements;

  /// No description provided for @filPourToiVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune publication pour le moment. Reviens bientôt !'**
  String get filPourToiVide;

  /// No description provided for @filAbonnementsVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Ton fil est encore vide'**
  String get filAbonnementsVideTitre;

  /// No description provided for @filAbonnementsVideTexte.
  ///
  /// In fr, this message translates to:
  /// **'Suis des boutiques pour voir leurs nouveautés ici en premier.'**
  String get filAbonnementsVideTexte;

  /// No description provided for @filDecouvrirBoutiques.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir des boutiques'**
  String get filDecouvrirBoutiques;

  /// No description provided for @filConnexionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Connecte-toi pour suivre des boutiques'**
  String get filConnexionTitre;

  /// No description provided for @filConnexionTexte.
  ///
  /// In fr, this message translates to:
  /// **'Les nouveautés des boutiques que tu suis apparaîtront ici.'**
  String get filConnexionTexte;

  /// No description provided for @publicationTitre.
  ///
  /// In fr, this message translates to:
  /// **'Publication'**
  String get publicationTitre;

  /// No description provided for @publicationOuvrir.
  ///
  /// In fr, this message translates to:
  /// **'Voir la publication de {boutique}'**
  String publicationOuvrir(String boutique);

  /// No description provided for @publicationVues.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucune vue} =1{1 vue} other{{count} vues}}'**
  String publicationVues(int count);

  /// No description provided for @publicationLikes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun j\'aime} =1{1 j\'aime} other{{count} j\'aime}}'**
  String publicationLikes(int count);

  /// No description provided for @publicationCommentaires.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun commentaire} =1{1 commentaire} other{{count} commentaires}}'**
  String publicationCommentaires(int count);

  /// No description provided for @publicationAbonnes.
  ///
  /// In fr, this message translates to:
  /// **'Réservée aux abonnés'**
  String get publicationAbonnes;

  /// No description provided for @publicationProduits.
  ///
  /// In fr, this message translates to:
  /// **'Dans cette publication'**
  String get publicationProduits;

  /// No description provided for @mediaVideo.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo'**
  String get mediaVideo;

  /// No description provided for @mediaPosition.
  ///
  /// In fr, this message translates to:
  /// **'{position}/{total}'**
  String mediaPosition(int position, int total);

  /// No description provided for @videoIllisible.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de lire la vidéo. Touche pour réessayer.'**
  String get videoIllisible;

  /// No description provided for @storyDe.
  ///
  /// In fr, this message translates to:
  /// **'Story de {boutique}'**
  String storyDe(String boutique);

  /// No description provided for @storyNouvelle.
  ///
  /// In fr, this message translates to:
  /// **'{boutique}, nouvelle story'**
  String storyNouvelle(String boutique);

  /// No description provided for @storySuivante.
  ///
  /// In fr, this message translates to:
  /// **'Story suivante'**
  String get storySuivante;

  /// No description provided for @storyPrecedente.
  ///
  /// In fr, this message translates to:
  /// **'Story précédente'**
  String get storyPrecedente;

  /// No description provided for @storyFermer.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get storyFermer;

  /// No description provided for @storyIllisible.
  ///
  /// In fr, this message translates to:
  /// **'Cette story ne peut pas être affichée.'**
  String get storyIllisible;

  /// No description provided for @annuler.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get annuler;

  /// No description provided for @supprimer.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get supprimer;

  /// No description provided for @erreurActionInterdite.
  ///
  /// In fr, this message translates to:
  /// **'Action impossible avec ce compte. Vérifie ton numéro de téléphone.'**
  String get erreurActionInterdite;

  /// No description provided for @erreurContenuIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Ce contenu n\'est plus disponible.'**
  String get erreurContenuIntrouvable;

  /// No description provided for @favoriAjouter.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get favoriAjouter;

  /// No description provided for @favoriRetirer.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get favoriRetirer;

  /// No description provided for @partageTitre.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get partageTitre;

  /// No description provided for @partageCopierLien.
  ///
  /// In fr, this message translates to:
  /// **'Copier le lien'**
  String get partageCopierLien;

  /// No description provided for @partageLienCopie.
  ///
  /// In fr, this message translates to:
  /// **'Lien copié'**
  String get partageLienCopie;

  /// No description provided for @partageWhatsAppAbsent.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir WhatsApp sur cet appareil.'**
  String get partageWhatsAppAbsent;

  /// No description provided for @partageTexte.
  ///
  /// In fr, this message translates to:
  /// **'Découvre {boutique} sur DROPP : {lien}'**
  String partageTexte(String boutique, String lien);

  /// No description provided for @commentairesTitre.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Commentaires} =1{1 commentaire} other{{count} commentaires}}'**
  String commentairesTitre(int count);

  /// No description provided for @commentairesVide.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de commentaire. Sois le premier !'**
  String get commentairesVide;

  /// No description provided for @commentairesVoirReponses.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Voir 1 autre réponse} other{Voir {count} autres réponses}}'**
  String commentairesVoirReponses(int count);

  /// No description provided for @commentairesConnexion.
  ///
  /// In fr, this message translates to:
  /// **'Connecte-toi pour commenter'**
  String get commentairesConnexion;

  /// No description provided for @commentaireRepondre.
  ///
  /// In fr, this message translates to:
  /// **'Répondre'**
  String get commentaireRepondre;

  /// No description provided for @commentaireCreateur.
  ///
  /// In fr, this message translates to:
  /// **'Créateur'**
  String get commentaireCreateur;

  /// No description provided for @commentaireReponseA.
  ///
  /// In fr, this message translates to:
  /// **'Réponse à {auteur}'**
  String commentaireReponseA(String auteur);

  /// No description provided for @commentairePlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un commentaire… (@pseudo pour mentionner)'**
  String get commentairePlaceholder;

  /// No description provided for @commentairePublier.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get commentairePublier;

  /// No description provided for @commentaireSupprimerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce commentaire ?'**
  String get commentaireSupprimerTitre;

  /// No description provided for @commentaireSupprimerTexte.
  ///
  /// In fr, this message translates to:
  /// **'Il disparaîtra pour tout le monde, avec ses réponses.'**
  String get commentaireSupprimerTexte;

  /// No description provided for @rechercheIndice.
  ///
  /// In fr, this message translates to:
  /// **'Robe, téléphone, boutique…'**
  String get rechercheIndice;

  /// No description provided for @rechercheEffacer.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get rechercheEffacer;

  /// No description provided for @decouvrirProduits.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get decouvrirProduits;

  /// No description provided for @decouvrirBoutiques.
  ///
  /// In fr, this message translates to:
  /// **'Boutiques'**
  String get decouvrirBoutiques;

  /// No description provided for @catalogueTout.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get catalogueTout;

  /// No description provided for @catalogueVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit avec ces filtres'**
  String get catalogueVide;

  /// No description provided for @catalogueEffacerFiltres.
  ///
  /// In fr, this message translates to:
  /// **'Effacer les filtres'**
  String get catalogueEffacerFiltres;

  /// No description provided for @boutiquesVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune boutique trouvée'**
  String get boutiquesVide;

  /// No description provided for @triRecents.
  ///
  /// In fr, this message translates to:
  /// **'Plus récents'**
  String get triRecents;

  /// No description provided for @triPrixCroissant.
  ///
  /// In fr, this message translates to:
  /// **'Prix croissant'**
  String get triPrixCroissant;

  /// No description provided for @triPrixDecroissant.
  ///
  /// In fr, this message translates to:
  /// **'Prix décroissant'**
  String get triPrixDecroissant;

  /// No description provided for @triPopulaires.
  ///
  /// In fr, this message translates to:
  /// **'Les plus aimés'**
  String get triPopulaires;

  /// No description provided for @filtresTitre.
  ///
  /// In fr, this message translates to:
  /// **'Filtres'**
  String get filtresTitre;

  /// No description provided for @filtresPrix.
  ///
  /// In fr, this message translates to:
  /// **'Prix (FCFA)'**
  String get filtresPrix;

  /// No description provided for @filtresPrixMin.
  ///
  /// In fr, this message translates to:
  /// **'Min'**
  String get filtresPrixMin;

  /// No description provided for @filtresPrixMax.
  ///
  /// In fr, this message translates to:
  /// **'Max'**
  String get filtresPrixMax;

  /// No description provided for @filtresTri.
  ///
  /// In fr, this message translates to:
  /// **'Trier par'**
  String get filtresTri;

  /// No description provided for @filtresEnStock.
  ///
  /// In fr, this message translates to:
  /// **'En stock uniquement'**
  String get filtresEnStock;

  /// No description provided for @filtresReinitialiser.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get filtresReinitialiser;

  /// No description provided for @filtresAppliquer.
  ///
  /// In fr, this message translates to:
  /// **'Voir les produits'**
  String get filtresAppliquer;

  /// No description provided for @prixMoinsDe.
  ///
  /// In fr, this message translates to:
  /// **'Moins de {montant}'**
  String prixMoinsDe(String montant);

  /// No description provided for @prixPlusDe.
  ///
  /// In fr, this message translates to:
  /// **'Plus de {montant}'**
  String prixPlusDe(String montant);

  /// No description provided for @prixAPartirDe.
  ///
  /// In fr, this message translates to:
  /// **'À partir de {prix}'**
  String prixAPartirDe(String prix);

  /// No description provided for @stockEnStock.
  ///
  /// In fr, this message translates to:
  /// **'En stock'**
  String get stockEnStock;

  /// No description provided for @stockRupture.
  ///
  /// In fr, this message translates to:
  /// **'Rupture de stock'**
  String get stockRupture;

  /// No description provided for @stockPlusQue.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Plus qu\'1 en stock} other{Plus que {count} en stock}}'**
  String stockPlusQue(int count);

  /// No description provided for @varianteNumero.
  ///
  /// In fr, this message translates to:
  /// **'Option {numero}'**
  String varianteNumero(int numero);

  /// No description provided for @avisTitre.
  ///
  /// In fr, this message translates to:
  /// **'Avis'**
  String get avisTitre;

  /// No description provided for @avisTitreNombre.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Avis} other{Avis ({count})}}'**
  String avisTitreNombre(int count);

  /// No description provided for @avisNombre.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun avis} =1{1 avis} other{{count} avis}}'**
  String avisNombre(int count);

  /// No description provided for @avisAucun.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore d\'avis sur ce produit.'**
  String get avisAucun;

  /// No description provided for @avisVoirTous.
  ///
  /// In fr, this message translates to:
  /// **'Voir les {count} avis'**
  String avisVoirTous(int count);

  /// No description provided for @avisNote.
  ///
  /// In fr, this message translates to:
  /// **'{note} étoiles sur 5'**
  String avisNote(int note);

  /// No description provided for @avisMoyenne.
  ///
  /// In fr, this message translates to:
  /// **'Note moyenne : {note} sur 5'**
  String avisMoyenne(String note);

  /// No description provided for @avisAchatVerifie.
  ///
  /// In fr, this message translates to:
  /// **'Achat vérifié'**
  String get avisAchatVerifie;

  /// No description provided for @boutiqueSuivre.
  ///
  /// In fr, this message translates to:
  /// **'Suivre'**
  String get boutiqueSuivre;

  /// No description provided for @boutiqueAbonne.
  ///
  /// In fr, this message translates to:
  /// **'Abonné'**
  String get boutiqueAbonne;

  /// No description provided for @boutiqueAbonnes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun abonné} =1{1 abonné} other{{count} abonnés}}'**
  String boutiqueAbonnes(int count);

  /// No description provided for @boutiqueAbonnesLibelle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{abonné} other{abonnés}}'**
  String boutiqueAbonnesLibelle(int count);

  /// No description provided for @boutiqueProduitsLibelle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{produit} other{produits}}'**
  String boutiqueProduitsLibelle(int count);

  /// No description provided for @boutiquePublications.
  ///
  /// In fr, this message translates to:
  /// **'Publications'**
  String get boutiquePublications;

  /// No description provided for @boutiqueAucunProduit.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit en ligne pour le moment.'**
  String get boutiqueAucunProduit;

  /// No description provided for @boutiqueAucunePublication.
  ///
  /// In fr, this message translates to:
  /// **'Aucune publication pour le moment.'**
  String get boutiqueAucunePublication;

  /// No description provided for @abonnementsTitre.
  ///
  /// In fr, this message translates to:
  /// **'Mes abonnements'**
  String get abonnementsTitre;

  /// No description provided for @abonnementsVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Tu ne suis encore aucune boutique'**
  String get abonnementsVideTitre;

  /// No description provided for @abonnementsDepuis.
  ///
  /// In fr, this message translates to:
  /// **'Abonné depuis le {date}'**
  String abonnementsDepuis(String date);

  /// No description provided for @champEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email'**
  String get champEmail;

  /// No description provided for @erreurEmailUtilisee.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse email est déjà utilisée.'**
  String get erreurEmailUtilisee;

  /// No description provided for @erreurMotDePasseIncorrect.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe incorrect.'**
  String get erreurMotDePasseIncorrect;

  /// No description provided for @emailTitre.
  ///
  /// In fr, this message translates to:
  /// **'Confirme ton adresse email'**
  String get emailTitre;

  /// No description provided for @emailSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Nous avons envoyé un code à {email}. Elle servira à récupérer ton compte.'**
  String emailSousTitre(String email);

  /// No description provided for @emailConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get emailConfirmer;

  /// No description provided for @emailConfirmee.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email confirmée.'**
  String get emailConfirmee;

  /// No description provided for @emailPlusTard.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get emailPlusTard;

  /// No description provided for @emailChangerLien.
  ///
  /// In fr, this message translates to:
  /// **'Changer d\'adresse'**
  String get emailChangerLien;

  /// No description provided for @emailAjouterTitre.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute ton adresse email'**
  String get emailAjouterTitre;

  /// No description provided for @emailChangerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Changer d\'adresse email'**
  String get emailChangerTitre;

  /// No description provided for @emailChangerSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Un code sera envoyé à la nouvelle adresse. L\'ancienne reste active jusqu\'à la confirmation.'**
  String get emailChangerSousTitre;

  /// No description provided for @emailRecevoirCode.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir le code'**
  String get emailRecevoirCode;

  /// No description provided for @emailTitreConfirmee.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email confirmée'**
  String get emailTitreConfirmee;

  /// No description provided for @emailDejaConfirmee.
  ///
  /// In fr, this message translates to:
  /// **'{email} est confirmée. Tu peux t\'en servir pour récupérer ton compte.'**
  String emailDejaConfirmee(String email);

  /// No description provided for @enregistrer.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get enregistrer;

  /// No description provided for @aujourdhui.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get aujourdhui;

  /// No description provided for @hier.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get hier;

  /// No description provided for @mediaGaleriePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo de la galerie'**
  String get mediaGaleriePhoto;

  /// No description provided for @mediaPrendrePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get mediaPrendrePhoto;

  /// No description provided for @mediaGalerieVideo.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo de la galerie'**
  String get mediaGalerieVideo;

  /// No description provided for @mediaFilmer.
  ///
  /// In fr, this message translates to:
  /// **'Filmer une vidéo'**
  String get mediaFilmer;

  /// No description provided for @fichierTropGros.
  ///
  /// In fr, this message translates to:
  /// **'Fichier trop volumineux : {mo} Mo au maximum.'**
  String fichierTropGros(int mo);

  /// No description provided for @fichierFormatRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Format non pris en charge. Choisis une photo (JPEG, PNG, WebP) ou une vidéo (MP4, MOV).'**
  String get fichierFormatRefuse;

  /// No description provided for @panierVide.
  ///
  /// In fr, this message translates to:
  /// **'Ton panier est vide'**
  String get panierVide;

  /// No description provided for @panierVideTexte.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute des articles depuis la fiche d\'un produit.'**
  String get panierVideTexte;

  /// No description provided for @panierNombreArticles.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 article} other{{count} articles}}'**
  String panierNombreArticles(int count);

  /// No description provided for @panierAjouter.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter au panier'**
  String get panierAjouter;

  /// No description provided for @panierChoisirOption.
  ///
  /// In fr, this message translates to:
  /// **'Choisis une option'**
  String get panierChoisirOption;

  /// No description provided for @panierAjoute.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté au panier'**
  String get panierAjoute;

  /// No description provided for @panierVoir.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get panierVoir;

  /// No description provided for @panierStockInsuffisant.
  ///
  /// In fr, this message translates to:
  /// **'Stock insuffisant pour cette quantité.'**
  String get panierStockInsuffisant;

  /// No description provided for @panierStockRestant.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Plus qu\'1 en stock : réduis la quantité} other{Plus que {count} en stock : réduis la quantité}}'**
  String panierStockRestant(int count);

  /// No description provided for @panierIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'Plus disponible : retire-le pour commander'**
  String get panierIndisponible;

  /// No description provided for @panierPrixModifie.
  ///
  /// In fr, this message translates to:
  /// **'Prix mis à jour depuis l\'ajout'**
  String get panierPrixModifie;

  /// No description provided for @panierQuantite.
  ///
  /// In fr, this message translates to:
  /// **'Quantité : {count}'**
  String panierQuantite(int count);

  /// No description provided for @panierMoins.
  ///
  /// In fr, this message translates to:
  /// **'Diminuer la quantité'**
  String get panierMoins;

  /// No description provided for @panierPlus.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter la quantité'**
  String get panierPlus;

  /// No description provided for @panierSousTotal.
  ///
  /// In fr, this message translates to:
  /// **'Sous-total'**
  String get panierSousTotal;

  /// No description provided for @panierLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get panierLivraison;

  /// No description provided for @panierLivraisonPlusTard.
  ///
  /// In fr, this message translates to:
  /// **'Calculée à l\'étape suivante'**
  String get panierLivraisonPlusTard;

  /// No description provided for @panierTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get panierTotal;

  /// No description provided for @panierProtection.
  ///
  /// In fr, this message translates to:
  /// **'Paiement protégé : le vendeur est payé après la livraison.'**
  String get panierProtection;

  /// No description provided for @panierNonCommandable.
  ///
  /// In fr, this message translates to:
  /// **'Retire les articles indisponibles pour commander.'**
  String get panierNonCommandable;

  /// No description provided for @panierCommander.
  ///
  /// In fr, this message translates to:
  /// **'Commander · {prix}'**
  String panierCommander(String prix);

  /// No description provided for @commanderTitre.
  ///
  /// In fr, this message translates to:
  /// **'Passer la commande ?'**
  String get commanderTitre;

  /// No description provided for @commanderTexte.
  ///
  /// In fr, this message translates to:
  /// **'Les articles sont réservés pendant {minutes} minutes, le temps du paiement. Sans paiement, la commande est annulée et le stock rendu.'**
  String commanderTexte(int minutes);

  /// No description provided for @commanderConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Commander'**
  String get commanderConfirmer;

  /// No description provided for @commanderPanierChange.
  ///
  /// In fr, this message translates to:
  /// **'Ton panier a changé (stock ou prix). Vérifie-le avant de commander.'**
  String get commanderPanierChange;

  /// No description provided for @commandesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Mes commandes'**
  String get commandesTitre;

  /// No description provided for @commandesVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande pour le moment'**
  String get commandesVide;

  /// No description provided for @commandeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get commandeTitre;

  /// No description provided for @commandeDu.
  ///
  /// In fr, this message translates to:
  /// **'Commande du {date}'**
  String commandeDu(String date);

  /// No description provided for @commandeAPayerAvant.
  ///
  /// In fr, this message translates to:
  /// **'À payer avant l\'annulation automatique'**
  String get commandeAPayerAvant;

  /// No description provided for @commandeDelaiDepasse.
  ///
  /// In fr, this message translates to:
  /// **'Délai dépassé : la commande va être annulée.'**
  String get commandeDelaiDepasse;

  /// No description provided for @commandePaiementBientot.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement par Mobile Money (MTN MoMo, Orange Money) arrive très bientôt dans l\'application.'**
  String get commandePaiementBientot;

  /// No description provided for @commandeAnnuler.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande'**
  String get commandeAnnuler;

  /// No description provided for @commandeAnnulerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette commande ?'**
  String get commandeAnnulerTitre;

  /// No description provided for @commandeAnnulerTexte.
  ///
  /// In fr, this message translates to:
  /// **'Les articles seront remis en vente.'**
  String get commandeAnnulerTexte;

  /// No description provided for @commandeGarder.
  ///
  /// In fr, this message translates to:
  /// **'Garder'**
  String get commandeGarder;

  /// No description provided for @commandeDejaTraitee.
  ///
  /// In fr, this message translates to:
  /// **'Cette commande a déjà été traitée.'**
  String get commandeDejaTraitee;

  /// No description provided for @statutEnAttentePaiement.
  ///
  /// In fr, this message translates to:
  /// **'En attente de paiement'**
  String get statutEnAttentePaiement;

  /// No description provided for @statutNouvelle.
  ///
  /// In fr, this message translates to:
  /// **'Payée'**
  String get statutNouvelle;

  /// No description provided for @statutEnCours.
  ///
  /// In fr, this message translates to:
  /// **'En préparation'**
  String get statutEnCours;

  /// No description provided for @statutExpediee.
  ///
  /// In fr, this message translates to:
  /// **'Expédiée'**
  String get statutExpediee;

  /// No description provided for @statutLivree.
  ///
  /// In fr, this message translates to:
  /// **'Livrée'**
  String get statutLivree;

  /// No description provided for @statutAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get statutAnnulee;

  /// No description provided for @statutEnLitige.
  ///
  /// In fr, this message translates to:
  /// **'En litige'**
  String get statutEnLitige;

  /// No description provided for @adressesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Mes adresses'**
  String get adressesTitre;

  /// No description provided for @adressesVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune adresse enregistrée'**
  String get adressesVide;

  /// No description provided for @adressesVideTexte.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute une adresse pour être livré plus vite.'**
  String get adressesVideTexte;

  /// No description provided for @adresseAjouter.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une adresse'**
  String get adresseAjouter;

  /// No description provided for @adresseModifier.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'adresse'**
  String get adresseModifier;

  /// No description provided for @adresseSupprimerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette adresse ?'**
  String get adresseSupprimerTitre;

  /// No description provided for @adresseLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get adresseLivraison;

  /// No description provided for @adresseFacturation.
  ///
  /// In fr, this message translates to:
  /// **'Facturation'**
  String get adresseFacturation;

  /// No description provided for @adresseAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get adresseAutre;

  /// No description provided for @adressePrincipale.
  ///
  /// In fr, this message translates to:
  /// **'Principale'**
  String get adressePrincipale;

  /// No description provided for @adresseLigne1.
  ///
  /// In fr, this message translates to:
  /// **'Quartier, rue, point de repère'**
  String get adresseLigne1;

  /// No description provided for @adresseLigne2.
  ///
  /// In fr, this message translates to:
  /// **'Complément (bâtiment, étage…)'**
  String get adresseLigne2;

  /// No description provided for @adresseVille.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get adresseVille;

  /// No description provided for @adresseRegion.
  ///
  /// In fr, this message translates to:
  /// **'Région'**
  String get adresseRegion;

  /// No description provided for @adressePays.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get adressePays;

  /// No description provided for @adresseCodePostal.
  ///
  /// In fr, this message translates to:
  /// **'Code postal'**
  String get adresseCodePostal;

  /// No description provided for @adresseDefinirPrincipale.
  ///
  /// In fr, this message translates to:
  /// **'Adresse principale'**
  String get adresseDefinirPrincipale;

  /// No description provided for @avisANoterTitre.
  ///
  /// In fr, this message translates to:
  /// **'Avis à laisser'**
  String get avisANoterTitre;

  /// No description provided for @avisANoterVide.
  ///
  /// In fr, this message translates to:
  /// **'Rien à noter pour le moment'**
  String get avisANoterVide;

  /// No description provided for @avisANoterVideTexte.
  ///
  /// In fr, this message translates to:
  /// **'Tes articles livrés apparaîtront ici.'**
  String get avisANoterVideTexte;

  /// No description provided for @avisCommandeLe.
  ///
  /// In fr, this message translates to:
  /// **'commandé le {date}'**
  String avisCommandeLe(String date);

  /// No description provided for @avisNoter.
  ///
  /// In fr, this message translates to:
  /// **'Noter'**
  String get avisNoter;

  /// No description provided for @avisTonAvis.
  ///
  /// In fr, this message translates to:
  /// **'Ton avis'**
  String get avisTonAvis;

  /// No description provided for @avisCommentaireIndice.
  ///
  /// In fr, this message translates to:
  /// **'Qualité, taille, livraison… (facultatif)'**
  String get avisCommentaireIndice;

  /// No description provided for @avisPublier.
  ///
  /// In fr, this message translates to:
  /// **'Publier l\'avis'**
  String get avisPublier;

  /// No description provided for @avisModifier.
  ///
  /// In fr, this message translates to:
  /// **'Modifier mon avis'**
  String get avisModifier;

  /// No description provided for @avisSupprimerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ton avis ?'**
  String get avisSupprimerTitre;

  /// No description provided for @avisMesActions.
  ///
  /// In fr, this message translates to:
  /// **'Gérer mon avis'**
  String get avisMesActions;

  /// No description provided for @avisNonModifiable.
  ///
  /// In fr, this message translates to:
  /// **'Un avis n\'est plus modifiable après 30 jours.'**
  String get avisNonModifiable;

  /// No description provided for @avisDejaDonne.
  ///
  /// In fr, this message translates to:
  /// **'Tu as déjà donné ton avis sur cet article.'**
  String get avisDejaDonne;

  /// No description provided for @boutiqueMessage.
  ///
  /// In fr, this message translates to:
  /// **'Message'**
  String get boutiqueMessage;

  /// No description provided for @boutiqueEcrire.
  ///
  /// In fr, this message translates to:
  /// **'Écrire à la boutique'**
  String get boutiqueEcrire;

  /// No description provided for @conversationsVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune conversation'**
  String get conversationsVide;

  /// No description provided for @conversationsVideTexte.
  ///
  /// In fr, this message translates to:
  /// **'Écris à une boutique depuis la fiche d\'un produit ou sa page.'**
  String get conversationsVideTexte;

  /// No description provided for @conversationCompteSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Compte supprimé'**
  String get conversationCompteSupprime;

  /// No description provided for @messageDeMoi.
  ///
  /// In fr, this message translates to:
  /// **'Toi : {texte}'**
  String messageDeMoi(String texte);

  /// No description provided for @messagePhoto.
  ///
  /// In fr, this message translates to:
  /// **'📷 Photo'**
  String get messagePhoto;

  /// No description provided for @messageVideo.
  ///
  /// In fr, this message translates to:
  /// **'🎥 Vidéo'**
  String get messageVideo;

  /// No description provided for @messagePieceJointe.
  ///
  /// In fr, this message translates to:
  /// **'📎 Pièce jointe'**
  String get messagePieceJointe;

  /// No description provided for @messageIndice.
  ///
  /// In fr, this message translates to:
  /// **'Écris un message…'**
  String get messageIndice;

  /// No description provided for @messageEnvoyer.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get messageEnvoyer;

  /// No description provided for @messageJoindre.
  ///
  /// In fr, this message translates to:
  /// **'Joindre une photo ou une vidéo'**
  String get messageJoindre;

  /// No description provided for @messagePiecesMax.
  ///
  /// In fr, this message translates to:
  /// **'{max} fichiers au plus par message.'**
  String messagePiecesMax(int max);

  /// No description provided for @messageFichiers.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 fichier} other{{count} fichiers}}'**
  String messageFichiers(int count);

  /// No description provided for @messageEnvoi.
  ///
  /// In fr, this message translates to:
  /// **'Envoi…'**
  String get messageEnvoi;

  /// No description provided for @messageEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé'**
  String get messageEnvoye;

  /// No description provided for @messageLu.
  ///
  /// In fr, this message translates to:
  /// **'Lu'**
  String get messageLu;

  /// No description provided for @messageEnvoiInterdit.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'écrire dans cette conversation.'**
  String get messageEnvoiInterdit;

  /// No description provided for @discussionDebut.
  ///
  /// In fr, this message translates to:
  /// **'Début de la conversation'**
  String get discussionDebut;

  /// No description provided for @discussionFermee.
  ///
  /// In fr, this message translates to:
  /// **'Cette conversation est fermée.'**
  String get discussionFermee;

  /// No description provided for @plusDOptions.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'options'**
  String get plusDOptions;

  /// No description provided for @discussionEcrit.
  ///
  /// In fr, this message translates to:
  /// **'en train d\'écrire…'**
  String get discussionEcrit;

  /// No description provided for @signaler.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get signaler;

  /// No description provided for @signalerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Signaler ce contenu'**
  String get signalerTitre;

  /// No description provided for @signalementDescriptionObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Explique ce qui ne va pas (obligatoire)'**
  String get signalementDescriptionObligatoire;

  /// No description provided for @signalementDescriptionFacultative.
  ///
  /// In fr, this message translates to:
  /// **'Précisions (facultatif)'**
  String get signalementDescriptionFacultative;

  /// No description provided for @signalementEnvoyer.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le signalement'**
  String get signalementEnvoyer;

  /// No description provided for @signalementAnonyme.
  ///
  /// In fr, this message translates to:
  /// **'La personne signalée ne saura pas que c\'est toi.'**
  String get signalementAnonyme;

  /// No description provided for @signalementEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Merci. Notre équipe va examiner ce contenu.'**
  String get signalementEnvoye;

  /// No description provided for @signalementDejaFait.
  ///
  /// In fr, this message translates to:
  /// **'Tu as déjà signalé ce contenu : il est en cours d\'examen.'**
  String get signalementDejaFait;

  /// No description provided for @signalementPropreContenu.
  ///
  /// In fr, this message translates to:
  /// **'Tu ne peux pas signaler ton propre contenu.'**
  String get signalementPropreContenu;

  /// No description provided for @signalementsTitre.
  ///
  /// In fr, this message translates to:
  /// **'Mes signalements'**
  String get signalementsTitre;

  /// No description provided for @signalementsVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun signalement'**
  String get signalementsVide;

  /// No description provided for @signalementOuvert.
  ///
  /// In fr, this message translates to:
  /// **'Reçu'**
  String get signalementOuvert;

  /// No description provided for @signalementEnCours.
  ///
  /// In fr, this message translates to:
  /// **'En examen'**
  String get signalementEnCours;

  /// No description provided for @signalementTraite.
  ///
  /// In fr, this message translates to:
  /// **'Traité'**
  String get signalementTraite;

  /// No description provided for @signalementRejete.
  ///
  /// In fr, this message translates to:
  /// **'Sans suite'**
  String get signalementRejete;

  /// No description provided for @ciblePublication.
  ///
  /// In fr, this message translates to:
  /// **'Publication'**
  String get ciblePublication;

  /// No description provided for @cibleCommentaire.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire'**
  String get cibleCommentaire;

  /// No description provided for @cibleProduit.
  ///
  /// In fr, this message translates to:
  /// **'Produit'**
  String get cibleProduit;

  /// No description provided for @cibleBoutique.
  ///
  /// In fr, this message translates to:
  /// **'Boutique'**
  String get cibleBoutique;

  /// No description provided for @cibleMessage.
  ///
  /// In fr, this message translates to:
  /// **'Message'**
  String get cibleMessage;

  /// No description provided for @bloquer.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer'**
  String get bloquer;

  /// No description provided for @debloquer.
  ///
  /// In fr, this message translates to:
  /// **'Débloquer'**
  String get debloquer;

  /// No description provided for @bloquerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer {nom} ?'**
  String bloquerTitre(String nom);

  /// No description provided for @bloquerTexte.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pourrez plus vous écrire, et cette personne ne pourra plus commenter tes publications ni te suivre. Tu pourras la débloquer depuis ton profil.'**
  String get bloquerTexte;

  /// No description provided for @bloqueConfirme.
  ///
  /// In fr, this message translates to:
  /// **'{nom} est bloqué.'**
  String bloqueConfirme(String nom);

  /// No description provided for @bloquesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs bloqués'**
  String get bloquesTitre;

  /// No description provided for @bloquesVide.
  ///
  /// In fr, this message translates to:
  /// **'Personne n\'est bloqué'**
  String get bloquesVide;

  /// No description provided for @bloquesVideTexte.
  ///
  /// In fr, this message translates to:
  /// **'Tu peux bloquer quelqu\'un depuis une conversation ou une page boutique.'**
  String get bloquesVideTexte;

  /// No description provided for @bloqueLe.
  ///
  /// In fr, this message translates to:
  /// **'Bloqué le {date}'**
  String bloqueLe(String date);

  /// No description provided for @notificationsTitre.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitre;

  /// No description provided for @notificationsNonLues.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 notification non lue} other{{count} notifications non lues}}'**
  String notificationsNonLues(int count);

  /// No description provided for @notificationsToutLire.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get notificationsToutLire;

  /// No description provided for @notificationsPreferences.
  ///
  /// In fr, this message translates to:
  /// **'Préférences de notification'**
  String get notificationsPreferences;

  /// No description provided for @notificationsVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get notificationsVide;

  /// No description provided for @notificationNonLue.
  ///
  /// In fr, this message translates to:
  /// **'Non lue'**
  String get notificationNonLue;

  /// No description provided for @preferenceMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get preferenceMessages;

  /// No description provided for @preferenceSocial.
  ///
  /// In fr, this message translates to:
  /// **'J\'aime, commentaires, abonnés'**
  String get preferenceSocial;

  /// No description provided for @preferencePromotions.
  ///
  /// In fr, this message translates to:
  /// **'Promotions'**
  String get preferencePromotions;

  /// No description provided for @preferencesExplication.
  ///
  /// In fr, this message translates to:
  /// **'Choisis les notifications envoyées sur ton téléphone. Elles restent toutes visibles dans l\'application. Les commandes, paiements et alertes de sécurité sont toujours envoyés.'**
  String get preferencesExplication;

  /// No description provided for @favorisTitre.
  ///
  /// In fr, this message translates to:
  /// **'Mes favoris'**
  String get favorisTitre;

  /// No description provided for @favorisProduitsVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit en favori'**
  String get favorisProduitsVide;

  /// No description provided for @favorisPublicationsVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune publication enregistrée'**
  String get favorisPublicationsVide;

  /// No description provided for @favoriPlusEnVente.
  ///
  /// In fr, this message translates to:
  /// **'plus en vente'**
  String get favoriPlusEnVente;

  /// No description provided for @profilPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo de profil'**
  String get profilPhoto;

  /// No description provided for @profilChangerPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Changer la photo'**
  String get profilChangerPhoto;

  /// No description provided for @profilRetirerPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo'**
  String get profilRetirerPhoto;

  /// No description provided for @profilModifier.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get profilModifier;

  /// No description provided for @profilSansPseudo.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de pseudo'**
  String get profilSansPseudo;

  /// No description provided for @profilEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email'**
  String get profilEmail;

  /// No description provided for @profilEmailAbsent.
  ///
  /// In fr, this message translates to:
  /// **'Aucune adresse email'**
  String get profilEmailAbsent;

  /// No description provided for @profilEmailAConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'{email} · à confirmer'**
  String profilEmailAConfirmer(String email);

  /// No description provided for @profilSectionAchats.
  ///
  /// In fr, this message translates to:
  /// **'ACHATS'**
  String get profilSectionAchats;

  /// No description provided for @profilSectionSocial.
  ///
  /// In fr, this message translates to:
  /// **'SUIVIS ET FAVORIS'**
  String get profilSectionSocial;

  /// No description provided for @profilSectionCompte.
  ///
  /// In fr, this message translates to:
  /// **'COMPTE'**
  String get profilSectionCompte;

  /// No description provided for @profilSectionVendeur.
  ///
  /// In fr, this message translates to:
  /// **'VENDRE SUR DROPP'**
  String get profilSectionVendeur;

  /// No description provided for @profilEspaceVendeur.
  ///
  /// In fr, this message translates to:
  /// **'Espace vendeur'**
  String get profilEspaceVendeur;

  /// No description provided for @profilDevenirVendeur.
  ///
  /// In fr, this message translates to:
  /// **'Devenir vendeur'**
  String get profilDevenirVendeur;

  /// No description provided for @deconnexion.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get deconnexion;

  /// No description provided for @deconnexionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter de cet appareil ?'**
  String get deconnexionTitre;

  /// No description provided for @champPseudo.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo (@)'**
  String get champPseudo;

  /// No description provided for @pseudoDisponible.
  ///
  /// In fr, this message translates to:
  /// **'Ce pseudo est disponible.'**
  String get pseudoDisponible;

  /// No description provided for @pseudoPris.
  ///
  /// In fr, this message translates to:
  /// **'Ce pseudo est déjà pris.'**
  String get pseudoPris;

  /// No description provided for @pseudoReserve.
  ///
  /// In fr, this message translates to:
  /// **'Ce pseudo est réservé. Choisis-en un autre.'**
  String get pseudoReserve;

  /// No description provided for @pseudoFormat.
  ///
  /// In fr, this message translates to:
  /// **'3 à 30 caractères : lettres minuscules, chiffres, « _ » ou « . ».'**
  String get pseudoFormat;

  /// No description provided for @securiteTitre.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité'**
  String get securiteTitre;

  /// No description provided for @securiteIdentifiants.
  ///
  /// In fr, this message translates to:
  /// **'IDENTIFIANTS'**
  String get securiteIdentifiants;

  /// No description provided for @securiteAppareils.
  ///
  /// In fr, this message translates to:
  /// **'APPAREILS CONNECTÉS'**
  String get securiteAppareils;

  /// No description provided for @securiteCompte.
  ///
  /// In fr, this message translates to:
  /// **'COMPTE'**
  String get securiteCompte;

  /// No description provided for @motDePasseChanger.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get motDePasseChanger;

  /// No description provided for @motDePasseChangerTexte.
  ///
  /// In fr, this message translates to:
  /// **'Tes autres appareils seront déconnectés.'**
  String get motDePasseChangerTexte;

  /// No description provided for @champMotDePasseActuel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe actuel'**
  String get champMotDePasseActuel;

  /// No description provided for @motDePasseChange.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe changé.'**
  String get motDePasseChange;

  /// No description provided for @erreurMotDePasseActuel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe actuel incorrect.'**
  String get erreurMotDePasseActuel;

  /// No description provided for @erreurMotDePasseRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Ce mot de passe n\'est pas accepté : il doit être différent de l\'actuel et plus solide.'**
  String get erreurMotDePasseRefuse;

  /// No description provided for @telephoneChanger.
  ///
  /// In fr, this message translates to:
  /// **'Changer de numéro'**
  String get telephoneChanger;

  /// No description provided for @telephoneChangerTexte.
  ///
  /// In fr, this message translates to:
  /// **'Un code sera envoyé par SMS au nouveau numéro.'**
  String get telephoneChangerTexte;

  /// No description provided for @telephoneDejaUtilise.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro est déjà utilisé par un autre compte.'**
  String get telephoneDejaUtilise;

  /// No description provided for @telephoneChange.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone changé.'**
  String get telephoneChange;

  /// No description provided for @appareilInconnu.
  ///
  /// In fr, this message translates to:
  /// **'Appareil'**
  String get appareilInconnu;

  /// No description provided for @appareilActuel.
  ///
  /// In fr, this message translates to:
  /// **'Cet appareil'**
  String get appareilActuel;

  /// No description provided for @appareilDerniereUtilisation.
  ///
  /// In fr, this message translates to:
  /// **'Dernière activité : {quand}'**
  String appareilDerniereUtilisation(String quand);

  /// No description provided for @deconnecterPartout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnecter tous les appareils'**
  String get deconnecterPartout;

  /// No description provided for @deconnecterPartoutTitre.
  ///
  /// In fr, this message translates to:
  /// **'Déconnecter tous les appareils ?'**
  String get deconnecterPartoutTitre;

  /// No description provided for @deconnecterPartoutTexte.
  ///
  /// In fr, this message translates to:
  /// **'Y compris celui-ci : il faudra te reconnecter partout.'**
  String get deconnecterPartoutTexte;

  /// No description provided for @compteSupprimer.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get compteSupprimer;

  /// No description provided for @compteSupprimerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ton compte ?'**
  String get compteSupprimerTitre;

  /// No description provided for @compteSupprimerTexte.
  ///
  /// In fr, this message translates to:
  /// **'Ton profil, tes favoris, tes messages et ta boutique éventuelle seront supprimés. C\'est définitif. Saisis ton mot de passe pour confirmer.'**
  String get compteSupprimerTexte;

  /// No description provided for @compteSupprimerConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement'**
  String get compteSupprimerConfirmer;

  /// No description provided for @compteSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Ton compte a été supprimé.'**
  String get compteSupprime;

  /// No description provided for @compteCommandesEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Des commandes sont encore en cours : attends leur livraison ou annule-les avant de supprimer ton compte.'**
  String get compteCommandesEnCours;

  /// No description provided for @bienvenue1Titre.
  ///
  /// In fr, this message translates to:
  /// **'Suis les boutiques que tu aimes'**
  String get bienvenue1Titre;

  /// No description provided for @bienvenue1Texte.
  ///
  /// In fr, this message translates to:
  /// **'Découvre leurs nouveautés en vidéo, discute avec le vendeur et achète en Mobile Money.'**
  String get bienvenue1Texte;

  /// No description provided for @bienvenue2Titre.
  ///
  /// In fr, this message translates to:
  /// **'Discute avec le vendeur'**
  String get bienvenue2Titre;

  /// No description provided for @bienvenue2Texte.
  ///
  /// In fr, this message translates to:
  /// **'Pose tes questions, demande une taille ou une couleur avant de commander, directement dans l\'app.'**
  String get bienvenue2Texte;

  /// No description provided for @bienvenue3Titre.
  ///
  /// In fr, this message translates to:
  /// **'Paie en Mobile Money, en confiance'**
  String get bienvenue3Titre;

  /// No description provided for @bienvenue3Texte.
  ///
  /// In fr, this message translates to:
  /// **'MTN MoMo ou Orange Money. Ton argent est bloqué jusqu\'à la réception du colis.'**
  String get bienvenue3Texte;

  /// No description provided for @bienvenuePage.
  ///
  /// In fr, this message translates to:
  /// **'Page {numero} sur {total}'**
  String bienvenuePage(int numero, int total);

  /// No description provided for @vendeurTitre.
  ///
  /// In fr, this message translates to:
  /// **'Devenir vendeur'**
  String get vendeurTitre;

  /// No description provided for @vendeurIntro.
  ///
  /// In fr, this message translates to:
  /// **'Vends tes produits aux clients de DROPP. Nous vérifions ton identité pour protéger les acheteurs.'**
  String get vendeurIntro;

  /// No description provided for @vendeurPrerequisTitre.
  ///
  /// In fr, this message translates to:
  /// **'Ce qu\'il te faut'**
  String get vendeurPrerequisTitre;

  /// No description provided for @vendeurPrerequisTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Un téléphone vérifié'**
  String get vendeurPrerequisTelephone;

  /// No description provided for @vendeurPrerequisCni.
  ///
  /// In fr, this message translates to:
  /// **'Ta carte nationale d\'identité (CNI)'**
  String get vendeurPrerequisCni;

  /// No description provided for @vendeurPrerequisSelfie.
  ///
  /// In fr, this message translates to:
  /// **'Un selfie de vérification'**
  String get vendeurPrerequisSelfie;

  /// No description provided for @vendeurDelai.
  ///
  /// In fr, this message translates to:
  /// **'Validation par l\'équipe DROPP : prévois 24 à 48 h.'**
  String get vendeurDelai;

  /// No description provided for @vendeurCommencer.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get vendeurCommencer;

  /// No description provided for @vendeurSuite.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine étape : l\'envoi de tes documents.'**
  String get vendeurSuite;

  /// No description provided for @vendeurSuspendu.
  ///
  /// In fr, this message translates to:
  /// **'Ton compte vendeur est suspendu. Contacte le support DROPP.'**
  String get vendeurSuspendu;

  /// No description provided for @kycIntro.
  ///
  /// In fr, this message translates to:
  /// **'Envoie ta carte d\'identité (recto et verso) et un selfie. Ces documents ne servent qu\'à vérifier ton identité.'**
  String get kycIntro;

  /// No description provided for @kycTitreDocuments.
  ///
  /// In fr, this message translates to:
  /// **'Tes documents'**
  String get kycTitreDocuments;

  /// No description provided for @kycCniRecto.
  ///
  /// In fr, this message translates to:
  /// **'Carte d\'identité · recto'**
  String get kycCniRecto;

  /// No description provided for @kycCniVerso.
  ///
  /// In fr, this message translates to:
  /// **'Carte d\'identité · verso'**
  String get kycCniVerso;

  /// No description provided for @kycSelfie.
  ///
  /// In fr, this message translates to:
  /// **'Selfie de vérification'**
  String get kycSelfie;

  /// No description provided for @kycAideCni.
  ///
  /// In fr, this message translates to:
  /// **'Pose ta carte à plat, bien éclairée, sans reflet. Les quatre coins doivent être visibles.'**
  String get kycAideCni;

  /// No description provided for @kycAideSelfie.
  ///
  /// In fr, this message translates to:
  /// **'Ton visage de face, bien éclairé, sans lunettes ni casquette.'**
  String get kycAideSelfie;

  /// No description provided for @kycPrendrePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre la photo'**
  String get kycPrendrePhoto;

  /// No description provided for @kycReprendrePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get kycReprendrePhoto;

  /// No description provided for @kycGalerie.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get kycGalerie;

  /// No description provided for @kycEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé'**
  String get kycEnvoye;

  /// No description provided for @kycRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Refusé, à refaire'**
  String get kycRefuse;

  /// No description provided for @kycEnvoiEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Envoi en cours…'**
  String get kycEnvoiEnCours;

  /// No description provided for @kycPhotoTropLourde.
  ///
  /// In fr, this message translates to:
  /// **'Photo trop lourde (10 Mo maximum). Reprends-la.'**
  String get kycPhotoTropLourde;

  /// No description provided for @kycCameraIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir l\'appareil photo. Vérifie les autorisations de l\'app.'**
  String get kycCameraIndisponible;

  /// No description provided for @kycFormatNonSupporte.
  ///
  /// In fr, this message translates to:
  /// **'Format non accepté. Utilise une photo JPEG, PNG ou WebP.'**
  String get kycFormatNonSupporte;

  /// No description provided for @kycDossierRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Ton dossier a été refusé : {motif}'**
  String kycDossierRefuse(String motif);

  /// No description provided for @kycDossierRefuseSansMotif.
  ///
  /// In fr, this message translates to:
  /// **'Ton dossier a été refusé. Reprends tes documents.'**
  String get kycDossierRefuseSansMotif;

  /// No description provided for @kycEnVerificationTitre.
  ///
  /// In fr, this message translates to:
  /// **'Vérification en cours'**
  String get kycEnVerificationTitre;

  /// No description provided for @kycEnVerificationTexte.
  ///
  /// In fr, this message translates to:
  /// **'Nous vérifions ton identité pour protéger les acheteurs. Prévois 24 à 48 h.'**
  String get kycEnVerificationTexte;

  /// No description provided for @kycEtapeTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone vérifié'**
  String get kycEtapeTelephone;

  /// No description provided for @kycEtapeCni.
  ///
  /// In fr, this message translates to:
  /// **'Pièce d\'identité (CNI) envoyée'**
  String get kycEtapeCni;

  /// No description provided for @kycEtapeSelfie.
  ///
  /// In fr, this message translates to:
  /// **'Selfie de vérification'**
  String get kycEtapeSelfie;

  /// No description provided for @kycEtapeValidation.
  ///
  /// In fr, this message translates to:
  /// **'Validation par l\'équipe DROPP'**
  String get kycEtapeValidation;

  /// No description provided for @kycActualiser.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get kycActualiser;

  /// No description provided for @kycRetourProfil.
  ///
  /// In fr, this message translates to:
  /// **'Retour au profil'**
  String get kycRetourProfil;

  /// No description provided for @etapeSur.
  ///
  /// In fr, this message translates to:
  /// **'Étape {etape} sur {total}'**
  String etapeSur(int etape, int total);

  /// No description provided for @kycCniTitre.
  ///
  /// In fr, this message translates to:
  /// **'Ta carte d\'identité'**
  String get kycCniTitre;

  /// No description provided for @kycCniExplication.
  ///
  /// In fr, this message translates to:
  /// **'Importe le recto, puis le verso. Vérifie que la photo est bien nette avant de continuer.'**
  String get kycCniExplication;

  /// No description provided for @kycApercuRecto.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu du recto de la carte d\'identité'**
  String get kycApercuRecto;

  /// No description provided for @kycApercuVerso.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu du verso de la carte d\'identité'**
  String get kycApercuVerso;

  /// No description provided for @kycApercuAbsent.
  ///
  /// In fr, this message translates to:
  /// **'Document envoyé. L\'aperçu n\'est pas disponible sur cet appareil.'**
  String get kycApercuAbsent;

  /// No description provided for @kycStatutAImporter.
  ///
  /// In fr, this message translates to:
  /// **'À importer'**
  String get kycStatutAImporter;

  /// No description provided for @kycStatutAVerifier.
  ///
  /// In fr, this message translates to:
  /// **'À vérifier'**
  String get kycStatutAVerifier;

  /// No description provided for @kycUtiliserPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser cette photo'**
  String get kycUtiliserPhoto;

  /// No description provided for @kycRemplacerPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer'**
  String get kycRemplacerPhoto;

  /// No description provided for @kycVersoApresRecto.
  ///
  /// In fr, this message translates to:
  /// **'Importe d\'abord le recto.'**
  String get kycVersoApresRecto;

  /// No description provided for @kycContinuer.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get kycContinuer;

  /// No description provided for @kycRetour.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get kycRetour;

  /// No description provided for @kycAgrandir.
  ///
  /// In fr, this message translates to:
  /// **'Toucher pour agrandir'**
  String get kycAgrandir;

  /// No description provided for @kycFermer.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get kycFermer;

  /// No description provided for @kycCommencer.
  ///
  /// In fr, this message translates to:
  /// **'Commencer la vérification'**
  String get kycCommencer;

  /// No description provided for @kycReprendre.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre ma vérification'**
  String get kycReprendre;

  /// No description provided for @kycTonParcours.
  ///
  /// In fr, this message translates to:
  /// **'Ton parcours'**
  String get kycTonParcours;

  /// No description provided for @kycEtapeCniTitre.
  ///
  /// In fr, this message translates to:
  /// **'Carte d\'identité'**
  String get kycEtapeCniTitre;

  /// No description provided for @kycEtapeInfosTitre.
  ///
  /// In fr, this message translates to:
  /// **'Informations de la carte'**
  String get kycEtapeInfosTitre;

  /// No description provided for @kycEtapeSelfieTitre.
  ///
  /// In fr, this message translates to:
  /// **'Selfie de vérification'**
  String get kycEtapeSelfieTitre;

  /// No description provided for @kycEtapeRecapTitre.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif et envoi'**
  String get kycEtapeRecapTitre;

  /// No description provided for @kycEtapeTerminee.
  ///
  /// In fr, this message translates to:
  /// **'Terminé · toucher pour modifier'**
  String get kycEtapeTerminee;

  /// No description provided for @kycEtapeAFaire.
  ///
  /// In fr, this message translates to:
  /// **'À faire'**
  String get kycEtapeAFaire;

  /// No description provided for @kycEtapeVerrouillee.
  ///
  /// In fr, this message translates to:
  /// **'Disponible après l\'étape précédente'**
  String get kycEtapeVerrouillee;

  /// No description provided for @kycInfosTitre.
  ///
  /// In fr, this message translates to:
  /// **'Informations de ta carte'**
  String get kycInfosTitre;

  /// No description provided for @kycInfosExplication.
  ///
  /// In fr, this message translates to:
  /// **'Vérifie que ces informations correspondent exactement à ta carte d\'identité.'**
  String get kycInfosExplication;

  /// No description provided for @kycAutoTitre.
  ///
  /// In fr, this message translates to:
  /// **'Remplir automatiquement'**
  String get kycAutoTitre;

  /// No description provided for @kycAutoExplication.
  ///
  /// In fr, this message translates to:
  /// **'Nous pouvons lire les informations visibles sur ta carte d\'identité pour préremplir ce formulaire. Vérifie chaque information et corrige les erreurs avant de continuer.'**
  String get kycAutoExplication;

  /// No description provided for @kycLectureEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Lecture de ta carte en cours…'**
  String get kycLectureEnCours;

  /// No description provided for @kycLectureEchec.
  ///
  /// In fr, this message translates to:
  /// **'Nous n\'avons pas réussi à lire ta carte. Remplis les informations à la main.'**
  String get kycLectureEchec;

  /// No description provided for @kycLectureIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Nous ne trouvons pas ta carte. Reviens à l\'étape précédente et importe-la de nouveau.'**
  String get kycLectureIntrouvable;

  /// No description provided for @kycLectureLente.
  ///
  /// In fr, this message translates to:
  /// **'La lecture prend trop de temps. Réessaie ou remplis les informations à la main.'**
  String get kycLectureLente;

  /// No description provided for @kycLectureIncertaine.
  ///
  /// In fr, this message translates to:
  /// **'Certaines informations sont difficiles à lire. Vérifie-les avec attention.'**
  String get kycLectureIncertaine;

  /// No description provided for @kycOuMain.
  ///
  /// In fr, this message translates to:
  /// **'ou remplis à la main'**
  String get kycOuMain;

  /// No description provided for @kycChampNom.
  ///
  /// In fr, this message translates to:
  /// **'Nom (sur la carte)'**
  String get kycChampNom;

  /// No description provided for @kycChampPrenom.
  ///
  /// In fr, this message translates to:
  /// **'Prénom(s) (sur la carte)'**
  String get kycChampPrenom;

  /// No description provided for @kycChampNumero.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de la carte'**
  String get kycChampNumero;

  /// No description provided for @kycChampNaissance.
  ///
  /// In fr, this message translates to:
  /// **'Date de naissance'**
  String get kycChampNaissance;

  /// No description provided for @kycChampLieu.
  ///
  /// In fr, this message translates to:
  /// **'Lieu de naissance'**
  String get kycChampLieu;

  /// No description provided for @kycChampDelivrance.
  ///
  /// In fr, this message translates to:
  /// **'Date de délivrance'**
  String get kycChampDelivrance;

  /// No description provided for @kycChampExpiration.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'expiration'**
  String get kycChampExpiration;

  /// No description provided for @kycFormatDate.
  ///
  /// In fr, this message translates to:
  /// **'JJ/MM/AAAA'**
  String get kycFormatDate;

  /// No description provided for @kycChoisirDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une date'**
  String get kycChoisirDate;

  /// No description provided for @kycLuSurCarte.
  ///
  /// In fr, this message translates to:
  /// **'Lu sur ta carte : vérifie'**
  String get kycLuSurCarte;

  /// No description provided for @kycChampAComplete.
  ///
  /// In fr, this message translates to:
  /// **'Non lu : à compléter'**
  String get kycChampAComplete;

  /// No description provided for @kycCarteExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Cette carte semble expirée. Elle risque d\'être refusée.'**
  String get kycCarteExpiree;

  /// No description provided for @kycInfosConformes.
  ///
  /// In fr, this message translates to:
  /// **'Ces informations correspondent à ma carte d\'identité.'**
  String get kycInfosConformes;

  /// No description provided for @kycInfosConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer et continuer'**
  String get kycInfosConfirmer;

  /// No description provided for @kycInfosRefusees.
  ///
  /// In fr, this message translates to:
  /// **'Certaines informations n\'ont pas été acceptées. Vérifie-les.'**
  String get kycInfosRefusees;

  /// No description provided for @kycRemplacerSaisieTitre.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer ta saisie ?'**
  String get kycRemplacerSaisieTitre;

  /// No description provided for @kycRemplacerSaisieTexte.
  ///
  /// In fr, this message translates to:
  /// **'Les informations déjà saisies seront remplacées par celles lues sur ta carte.'**
  String get kycRemplacerSaisieTexte;

  /// No description provided for @kycRemplacer.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer'**
  String get kycRemplacer;

  /// No description provided for @erreurNumeroCni.
  ///
  /// In fr, this message translates to:
  /// **'6 à 20 lettres ou chiffres'**
  String get erreurNumeroCni;

  /// No description provided for @erreurDateInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Date invalide (JJ/MM/AAAA)'**
  String get erreurDateInvalide;

  /// No description provided for @erreurDateNaissance.
  ///
  /// In fr, this message translates to:
  /// **'Date de naissance impossible'**
  String get erreurDateNaissance;

  /// No description provided for @erreurDateFuture.
  ///
  /// In fr, this message translates to:
  /// **'La date ne peut pas être dans le futur'**
  String get erreurDateFuture;

  /// No description provided for @erreurExpirationAvantDelivrance.
  ///
  /// In fr, this message translates to:
  /// **'L\'expiration doit venir après la délivrance'**
  String get erreurExpirationAvantDelivrance;

  /// No description provided for @erreurCarteExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Cette carte est expirée'**
  String get erreurCarteExpiree;

  /// No description provided for @erreurNaissanceIncoherente.
  ///
  /// In fr, this message translates to:
  /// **'La naissance doit précéder la délivrance'**
  String get erreurNaissanceIncoherente;

  /// No description provided for @kycServeurCarteExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Ta carte d\'identité est expirée. Utilise une carte en cours de validité.'**
  String get kycServeurCarteExpiree;

  /// No description provided for @kycServeurDatesIncoherentes.
  ///
  /// In fr, this message translates to:
  /// **'Les dates de ta carte sont incohérentes. Vérifie la délivrance et l\'expiration.'**
  String get kycServeurDatesIncoherentes;

  /// No description provided for @kycServeurNaissanceIncoherente.
  ///
  /// In fr, this message translates to:
  /// **'Ta date de naissance semble incohérente. Vérifie-la.'**
  String get kycServeurNaissanceIncoherente;

  /// No description provided for @kycServeurAgeMinimum.
  ///
  /// In fr, this message translates to:
  /// **'Tu dois avoir au moins {age} ans pour vendre sur DROPP.'**
  String kycServeurAgeMinimum(int age);

  /// No description provided for @kycSelfieTitre.
  ///
  /// In fr, this message translates to:
  /// **'Ton selfie'**
  String get kycSelfieTitre;

  /// No description provided for @kycSelfieExplication.
  ///
  /// In fr, this message translates to:
  /// **'Cette photo sert à vérifier que tu es bien le titulaire de la carte d\'identité.'**
  String get kycSelfieExplication;

  /// No description provided for @kycConsignesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Avant de commencer'**
  String get kycConsignesTitre;

  /// No description provided for @kycConsigne1.
  ///
  /// In fr, this message translates to:
  /// **'Place-toi dans un endroit bien éclairé, la lumière devant toi.'**
  String get kycConsigne1;

  /// No description provided for @kycConsigne2.
  ///
  /// In fr, this message translates to:
  /// **'Regarde l\'objectif.'**
  String get kycConsigne2;

  /// No description provided for @kycConsigne3.
  ///
  /// In fr, this message translates to:
  /// **'Garde ton visage entièrement visible et bien centré.'**
  String get kycConsigne3;

  /// No description provided for @kycConsigne4.
  ///
  /// In fr, this message translates to:
  /// **'Retire tes lunettes, ta casquette ou ton masque.'**
  String get kycConsigne4;

  /// No description provided for @kycConsigne5.
  ///
  /// In fr, this message translates to:
  /// **'Évite les photos floues et le contre-jour.'**
  String get kycConsigne5;

  /// No description provided for @kycPrendreSelfie.
  ///
  /// In fr, this message translates to:
  /// **'Prendre mon selfie'**
  String get kycPrendreSelfie;

  /// No description provided for @kycApercuSelfie.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu de ton selfie'**
  String get kycApercuSelfie;

  /// No description provided for @kycCameraGuide.
  ///
  /// In fr, this message translates to:
  /// **'Place ton visage dans l\'ovale'**
  String get kycCameraGuide;

  /// No description provided for @kycCameraRefusee.
  ///
  /// In fr, this message translates to:
  /// **'L\'accès à la caméra est refusé. Autorise-le dans les réglages de ton téléphone (Applications, DROPP, Autorisations), puis reviens ici.'**
  String get kycCameraRefusee;

  /// No description provided for @kycCameraAvantIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'Nous ne trouvons pas de caméra avant sur ce téléphone. Le selfie est nécessaire pour vérifier ton identité.'**
  String get kycCameraAvantIndisponible;

  /// No description provided for @kycCameraErreur.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir la caméra. Réessaie.'**
  String get kycCameraErreur;

  /// No description provided for @kycRecapTitre.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif'**
  String get kycRecapTitre;

  /// No description provided for @kycRecapExplication.
  ///
  /// In fr, this message translates to:
  /// **'Vérifie ton dossier. Tu peux modifier chaque élément avant de l\'envoyer.'**
  String get kycRecapExplication;

  /// No description provided for @kycRecapInfosTitre.
  ///
  /// In fr, this message translates to:
  /// **'Informations de la carte'**
  String get kycRecapInfosTitre;

  /// No description provided for @kycRecapDocumentsTitre.
  ///
  /// In fr, this message translates to:
  /// **'Documents'**
  String get kycRecapDocumentsTitre;

  /// No description provided for @kycModifier.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get kycModifier;

  /// No description provided for @kycAfficher.
  ///
  /// In fr, this message translates to:
  /// **'Afficher'**
  String get kycAfficher;

  /// No description provided for @kycMasquer.
  ///
  /// In fr, this message translates to:
  /// **'Masquer'**
  String get kycMasquer;

  /// No description provided for @kycDonneeNonRenseignee.
  ///
  /// In fr, this message translates to:
  /// **'Non renseigné'**
  String get kycDonneeNonRenseignee;

  /// No description provided for @kycConsentement.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte que ma pièce d\'identité et mon selfie soient traités pour vérifier mon identité, y compris par une comparaison faciale réalisée par un prestataire externe.'**
  String get kycConsentement;

  /// No description provided for @kycSoumettreExplication.
  ///
  /// In fr, this message translates to:
  /// **'En soumettant ton dossier, tu le transmets à l\'équipe DROPP pour vérification. Tant qu\'il est en cours d\'examen, tu ne peux plus le modifier.'**
  String get kycSoumettreExplication;

  /// No description provided for @kycSoumettre.
  ///
  /// In fr, this message translates to:
  /// **'Soumettre mon dossier'**
  String get kycSoumettre;

  /// No description provided for @kycSoumisSucces.
  ///
  /// In fr, this message translates to:
  /// **'Ton dossier a bien été transmis. Nous t\'informerons dès que sa vérification sera terminée.'**
  String get kycSoumisSucces;

  /// No description provided for @kycSoumettreIncomplet.
  ///
  /// In fr, this message translates to:
  /// **'Complète les étapes suivantes avant d\'envoyer ton dossier.'**
  String get kycSoumettreIncomplet;

  /// No description provided for @kycPhotoEnAttente.
  ///
  /// In fr, this message translates to:
  /// **'Une photo n\'a pas encore été envoyée. Termine l\'étape correspondante.'**
  String get kycPhotoEnAttente;

  /// No description provided for @kycSoumissionRefusee.
  ///
  /// In fr, this message translates to:
  /// **'Ton dossier n\'a pas pu être envoyé. Vérifie chaque étape, puis réessaie.'**
  String get kycSoumissionRefusee;

  /// No description provided for @kycSoumissionEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Une soumission est déjà en cours. Patiente un instant.'**
  String get kycSoumissionEnCours;

  /// No description provided for @kycErrProfilIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Ton profil vendeur est introuvable. Reviens à l\'écran « Devenir vendeur » pour le créer.'**
  String get kycErrProfilIntrouvable;

  /// No description provided for @kycErrOcrIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'La lecture automatique de la carte est indisponible pour le moment. Remplis les informations à la main.'**
  String get kycErrOcrIndisponible;

  /// No description provided for @kycErrDossierIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Aucun dossier de vérification n\'a été trouvé. Commence la vérification pour en créer un.'**
  String get kycErrDossierIntrouvable;

  /// No description provided for @kycErrDossierNonModifiable.
  ///
  /// In fr, this message translates to:
  /// **'Ton dossier ne peut pas être modifié dans son état actuel.'**
  String get kycErrDossierNonModifiable;

  /// No description provided for @kycErrDejaVerifie.
  ///
  /// In fr, this message translates to:
  /// **'Ton identité est déjà vérifiée.'**
  String get kycErrDejaVerifie;

  /// No description provided for @kycErrEnCoursDeRevue.
  ///
  /// In fr, this message translates to:
  /// **'Ton dossier est en cours de vérification. Tu ne peux pas le modifier pour le moment.'**
  String get kycErrEnCoursDeRevue;

  /// No description provided for @kycErrDejaSoumis.
  ///
  /// In fr, this message translates to:
  /// **'Ton dossier a déjà été envoyé.'**
  String get kycErrDejaSoumis;

  /// No description provided for @kycErrCniRectoManquant.
  ///
  /// In fr, this message translates to:
  /// **'Importe d\'abord le recto de ta carte d\'identité.'**
  String get kycErrCniRectoManquant;

  /// No description provided for @kycErrNumeroCniInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro de ta carte n\'est pas valide. Vérifie-le.'**
  String get kycErrNumeroCniInvalide;

  /// No description provided for @kycErrNaissanceInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Ta date de naissance n\'est pas valide. Vérifie-la.'**
  String get kycErrNaissanceInvalide;

  /// No description provided for @kycErrDelivranceInvalide.
  ///
  /// In fr, this message translates to:
  /// **'La date de délivrance n\'est pas valide. Vérifie-la.'**
  String get kycErrDelivranceInvalide;

  /// No description provided for @kycErrExpirationInvalide.
  ///
  /// In fr, this message translates to:
  /// **'La date d\'expiration n\'est pas valide. Vérifie-la.'**
  String get kycErrExpirationInvalide;

  /// No description provided for @kycErrAgeMinimum.
  ///
  /// In fr, this message translates to:
  /// **'Tu n\'as pas l\'âge minimum requis pour vendre sur DROPP.'**
  String get kycErrAgeMinimum;

  /// No description provided for @kycErrDonneesIncompletes.
  ///
  /// In fr, this message translates to:
  /// **'Certaines informations de ta carte sont manquantes. Complète tous les champs.'**
  String get kycErrDonneesIncompletes;

  /// No description provided for @kycErrDocumentsManquants.
  ///
  /// In fr, this message translates to:
  /// **'Il manque des documents. Importe ta carte (recto et verso) et ton selfie.'**
  String get kycErrDocumentsManquants;

  /// No description provided for @kycErrConsentementRequis.
  ///
  /// In fr, this message translates to:
  /// **'Tu dois accepter le traitement de tes documents pour envoyer ton dossier.'**
  String get kycErrConsentementRequis;

  /// No description provided for @erreurNomTropCourt.
  ///
  /// In fr, this message translates to:
  /// **'3 caractères minimum.'**
  String get erreurNomTropCourt;

  /// No description provided for @erreurDescriptionTropCourte.
  ///
  /// In fr, this message translates to:
  /// **'10 caractères minimum : décris ton produit.'**
  String get erreurDescriptionTropCourte;

  /// No description provided for @erreurMontantInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Montant invalide.'**
  String get erreurMontantInvalide;

  /// No description provided for @vendeurEspaceTitre.
  ///
  /// In fr, this message translates to:
  /// **'Espace vendeur'**
  String get vendeurEspaceTitre;

  /// No description provided for @vendeurPublierTitre.
  ///
  /// In fr, this message translates to:
  /// **'Publier sur DROPP'**
  String get vendeurPublierTitre;

  /// No description provided for @vendeurPublierProduit.
  ///
  /// In fr, this message translates to:
  /// **'Un produit'**
  String get vendeurPublierProduit;

  /// No description provided for @vendeurPublierProduitTexte.
  ///
  /// In fr, this message translates to:
  /// **'Photos, prix et stock : il apparaît dans le Marché.'**
  String get vendeurPublierProduitTexte;

  /// No description provided for @vendeurPublierPublication.
  ///
  /// In fr, this message translates to:
  /// **'Une publication'**
  String get vendeurPublierPublication;

  /// No description provided for @vendeurPublierPublicationTexte.
  ///
  /// In fr, this message translates to:
  /// **'Photo, vidéo ou carrousel dans le fil, avec tes produits.'**
  String get vendeurPublierPublicationTexte;

  /// No description provided for @vendeurPublierStory.
  ///
  /// In fr, this message translates to:
  /// **'Une story'**
  String get vendeurPublierStory;

  /// No description provided for @vendeurPublierStoryTexte.
  ///
  /// In fr, this message translates to:
  /// **'Photo ou vidéo de 15 s, visible 24 h.'**
  String get vendeurPublierStoryTexte;

  /// No description provided for @vendeurMesProduits.
  ///
  /// In fr, this message translates to:
  /// **'Mes produits'**
  String get vendeurMesProduits;

  /// No description provided for @vendeurVoirMaBoutique.
  ///
  /// In fr, this message translates to:
  /// **'Voir ma boutique'**
  String get vendeurVoirMaBoutique;

  /// No description provided for @vendeurNombreEnVente.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun produit en vente} =1{1 produit en vente} other{{count} produits en vente}}'**
  String vendeurNombreEnVente(int count);

  /// No description provided for @vendeurNombreRuptures.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 en rupture} other{{count} en rupture}}'**
  String vendeurNombreRuptures(int count);

  /// No description provided for @vendeurAjouterProduit.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un produit'**
  String get vendeurAjouterProduit;

  /// No description provided for @vendeurMedias.
  ///
  /// In fr, this message translates to:
  /// **'Photos et vidéos'**
  String get vendeurMedias;

  /// No description provided for @vendeurMediasAide.
  ///
  /// In fr, this message translates to:
  /// **'10 au plus. La première photo sert de couverture.'**
  String get vendeurMediasAide;

  /// No description provided for @vendeurAjouterMedia.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo ou une vidéo'**
  String get vendeurAjouterMedia;

  /// No description provided for @vendeurRetirerMedia.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get vendeurRetirerMedia;

  /// No description provided for @vendeurCouverture.
  ///
  /// In fr, this message translates to:
  /// **'Couverture'**
  String get vendeurCouverture;

  /// No description provided for @vendeurVideoTropLongue.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo trop longue : {secondes} secondes au plus.'**
  String vendeurVideoTropLongue(int secondes);

  /// No description provided for @vendeurInformations.
  ///
  /// In fr, this message translates to:
  /// **'Informations'**
  String get vendeurInformations;

  /// No description provided for @vendeurNomProduit.
  ///
  /// In fr, this message translates to:
  /// **'Nom du produit'**
  String get vendeurNomProduit;

  /// No description provided for @vendeurDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get vendeurDescription;

  /// No description provided for @vendeurDescriptionAide.
  ///
  /// In fr, this message translates to:
  /// **'Matière, état, dimensions, conseils d\'entretien…'**
  String get vendeurDescriptionAide;

  /// No description provided for @vendeurCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get vendeurCategorie;

  /// No description provided for @vendeurChoisirCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une catégorie'**
  String get vendeurChoisirCategorie;

  /// No description provided for @vendeurCategoriesChargement.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des catégories…'**
  String get vendeurCategoriesChargement;

  /// No description provided for @vendeurPrix.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get vendeurPrix;

  /// No description provided for @vendeurStockEtVariantes.
  ///
  /// In fr, this message translates to:
  /// **'Stock et variantes'**
  String get vendeurStockEtVariantes;

  /// No description provided for @vendeurAvecVariantes.
  ///
  /// In fr, this message translates to:
  /// **'Plusieurs tailles ou couleurs'**
  String get vendeurAvecVariantes;

  /// No description provided for @vendeurAvecVariantesAide.
  ///
  /// In fr, this message translates to:
  /// **'Un stock (et un prix si besoin) par variante.'**
  String get vendeurAvecVariantesAide;

  /// No description provided for @vendeurStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock'**
  String get vendeurStock;

  /// No description provided for @vendeurTaille.
  ///
  /// In fr, this message translates to:
  /// **'Taille'**
  String get vendeurTaille;

  /// No description provided for @vendeurTailleExemple.
  ///
  /// In fr, this message translates to:
  /// **'M, 42…'**
  String get vendeurTailleExemple;

  /// No description provided for @vendeurCouleur.
  ///
  /// In fr, this message translates to:
  /// **'Couleur'**
  String get vendeurCouleur;

  /// No description provided for @vendeurCouleurExemple.
  ///
  /// In fr, this message translates to:
  /// **'Rouge…'**
  String get vendeurCouleurExemple;

  /// No description provided for @vendeurPrixVariante.
  ///
  /// In fr, this message translates to:
  /// **'Prix (FCFA)'**
  String get vendeurPrixVariante;

  /// No description provided for @vendeurPrixDeBase.
  ///
  /// In fr, this message translates to:
  /// **'Prix de base'**
  String get vendeurPrixDeBase;

  /// No description provided for @vendeurAjouterVariante.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une variante'**
  String get vendeurAjouterVariante;

  /// No description provided for @vendeurVarianteStandard.
  ///
  /// In fr, this message translates to:
  /// **'Standard'**
  String get vendeurVarianteStandard;

  /// No description provided for @vendeurVarianteNumero.
  ///
  /// In fr, this message translates to:
  /// **'Variante {numero}'**
  String vendeurVarianteNumero(int numero);

  /// No description provided for @vendeurPublierLeProduit.
  ///
  /// In fr, this message translates to:
  /// **'Publier le produit'**
  String get vendeurPublierLeProduit;

  /// No description provided for @vendeurProduitImageRequise.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute au moins une photo : elle sert de couverture dans le Marché.'**
  String get vendeurProduitImageRequise;

  /// No description provided for @vendeurEtapeProduit.
  ///
  /// In fr, this message translates to:
  /// **'Création du produit…'**
  String get vendeurEtapeProduit;

  /// No description provided for @vendeurEtapeVariantes.
  ///
  /// In fr, this message translates to:
  /// **'Variantes {n}/{total}…'**
  String vendeurEtapeVariantes(int n, int total);

  /// No description provided for @vendeurEtapeMedias.
  ///
  /// In fr, this message translates to:
  /// **'Envoi des médias {n}/{total}…'**
  String vendeurEtapeMedias(int n, int total);

  /// No description provided for @vendeurReprendreEnvoi.
  ///
  /// In fr, this message translates to:
  /// **'Le produit est enregistré : touche « Réessayer » pour terminer l\'envoi.'**
  String get vendeurReprendreEnvoi;

  /// No description provided for @vendeurProduitPublie.
  ///
  /// In fr, this message translates to:
  /// **'Produit enregistré.'**
  String get vendeurProduitPublie;

  /// No description provided for @vendeurAucunProduit.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit ici'**
  String get vendeurAucunProduit;

  /// No description provided for @vendeurAucunProduitTexte.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute ton premier produit pour qu\'il apparaisse dans le Marché.'**
  String get vendeurAucunProduitTexte;

  /// No description provided for @vendeurFiltreEnVente.
  ///
  /// In fr, this message translates to:
  /// **'En vente'**
  String get vendeurFiltreEnVente;

  /// No description provided for @vendeurFiltreBrouillons.
  ///
  /// In fr, this message translates to:
  /// **'Brouillons'**
  String get vendeurFiltreBrouillons;

  /// No description provided for @vendeurFiltreArchives.
  ///
  /// In fr, this message translates to:
  /// **'Archivés'**
  String get vendeurFiltreArchives;

  /// No description provided for @vendeurStatutPublie.
  ///
  /// In fr, this message translates to:
  /// **'En vente'**
  String get vendeurStatutPublie;

  /// No description provided for @vendeurStatutBrouillon.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get vendeurStatutBrouillon;

  /// No description provided for @vendeurStatutEnTraitement.
  ///
  /// In fr, this message translates to:
  /// **'En traitement'**
  String get vendeurStatutEnTraitement;

  /// No description provided for @vendeurStatutRejete.
  ///
  /// In fr, this message translates to:
  /// **'Refusé par la modération'**
  String get vendeurStatutRejete;

  /// No description provided for @vendeurStatutArchive.
  ///
  /// In fr, this message translates to:
  /// **'Archivé'**
  String get vendeurStatutArchive;

  /// No description provided for @vendeurRupture.
  ///
  /// In fr, this message translates to:
  /// **'Rupture de stock'**
  String get vendeurRupture;

  /// No description provided for @vendeurEnStock.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 en stock} other{{count} en stock}}'**
  String vendeurEnStock(int count);

  /// No description provided for @vendeurMonProduit.
  ///
  /// In fr, this message translates to:
  /// **'Mon produit'**
  String get vendeurMonProduit;

  /// No description provided for @vendeurVoirCommeClient.
  ///
  /// In fr, this message translates to:
  /// **'Voir comme un client'**
  String get vendeurVoirCommeClient;

  /// No description provided for @vendeurBrouillonAide.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit n\'est pas encore en vente : il lui faut une description, un prix et au moins une photo.'**
  String get vendeurBrouillonAide;

  /// No description provided for @vendeurModifierStock.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le stock'**
  String get vendeurModifierStock;

  /// No description provided for @vendeurAjouterUn.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter 1'**
  String get vendeurAjouterUn;

  /// No description provided for @vendeurRetirerUn.
  ///
  /// In fr, this message translates to:
  /// **'Retirer 1'**
  String get vendeurRetirerUn;

  /// No description provided for @vendeurRaisonAjustement.
  ///
  /// In fr, this message translates to:
  /// **'Ajustement manuel depuis l\'app'**
  String get vendeurRaisonAjustement;

  /// No description provided for @vendeurStockMisAJour.
  ///
  /// In fr, this message translates to:
  /// **'Stock mis à jour.'**
  String get vendeurStockMisAJour;

  /// No description provided for @vendeurArchiver.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de la vente'**
  String get vendeurArchiver;

  /// No description provided for @vendeurArchiverAide.
  ///
  /// In fr, this message translates to:
  /// **'Le produit disparaît du Marché. Tu pourras le remettre en vente.'**
  String get vendeurArchiverAide;

  /// No description provided for @vendeurRestaurer.
  ///
  /// In fr, this message translates to:
  /// **'Remettre en vente'**
  String get vendeurRestaurer;

  /// No description provided for @vendeurRestaurerAide.
  ///
  /// In fr, this message translates to:
  /// **'Le produit revient dans le Marché s\'il est complet.'**
  String get vendeurRestaurerAide;

  /// No description provided for @vendeurProduitArchive.
  ///
  /// In fr, this message translates to:
  /// **'Produit retiré de la vente.'**
  String get vendeurProduitArchive;

  /// No description provided for @vendeurProduitRestaure.
  ///
  /// In fr, this message translates to:
  /// **'Produit remis en vente.'**
  String get vendeurProduitRestaure;

  /// No description provided for @vendeurSupprimerProduitTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce produit ?'**
  String get vendeurSupprimerProduitTitre;

  /// No description provided for @vendeurSupprimerProduitTexte.
  ///
  /// In fr, this message translates to:
  /// **'Il sera retiré de ta boutique et de tes publications.'**
  String get vendeurSupprimerProduitTexte;

  /// No description provided for @vendeurProduitSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Produit supprimé.'**
  String get vendeurProduitSupprime;

  /// No description provided for @vendeurNouvellePublication.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle publication'**
  String get vendeurNouvellePublication;

  /// No description provided for @vendeurPublicationMediasAide.
  ///
  /// In fr, this message translates to:
  /// **'Une photo, une vidéo ou un carrousel de 2 à 10 médias. Le premier sert de couverture.'**
  String get vendeurPublicationMediasAide;

  /// No description provided for @vendeurPublicationMediaRequis.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute au moins une photo ou une vidéo.'**
  String get vendeurPublicationMediaRequis;

  /// No description provided for @vendeurLegende.
  ///
  /// In fr, this message translates to:
  /// **'Légende'**
  String get vendeurLegende;

  /// No description provided for @vendeurLegendeAide.
  ///
  /// In fr, this message translates to:
  /// **'Raconte ton produit, donne un prix, une promo…'**
  String get vendeurLegendeAide;

  /// No description provided for @vendeurVisibilite.
  ///
  /// In fr, this message translates to:
  /// **'Visible par'**
  String get vendeurVisibilite;

  /// No description provided for @vendeurVisibilitePublic.
  ///
  /// In fr, this message translates to:
  /// **'Tout le monde'**
  String get vendeurVisibilitePublic;

  /// No description provided for @vendeurVisibiliteAbonnes.
  ///
  /// In fr, this message translates to:
  /// **'Mes abonnés'**
  String get vendeurVisibiliteAbonnes;

  /// No description provided for @vendeurProduitsLies.
  ///
  /// In fr, this message translates to:
  /// **'Produits liés ({nombre}/{max})'**
  String vendeurProduitsLies(int nombre, int max);

  /// No description provided for @vendeurLierProduits.
  ///
  /// In fr, this message translates to:
  /// **'Choisir'**
  String get vendeurLierProduits;

  /// No description provided for @vendeurRetirerProduit.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce produit'**
  String get vendeurRetirerProduit;

  /// No description provided for @vendeurValider.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get vendeurValider;

  /// No description provided for @vendeurPublier.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get vendeurPublier;

  /// No description provided for @vendeurPublicationEnLigne.
  ///
  /// In fr, this message translates to:
  /// **'Publication en ligne.'**
  String get vendeurPublicationEnLigne;

  /// No description provided for @vendeurNouvelleStory.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle story'**
  String get vendeurNouvelleStory;

  /// No description provided for @vendeurStoryChoisir.
  ///
  /// In fr, this message translates to:
  /// **'Touche pour choisir une photo ou une vidéo'**
  String get vendeurStoryChoisir;

  /// No description provided for @vendeurStoryChanger.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get vendeurStoryChanger;

  /// No description provided for @vendeurStoryAide.
  ///
  /// In fr, this message translates to:
  /// **'Visible 24 h. Vidéo de {secondes} secondes au plus.'**
  String vendeurStoryAide(int secondes);

  /// No description provided for @vendeurPublierStoryBouton.
  ///
  /// In fr, this message translates to:
  /// **'Publier la story'**
  String get vendeurPublierStoryBouton;

  /// No description provided for @vendeurStoryEnLigne.
  ///
  /// In fr, this message translates to:
  /// **'Story en ligne pour 24 h.'**
  String get vendeurStoryEnLigne;

  /// No description provided for @creneauMatin.
  ///
  /// In fr, this message translates to:
  /// **'Matin · 8 h – 12 h'**
  String get creneauMatin;

  /// No description provided for @creneauApresMidi.
  ///
  /// In fr, this message translates to:
  /// **'Après-midi · 12 h – 16 h'**
  String get creneauApresMidi;

  /// No description provided for @creneauSoir.
  ///
  /// In fr, this message translates to:
  /// **'Soir · 16 h – 20 h'**
  String get creneauSoir;

  /// No description provided for @moyenMtn.
  ///
  /// In fr, this message translates to:
  /// **'MTN Mobile Money'**
  String get moyenMtn;

  /// No description provided for @moyenOrange.
  ///
  /// In fr, this message translates to:
  /// **'Orange Money'**
  String get moyenOrange;

  /// No description provided for @panierFraisBoutique.
  ///
  /// In fr, this message translates to:
  /// **'Livraison {prix}'**
  String panierFraisBoutique(String prix);

  /// No description provided for @panierLivraisonSelonQuartier.
  ///
  /// In fr, this message translates to:
  /// **'Selon ton quartier'**
  String get panierLivraisonSelonQuartier;

  /// No description provided for @finaliserTitre.
  ///
  /// In fr, this message translates to:
  /// **'Finaliser la commande'**
  String get finaliserTitre;

  /// No description provided for @finaliserLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get finaliserLivraison;

  /// No description provided for @finaliserQuartier.
  ///
  /// In fr, this message translates to:
  /// **'Quartier'**
  String get finaliserQuartier;

  /// No description provided for @finaliserChoisirQuartier.
  ///
  /// In fr, this message translates to:
  /// **'Choisis ton quartier'**
  String get finaliserChoisirQuartier;

  /// No description provided for @finaliserLieu.
  ///
  /// In fr, this message translates to:
  /// **'Lieu de livraison'**
  String get finaliserLieu;

  /// No description provided for @finaliserLieuExemple.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : Carrefour Agip, immeuble bleu'**
  String get finaliserLieuExemple;

  /// No description provided for @finaliserIndications.
  ///
  /// In fr, this message translates to:
  /// **'Indications pour le livreur (facultatif)'**
  String get finaliserIndications;

  /// No description provided for @finaliserIndicationsExemple.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : appeler en arrivant, 2e étage'**
  String get finaliserIndicationsExemple;

  /// No description provided for @finaliserCreneau.
  ///
  /// In fr, this message translates to:
  /// **'Créneau de livraison'**
  String get finaliserCreneau;

  /// No description provided for @finaliserPaiement.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get finaliserPaiement;

  /// No description provided for @finaliserChoisirMoyen.
  ///
  /// In fr, this message translates to:
  /// **'Choisis MTN ou Orange et indique un numéro valide.'**
  String get finaliserChoisirMoyen;

  /// No description provided for @finaliserNumero.
  ///
  /// In fr, this message translates to:
  /// **'Numéro Mobile Money'**
  String get finaliserNumero;

  /// No description provided for @finaliserNumeroAide.
  ///
  /// In fr, this message translates to:
  /// **'La demande de paiement arrive sur ce numéro.'**
  String get finaliserNumeroAide;

  /// No description provided for @finaliserRecapitulatif.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif'**
  String get finaliserRecapitulatif;

  /// No description provided for @finaliserBoutique.
  ///
  /// In fr, this message translates to:
  /// **'{boutique} · {nombre, plural, =1{1 article} other{{nombre} articles}}'**
  String finaliserBoutique(String boutique, int nombre);

  /// No description provided for @finaliserLivraisonBoutique.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get finaliserLivraisonBoutique;

  /// No description provided for @finaliserCalcul.
  ///
  /// In fr, this message translates to:
  /// **'Calcul des frais…'**
  String get finaliserCalcul;

  /// No description provided for @finaliserChoisirQuartierPourFrais.
  ///
  /// In fr, this message translates to:
  /// **'Choisis ton quartier pour voir les frais de livraison.'**
  String get finaliserChoisirQuartierPourFrais;

  /// No description provided for @finaliserDelai.
  ///
  /// In fr, this message translates to:
  /// **'Les articles sont réservés {minutes} minutes, le temps du paiement. L\'argent est gardé par DROPP jusqu\'à la livraison.'**
  String finaliserDelai(int minutes);

  /// No description provided for @finaliserPayer.
  ///
  /// In fr, this message translates to:
  /// **'Payer'**
  String get finaliserPayer;

  /// No description provided for @finaliserPayerMontant.
  ///
  /// In fr, this message translates to:
  /// **'Payer {prix}'**
  String finaliserPayerMontant(String prix);

  /// No description provided for @validationTitre.
  ///
  /// In fr, this message translates to:
  /// **'Validation du paiement'**
  String get validationTitre;

  /// No description provided for @validationAttenteTitre.
  ///
  /// In fr, this message translates to:
  /// **'Valide le paiement sur ton téléphone'**
  String get validationAttenteTitre;

  /// No description provided for @validationAttenteTexte.
  ///
  /// In fr, this message translates to:
  /// **'Une demande a été envoyée au {numero}. Saisis ton code secret pour confirmer.'**
  String validationAttenteTexte(String numero);

  /// No description provided for @validationAttenteTexteSansNumero.
  ///
  /// In fr, this message translates to:
  /// **'Une demande a été envoyée sur ton téléphone. Saisis ton code secret pour confirmer.'**
  String get validationAttenteTexteSansNumero;

  /// No description provided for @validationEchecTitre.
  ///
  /// In fr, this message translates to:
  /// **'Paiement non abouti'**
  String get validationEchecTitre;

  /// No description provided for @validationEchecTexte.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement a été refusé ou annulé. Tes articles restent réservés : réessaie ou change de numéro.'**
  String get validationEchecTexte;

  /// No description provided for @validationExpireeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Délai de paiement dépassé'**
  String get validationExpireeTitre;

  /// No description provided for @validationExpireeTexte.
  ///
  /// In fr, this message translates to:
  /// **'La commande a été annulée et les articles remis en vente. Aucun argent n\'a été prélevé.'**
  String get validationExpireeTexte;

  /// No description provided for @validationOuvrirPage.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir la page de paiement'**
  String get validationOuvrirPage;

  /// No description provided for @validationAide.
  ///
  /// In fr, this message translates to:
  /// **'Pas reçu la demande ? Compose {code} puis valide le paiement en attente.'**
  String validationAide(String code);

  /// No description provided for @validationCopierCode.
  ///
  /// In fr, this message translates to:
  /// **'Copier le code'**
  String get validationCopierCode;

  /// No description provided for @validationChangerNumero.
  ///
  /// In fr, this message translates to:
  /// **'Changer de numéro'**
  String get validationChangerNumero;

  /// No description provided for @validationRelancer.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get validationRelancer;

  /// No description provided for @validationDejaTraitee.
  ///
  /// In fr, this message translates to:
  /// **'Cette commande n\'attend plus de paiement.'**
  String get validationDejaTraitee;

  /// No description provided for @validationRetourPanier.
  ///
  /// In fr, this message translates to:
  /// **'Retour au panier'**
  String get validationRetourPanier;

  /// No description provided for @validationVoirCommande.
  ///
  /// In fr, this message translates to:
  /// **'Voir la commande'**
  String get validationVoirCommande;

  /// No description provided for @confirmeeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Commande confirmée !'**
  String get confirmeeTitre;

  /// No description provided for @confirmeeTexte.
  ///
  /// In fr, this message translates to:
  /// **'Paiement reçu. Le vendeur prépare ta commande ; tu seras prévenu à chaque étape.'**
  String get confirmeeTexte;

  /// No description provided for @confirmeeBoutiques.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =1{1 boutique} other{{nombre} boutiques}}'**
  String confirmeeBoutiques(int nombre);

  /// No description provided for @confirmeeSuivre.
  ///
  /// In fr, this message translates to:
  /// **'Suivre ma commande'**
  String get confirmeeSuivre;

  /// No description provided for @confirmeeContinuer.
  ///
  /// In fr, this message translates to:
  /// **'Continuer mes achats'**
  String get confirmeeContinuer;

  /// No description provided for @commandeAPayer.
  ///
  /// In fr, this message translates to:
  /// **'Tes articles sont réservés. Paie avant la fin du délai pour confirmer la commande.'**
  String get commandeAPayer;

  /// No description provided for @commandePayerMaintenant.
  ///
  /// In fr, this message translates to:
  /// **'Payer maintenant'**
  String get commandePayerMaintenant;

  /// No description provided for @commandeRefusee.
  ///
  /// In fr, this message translates to:
  /// **'Refusée par le vendeur : {motif}. Tu es remboursé.'**
  String commandeRefusee(String motif);

  /// No description provided for @commandeDontLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Dont livraison {prix}'**
  String commandeDontLivraison(String prix);

  /// No description provided for @ventesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Commandes à traiter'**
  String get ventesTitre;

  /// No description provided for @ventesAConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'À confirmer'**
  String get ventesAConfirmer;

  /// No description provided for @ventesToutes.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get ventesToutes;

  /// No description provided for @ventesVideAConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Rien à confirmer'**
  String get ventesVideAConfirmer;

  /// No description provided for @ventesVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande pour l\'instant'**
  String get ventesVide;

  /// No description provided for @ventesVideTexte.
  ///
  /// In fr, this message translates to:
  /// **'Les commandes payées par tes clients apparaissent ici.'**
  String get ventesVideTexte;

  /// No description provided for @ventesClient.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get ventesClient;

  /// No description provided for @ventesArticles.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =1{1 article} other{{nombre} articles}}'**
  String ventesArticles(int nombre);

  /// No description provided for @ventesRestant.
  ///
  /// In fr, this message translates to:
  /// **'{duree} pour confirmer'**
  String ventesRestant(String duree);

  /// No description provided for @ventesDelaiDepasse.
  ///
  /// In fr, this message translates to:
  /// **'Délai de confirmation dépassé'**
  String get ventesDelaiDepasse;

  /// No description provided for @vendeurNombreAConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =1{1 commande à confirmer} other{{nombre} commandes à confirmer}}'**
  String vendeurNombreAConfirmer(int nombre);

  /// No description provided for @venteTitre.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get venteTitre;

  /// No description provided for @venteAConfirmerAvant.
  ///
  /// In fr, this message translates to:
  /// **'Confirme ou refuse dans les {duree}. Sans réponse, la commande est refusée et le client remboursé.'**
  String venteAConfirmerAvant(String duree);

  /// No description provided for @venteMotifRefus.
  ///
  /// In fr, this message translates to:
  /// **'Refusée : {motif}'**
  String venteMotifRefus(String motif);

  /// No description provided for @venteCommission.
  ///
  /// In fr, this message translates to:
  /// **'Commission DROPP'**
  String get venteCommission;

  /// No description provided for @venteNet.
  ///
  /// In fr, this message translates to:
  /// **'Tu reçois'**
  String get venteNet;

  /// No description provided for @venteSequestreTexte.
  ///
  /// In fr, this message translates to:
  /// **'L\'argent est gardé par DROPP et t\'est versé après la livraison.'**
  String get venteSequestreTexte;

  /// No description provided for @venteConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la commande'**
  String get venteConfirmer;

  /// No description provided for @venteRefuser.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get venteRefuser;

  /// No description provided for @venteConfirmee.
  ///
  /// In fr, this message translates to:
  /// **'Commande confirmée. Prépare les articles.'**
  String get venteConfirmee;

  /// No description provided for @venteRefusee.
  ///
  /// In fr, this message translates to:
  /// **'Commande refusée. Le client est remboursé.'**
  String get venteRefusee;

  /// No description provided for @venteDejaTraitee.
  ///
  /// In fr, this message translates to:
  /// **'Cette commande a déjà été traitée.'**
  String get venteDejaTraitee;

  /// No description provided for @venteRefuserTitre.
  ///
  /// In fr, this message translates to:
  /// **'Refuser la commande ?'**
  String get venteRefuserTitre;

  /// No description provided for @venteRefuserTexte.
  ///
  /// In fr, this message translates to:
  /// **'Le client sera remboursé. Indique-lui pourquoi.'**
  String get venteRefuserTexte;

  /// No description provided for @venteMotif.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get venteMotif;

  /// No description provided for @refusMotifRupture.
  ///
  /// In fr, this message translates to:
  /// **'Article en rupture'**
  String get refusMotifRupture;

  /// No description provided for @refusMotifIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'Je ne suis pas disponible'**
  String get refusMotifIndisponible;

  /// No description provided for @refusMotifZone.
  ///
  /// In fr, this message translates to:
  /// **'Quartier non desservi'**
  String get refusMotifZone;

  /// No description provided for @argentTitre.
  ///
  /// In fr, this message translates to:
  /// **'Mon argent'**
  String get argentTitre;

  /// No description provided for @argentEnSequestre.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get argentEnSequestre;

  /// No description provided for @argentLibere.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get argentLibere;

  /// No description provided for @argentExplication.
  ///
  /// In fr, this message translates to:
  /// **'L\'argent d\'une vente reste gardé par DROPP jusqu\'à la livraison, puis devient disponible. L\'équipe DROPP te le verse ensuite sur ton compte Mobile Money.'**
  String get argentExplication;

  /// No description provided for @argentCommission.
  ///
  /// In fr, this message translates to:
  /// **'Commission : {prix}'**
  String argentCommission(String prix);

  /// No description provided for @argentRembourse.
  ///
  /// In fr, this message translates to:
  /// **'Remboursé : {prix}'**
  String argentRembourse(String prix);

  /// No description provided for @argentMouvements.
  ///
  /// In fr, this message translates to:
  /// **'Derniers mouvements'**
  String get argentMouvements;

  /// No description provided for @argentVide.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de vente'**
  String get argentVide;

  /// No description provided for @argentVideTexte.
  ///
  /// In fr, this message translates to:
  /// **'Tes ventes payées apparaîtront ici.'**
  String get argentVideTexte;

  /// No description provided for @argentStatutSequestre.
  ///
  /// In fr, this message translates to:
  /// **'En attente de livraison'**
  String get argentStatutSequestre;

  /// No description provided for @argentStatutLibere.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get argentStatutLibere;

  /// No description provided for @argentStatutRembourse.
  ///
  /// In fr, this message translates to:
  /// **'Remboursée au client'**
  String get argentStatutRembourse;

  /// No description provided for @argentLiberationPrevue.
  ///
  /// In fr, this message translates to:
  /// **'Disponible vers le {date}'**
  String argentLiberationPrevue(String date);

  /// No description provided for @livraisonAAttribuer.
  ///
  /// In fr, this message translates to:
  /// **'En attente d\'un livreur'**
  String get livraisonAAttribuer;

  /// No description provided for @livraisonAttribuee.
  ///
  /// In fr, this message translates to:
  /// **'Livreur attribué'**
  String get livraisonAttribuee;

  /// No description provided for @livraisonEnCollecte.
  ///
  /// In fr, this message translates to:
  /// **'Collecte en cours'**
  String get livraisonEnCollecte;

  /// No description provided for @livraisonAuHub.
  ///
  /// In fr, this message translates to:
  /// **'Au hub DROPP'**
  String get livraisonAuHub;

  /// No description provided for @livraisonEnRemise.
  ///
  /// In fr, this message translates to:
  /// **'En cours de remise'**
  String get livraisonEnRemise;

  /// No description provided for @livraisonLivree.
  ///
  /// In fr, this message translates to:
  /// **'Livrée'**
  String get livraisonLivree;

  /// No description provided for @livraisonAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'Livraison annulée'**
  String get livraisonAnnulee;

  /// No description provided for @articleACollecter.
  ///
  /// In fr, this message translates to:
  /// **'En préparation'**
  String get articleACollecter;

  /// No description provided for @articleCollecte.
  ///
  /// In fr, this message translates to:
  /// **'Collecté'**
  String get articleCollecte;

  /// No description provided for @articleAuHub.
  ///
  /// In fr, this message translates to:
  /// **'Au hub'**
  String get articleAuHub;

  /// No description provided for @articleARemettre.
  ///
  /// In fr, this message translates to:
  /// **'En remise'**
  String get articleARemettre;

  /// No description provided for @articleRemis.
  ///
  /// In fr, this message translates to:
  /// **'Remis'**
  String get articleRemis;

  /// No description provided for @profilSectionLivreur.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get profilSectionLivreur;

  /// No description provided for @livreurEspaceTitre.
  ///
  /// In fr, this message translates to:
  /// **'Mes missions'**
  String get livreurEspaceTitre;

  /// No description provided for @livreurGainsTitre.
  ///
  /// In fr, this message translates to:
  /// **'Mes gains'**
  String get livreurGainsTitre;

  /// No description provided for @livreurGainsDuJour.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui : {montant} · {nombre, plural, =0{aucune livraison} =1{1 livraison} other{{nombre} livraisons}}'**
  String livreurGainsDuJour(String montant, int nombre);

  /// No description provided for @livreurAucuneMission.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mission pour l\'instant'**
  String get livreurAucuneMission;

  /// No description provided for @livreurAucuneMissionTexte.
  ///
  /// In fr, this message translates to:
  /// **'Les missions attribuées par l\'équipe DROPP apparaissent ici. Tire vers le bas pour actualiser.'**
  String get livreurAucuneMissionTexte;

  /// No description provided for @livreurLivreesAujourdhui.
  ///
  /// In fr, this message translates to:
  /// **'Livrées aujourd\'hui'**
  String get livreurLivreesAujourdhui;

  /// No description provided for @livreurBoutiques.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =1{1 boutique} other{{nombre} boutiques}}'**
  String livreurBoutiques(int nombre);

  /// No description provided for @livreurColis.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =0{aucun colis} =1{1 colis} other{{nombre} colis}}'**
  String livreurColis(int nombre);

  /// No description provided for @livreurColisRestants.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =0{tout est remis} =1{1 restant} other{{nombre} restants}}'**
  String livreurColisRestants(int nombre);

  /// No description provided for @livreurTourneeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Tournée'**
  String get livreurTourneeTitre;

  /// No description provided for @livreurEtapeCollecte.
  ///
  /// In fr, this message translates to:
  /// **'Collecte chez les boutiques'**
  String get livreurEtapeCollecte;

  /// No description provided for @livreurEtapeHub.
  ///
  /// In fr, this message translates to:
  /// **'Dépôt au hub'**
  String get livreurEtapeHub;

  /// No description provided for @livreurEtapeRemise.
  ///
  /// In fr, this message translates to:
  /// **'Remise au client'**
  String get livreurEtapeRemise;

  /// No description provided for @livreurScannerCollecte.
  ///
  /// In fr, this message translates to:
  /// **'Scanner à la collecte'**
  String get livreurScannerCollecte;

  /// No description provided for @livreurScannerHub.
  ///
  /// In fr, this message translates to:
  /// **'Scanner au hub'**
  String get livreurScannerHub;

  /// No description provided for @livreurScannerRemise.
  ///
  /// In fr, this message translates to:
  /// **'Scanner chez le client'**
  String get livreurScannerRemise;

  /// No description provided for @livreurSaisirCode.
  ///
  /// In fr, this message translates to:
  /// **'Saisir le code du client'**
  String get livreurSaisirCode;

  /// No description provided for @livreurAttenteVendeur.
  ///
  /// In fr, this message translates to:
  /// **'En attente de confirmation d\'une boutique'**
  String get livreurAttenteVendeur;

  /// No description provided for @livreurVenteNonConfirmee.
  ///
  /// In fr, this message translates to:
  /// **'La boutique n\'a pas encore confirmé : rien à collecter pour l\'instant.'**
  String get livreurVenteNonConfirmee;

  /// No description provided for @livreurAppeler.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get livreurAppeler;

  /// No description provided for @livreurCodeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Code de remise'**
  String get livreurCodeTitre;

  /// No description provided for @livreurCodeTexte.
  ///
  /// In fr, this message translates to:
  /// **'Demande au client son code à 4 chiffres, affiché dans sa commande. 5 essais au plus.'**
  String get livreurCodeTexte;

  /// No description provided for @livreurValiderRemise.
  ///
  /// In fr, this message translates to:
  /// **'Valider la remise'**
  String get livreurValiderRemise;

  /// No description provided for @livreurCodeIncorrect.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect. Vérifie-le avec le client.'**
  String get livreurCodeIncorrect;

  /// No description provided for @livreurRemiseBloquee.
  ///
  /// In fr, this message translates to:
  /// **'Remise impossible pour l\'instant (trop d\'essais ou colis manquant). Appelle le support DROPP.'**
  String get livreurRemiseBloquee;

  /// No description provided for @livreurRemiseReussie.
  ///
  /// In fr, this message translates to:
  /// **'Commande livrée. Merci !'**
  String get livreurRemiseReussie;

  /// No description provided for @livreurLampe.
  ///
  /// In fr, this message translates to:
  /// **'Lampe'**
  String get livreurLampe;

  /// No description provided for @livreurScanOk.
  ///
  /// In fr, this message translates to:
  /// **'{nom} : scanné'**
  String livreurScanOk(String nom);

  /// No description provided for @livreurScanDeja.
  ///
  /// In fr, this message translates to:
  /// **'{nom} : déjà scanné à cette étape'**
  String livreurScanDeja(String nom);

  /// No description provided for @livreurScanInconnu.
  ///
  /// In fr, this message translates to:
  /// **'Étiquette inconnue. Vérifie le code.'**
  String get livreurScanInconnu;

  /// No description provided for @livreurScanAutreMission.
  ///
  /// In fr, this message translates to:
  /// **'Ce colis ne fait pas partie de tes missions.'**
  String get livreurScanAutreMission;

  /// No description provided for @livreurScanMauvaiseEtape.
  ///
  /// In fr, this message translates to:
  /// **'Ce colis ne peut pas être scanné à cette étape.'**
  String get livreurScanMauvaiseEtape;

  /// No description provided for @livreurScanProgression.
  ///
  /// In fr, this message translates to:
  /// **'{faits} sur {total} colis scannés'**
  String livreurScanProgression(int faits, int total);

  /// No description provided for @livreurScanTermine.
  ///
  /// In fr, this message translates to:
  /// **'Tous les colis sont scannés.'**
  String get livreurScanTermine;

  /// No description provided for @livreurSaisieManuelle.
  ///
  /// In fr, this message translates to:
  /// **'Saisir le code'**
  String get livreurSaisieManuelle;

  /// No description provided for @livreurCodeEtiquette.
  ///
  /// In fr, this message translates to:
  /// **'Code de l\'étiquette'**
  String get livreurCodeEtiquette;

  /// No description provided for @livreurValiderCode.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get livreurValiderCode;

  /// No description provided for @livreurContinuer.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get livreurContinuer;

  /// No description provided for @livreurTerminerScan.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get livreurTerminerScan;

  /// No description provided for @livreurCameraIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'Caméra indisponible. Autorise l\'accès à la caméra ou saisis le code imprimé sous le QR.'**
  String get livreurCameraIndisponible;

  /// No description provided for @livreurGainsEnAttente.
  ///
  /// In fr, this message translates to:
  /// **'À verser'**
  String get livreurGainsEnAttente;

  /// No description provided for @livreurGainsVerses.
  ///
  /// In fr, this message translates to:
  /// **'Déjà versé'**
  String get livreurGainsVerses;

  /// No description provided for @livreurGainsExplication.
  ///
  /// In fr, this message translates to:
  /// **'Tu touches 75 % des frais de chaque livraison. L\'équipe DROPP verse tes gains sur ton Mobile Money.'**
  String get livreurGainsExplication;

  /// No description provided for @livreurLivraisons.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =0{Aucune livraison} =1{1 livraison} other{{nombre} livraisons}}'**
  String livreurLivraisons(int nombre);

  /// No description provided for @livreurGainVerse.
  ///
  /// In fr, this message translates to:
  /// **'versé'**
  String get livreurGainVerse;

  /// No description provided for @livreurGainEnAttente.
  ///
  /// In fr, this message translates to:
  /// **'à verser'**
  String get livreurGainEnAttente;

  /// No description provided for @suiviPreparation.
  ///
  /// In fr, this message translates to:
  /// **'Préparation'**
  String get suiviPreparation;

  /// No description provided for @suiviCollecte.
  ///
  /// In fr, this message translates to:
  /// **'Collecte'**
  String get suiviCollecte;

  /// No description provided for @suiviHub.
  ///
  /// In fr, this message translates to:
  /// **'Hub'**
  String get suiviHub;

  /// No description provided for @suiviLivree.
  ///
  /// In fr, this message translates to:
  /// **'Livrée'**
  String get suiviLivree;

  /// No description provided for @suiviCodeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Ton code de remise'**
  String get suiviCodeTitre;

  /// No description provided for @suiviCodeTexte.
  ///
  /// In fr, this message translates to:
  /// **'Donne-le au livreur seulement quand tu as tous tes articles en main.'**
  String get suiviCodeTexte;

  /// No description provided for @suiviLivreur.
  ///
  /// In fr, this message translates to:
  /// **'Livreur : {prenom}'**
  String suiviLivreur(String prenom);

  /// No description provided for @problemeSignaler.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get problemeSignaler;

  /// No description provided for @problemeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get problemeTitre;

  /// No description provided for @problemeArticleManquant.
  ///
  /// In fr, this message translates to:
  /// **'Article manquant'**
  String get problemeArticleManquant;

  /// No description provided for @problemeArticleEndommage.
  ///
  /// In fr, this message translates to:
  /// **'Article endommagé'**
  String get problemeArticleEndommage;

  /// No description provided for @problemeNonConforme.
  ///
  /// In fr, this message translates to:
  /// **'Pas conforme à l\'annonce'**
  String get problemeNonConforme;

  /// No description provided for @problemeNonRecu.
  ///
  /// In fr, this message translates to:
  /// **'Commande non reçue'**
  String get problemeNonRecu;

  /// No description provided for @problemeAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get problemeAutre;

  /// No description provided for @problemeDescription.
  ///
  /// In fr, this message translates to:
  /// **'Décris le problème'**
  String get problemeDescription;

  /// No description provided for @problemeDescriptionAide.
  ///
  /// In fr, this message translates to:
  /// **'10 caractères au moins. Le support DROPP te contactera.'**
  String get problemeDescriptionAide;

  /// No description provided for @problemeArgentBloque.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement de cette boutique reste bloqué le temps du traitement.'**
  String get problemeArgentBloque;

  /// No description provided for @problemeEnvoyer.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get problemeEnvoyer;

  /// No description provided for @problemeEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Signalement envoyé. Le support te contacte rapidement.'**
  String get problemeEnvoye;

  /// No description provided for @problemeEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Problème signalé : le support DROPP te contacte.'**
  String get problemeEnCours;

  /// No description provided for @problemeImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Signalement impossible : déjà en cours, ou délai dépassé. Contacte le support.'**
  String get problemeImpossible;

  /// No description provided for @venteEtiquettesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Étiquettes à coller'**
  String get venteEtiquettesTitre;

  /// No description provided for @venteEtiquettesTexte.
  ///
  /// In fr, this message translates to:
  /// **'Colle chaque étiquette sur l\'article correspondant (imprimée, ou code recopié lisiblement). Le livreur la scanne à la collecte.'**
  String get venteEtiquettesTexte;

  /// No description provided for @vendeurStoryLierProduit.
  ///
  /// In fr, this message translates to:
  /// **'Lier un produit (facultatif)'**
  String get vendeurStoryLierProduit;

  /// No description provided for @storyVoirProduit.
  ///
  /// In fr, this message translates to:
  /// **'Voir le produit'**
  String get storyVoirProduit;

  /// No description provided for @livreurEnService.
  ///
  /// In fr, this message translates to:
  /// **'En service'**
  String get livreurEnService;

  /// No description provided for @livreurHorsService.
  ///
  /// In fr, this message translates to:
  /// **'Hors service'**
  String get livreurHorsService;

  /// No description provided for @livreurServiceAide.
  ///
  /// In fr, this message translates to:
  /// **'Active-le quand tu es prêt à recevoir des missions.'**
  String get livreurServiceAide;

  /// No description provided for @argentVerse.
  ///
  /// In fr, this message translates to:
  /// **'Versé : {prix}'**
  String argentVerse(String prix);

  /// No description provided for @argentStatutVerse.
  ///
  /// In fr, this message translates to:
  /// **'Versé sur ton Mobile Money'**
  String get argentStatutVerse;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
