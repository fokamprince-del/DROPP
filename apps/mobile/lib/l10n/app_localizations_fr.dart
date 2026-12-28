// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get nomApp => 'DROPP';

  @override
  String get navAccueil => 'Accueil';

  @override
  String get navDecouvrir => 'Découvrir';

  @override
  String get navPanier => 'Panier';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfil => 'Profil';

  @override
  String get baselineApp => 'Le marché camerounais dans ta poche';

  @override
  String navPanierArticles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return 'Panier, $_temp0';
  }

  @override
  String navMessagesNonLus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non lus',
      one: '1 non lu',
    );
    return 'Messages, $_temp0';
  }

  @override
  String get champPrenom => 'Prénom';

  @override
  String get champNom => 'Nom';

  @override
  String get champSexe => 'Sexe';

  @override
  String get sexeMasculin => 'Homme';

  @override
  String get sexeFeminin => 'Femme';

  @override
  String get sexeAutre => 'Autre';

  @override
  String get champTelephone => 'Téléphone';

  @override
  String get champEmailFacultatif => 'Email (facultatif)';

  @override
  String get champMotDePasse => 'Mot de passe';

  @override
  String get champIdentifiantPlaceholder => '+2376******** ';

  @override
  String get erreurRequis => 'Ce champ est obligatoire';

  @override
  String get erreurTelephoneInvalide => 'Numéro de téléphone invalide';

  @override
  String get erreurEmailInvalide => 'Adresse email invalide';

  @override
  String get erreurMotDePasseCourt => '8 caractères minimum';

  @override
  String get erreurCodeIncomplet => 'Saisis les 6 chiffres du code';

  @override
  String get forceMotDePasse1 =>
      'Faible. Utilise 8 caractères minimum, avec lettres et chiffres.';

  @override
  String get forceMotDePasse2 =>
      'Moyen. Ajoute des chiffres ou des majuscules.';

  @override
  String get forceMotDePasse3 =>
      'Solide. Ajoute un symbole pour le rendre très solide.';

  @override
  String get forceMotDePasse4 => 'Très solide.';

  @override
  String get champCode => 'Code de vérification';

  @override
  String get motDePasseAfficher => 'Afficher le mot de passe';

  @override
  String get motDePasseMasquer => 'Masquer le mot de passe';

  @override
  String get champIdentifiant => 'Téléphone ou email';

  @override
  String get champNouveauMotDePasse => 'Nouveau mot de passe';

  @override
  String get erreurIdentifiantInvalide => 'Numéro ou email invalide';

  @override
  String get erreurReseau => 'Pas de connexion internet.';

  @override
  String get erreurDelai =>
      'Le serveur met trop de temps à répondre. Réessaie.';

  @override
  String get erreurTropDeTentatives =>
      'Trop de tentatives. Patiente une minute avant de réessayer.';

  @override
  String get erreurServeur =>
      'Le serveur rencontre un problème. Réessaie plus tard.';

  @override
  String get erreurInterdit =>
      'Ce compte ne peut pas être utilisé pour le moment.';

  @override
  String get erreurRequeteInvalide => 'Vérifie les informations saisies.';

  @override
  String get erreurInconnue => 'Une erreur est survenue. Réessaie.';

  @override
  String get erreurIdentifiantsIncorrects => 'Identifiants incorrects.';

  @override
  String get erreurCompteExistant =>
      'Un compte existe déjà avec ce numéro ou cet email.';

  @override
  String get erreurCodeIncorrect =>
      'Code incorrect ou expiré. Vérifie-le ou demande-en un nouveau.';

  @override
  String get erreurCodeExpire =>
      'Code expiré ou trop d\'essais. Demande un nouveau code.';

  @override
  String get erreurVerificationExpiree =>
      'Vérification expirée. Recommence depuis le début.';

  @override
  String get erreurRequeteEnCours =>
      'Une demande identique est en cours. Patiente un instant.';

  @override
  String get sessionExpiree => 'Ta session a expiré. Reconnecte-toi.';

  @override
  String get inscriptionTitre => 'Crée ton compte';

  @override
  String get inscriptionSousTitre =>
      'Un code d\'activation te sera envoyé par SMS.';

  @override
  String get inscriptionBouton => 'Recevoir le code par SMS';

  @override
  String get inscriptionConditions =>
      'En continuant, tu acceptes les conditions d\'utilisation.';

  @override
  String get continuer => 'Continuer';

  @override
  String get inscriptionSousTitreIdentite => 'Dis-nous qui tu es.';

  @override
  String get inscriptionSousTitreCompte =>
      'Choisis comment te connecter. Un code d\'activation te sera envoyé par SMS.';

  @override
  String get jaiDejaUnCompte => 'J\'ai déjà un compte';

  @override
  String get connexionTitre => 'Content de te revoir';

  @override
  String get connexionSousTitre => 'Connecte-toi avec ton numéro ou ton email.';

  @override
  String get connexionBouton => 'Se connecter';

  @override
  String get creerUnCompte => 'Créer un compte';

  @override
  String get motDePasseOublieLien => 'Mot de passe oublié ?';

  @override
  String get ouSeparateur => 'ou';

  @override
  String get googleSeConnecter => 'Se connecter avec Google';

  @override
  String get googleSInscrire => 'S\'inscrire avec Google';

  @override
  String get fonctionnaliteBientot =>
      'Cette fonctionnalité n\'est pas encore disponible.';

  @override
  String get codeTitre => 'Entre le code reçu par SMS';

  @override
  String codeEnvoyeA(String numero) {
    return 'Envoyé au $numero. Valable 5 minutes.';
  }

  @override
  String get codeEnvoyeAuCompte =>
      'Un code vient d\'être envoyé par SMS au numéro de ton compte. Valable 5 minutes.';

  @override
  String get codeVerifier => 'Vérifier';

  @override
  String get renvoyerCode => 'Renvoyer le code';

  @override
  String renvoyerCodeDans(String duree) {
    return 'Renvoyer le code dans $duree';
  }

  @override
  String get oubliTitre => 'Mot de passe oublié';

  @override
  String get oubliSousTitre =>
      'Saisis ton numéro ou ton email. Si un compte existe, un code te sera envoyé.';

  @override
  String get oubliSecurite =>
      'Par sécurité, toutes tes sessions seront déconnectées après le changement.';

  @override
  String get oubliBouton => 'Recevoir un code';

  @override
  String get reinitTitre => 'Nouveau mot de passe';

  @override
  String get reinitSousTitre =>
      'Saisis le code reçu, puis choisis un nouveau mot de passe.';

  @override
  String get reinitBouton => 'Changer le mot de passe';

  @override
  String get reessayer => 'Réessayer';

  @override
  String get rienAAfficher => 'Rien à afficher pour le moment.';

  @override
  String get tempsInstant => 'à l\'instant';

  @override
  String tempsMinutes(int n) {
    return 'il y a $n min';
  }

  @override
  String tempsHeures(int n) {
    return 'il y a $n h';
  }

  @override
  String tempsJours(int n) {
    return 'il y a $n j';
  }

  @override
  String get filPourToi => 'Pour toi';

  @override
  String get filAbonnements => 'Abonnements';

  @override
  String get filPourToiVide =>
      'Aucune publication pour le moment. Reviens bientôt !';

  @override
  String get filAbonnementsVideTitre => 'Ton fil est encore vide';

  @override
  String get filAbonnementsVideTexte =>
      'Suis des boutiques pour voir leurs nouveautés ici en premier.';

  @override
  String get filDecouvrirBoutiques => 'Découvrir des boutiques';

  @override
  String get filConnexionTitre => 'Connecte-toi pour suivre des boutiques';

  @override
  String get filConnexionTexte =>
      'Les nouveautés des boutiques que tu suis apparaîtront ici.';

  @override
  String get publicationTitre => 'Publication';

  @override
  String publicationOuvrir(String boutique) {
    return 'Voir la publication de $boutique';
  }

  @override
  String publicationVues(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString vues',
      one: '1 vue',
      zero: 'aucune vue',
    );
    return '$_temp0';
  }

  @override
  String publicationLikes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count j\'aime',
      one: '1 j\'aime',
      zero: 'Aucun j\'aime',
    );
    return '$_temp0';
  }

  @override
  String publicationCommentaires(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
      zero: 'Aucun commentaire',
    );
    return '$_temp0';
  }

  @override
  String get publicationAbonnes => 'Réservée aux abonnés';

  @override
  String get publicationProduits => 'Dans cette publication';

  @override
  String get mediaVideo => 'Vidéo';

  @override
  String mediaPosition(int position, int total) {
    return '$position/$total';
  }

  @override
  String get videoIllisible =>
      'Impossible de lire la vidéo. Touche pour réessayer.';

  @override
  String storyDe(String boutique) {
    return 'Story de $boutique';
  }

  @override
  String storyNouvelle(String boutique) {
    return '$boutique, nouvelle story';
  }

  @override
  String get storySuivante => 'Story suivante';

  @override
  String get storyPrecedente => 'Story précédente';

  @override
  String get storyFermer => 'Fermer';

  @override
  String get storyIllisible => 'Cette story ne peut pas être affichée.';

  @override
  String get annuler => 'Annuler';

  @override
  String get supprimer => 'Supprimer';

  @override
  String get erreurActionInterdite =>
      'Action impossible avec ce compte. Vérifie ton numéro de téléphone.';

  @override
  String get erreurContenuIntrouvable => 'Ce contenu n\'est plus disponible.';

  @override
  String get favoriAjouter => 'Ajouter aux favoris';

  @override
  String get favoriRetirer => 'Retirer des favoris';

  @override
  String get partageTitre => 'Partager';

  @override
  String get partageCopierLien => 'Copier le lien';

  @override
  String get partageLienCopie => 'Lien copié';

  @override
  String get partageWhatsAppAbsent =>
      'Impossible d\'ouvrir WhatsApp sur cet appareil.';

  @override
  String partageTexte(String boutique, String lien) {
    return 'Découvre $boutique sur DROPP : $lien';
  }

  @override
  String commentairesTitre(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
      zero: 'Commentaires',
    );
    return '$_temp0';
  }

  @override
  String get commentairesVide => 'Pas encore de commentaire. Sois le premier !';

  @override
  String commentairesVoirReponses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir $count autres réponses',
      one: 'Voir 1 autre réponse',
    );
    return '$_temp0';
  }

  @override
  String get commentairesConnexion => 'Connecte-toi pour commenter';

  @override
  String get commentaireRepondre => 'Répondre';

  @override
  String get commentaireCreateur => 'Créateur';

  @override
  String commentaireReponseA(String auteur) {
    return 'Réponse à $auteur';
  }

  @override
  String get commentairePlaceholder =>
      'Ajouter un commentaire… (@pseudo pour mentionner)';

  @override
  String get commentairePublier => 'Publier';

  @override
  String get commentaireSupprimerTitre => 'Supprimer ce commentaire ?';

  @override
  String get commentaireSupprimerTexte =>
      'Il disparaîtra pour tout le monde, avec ses réponses.';

  @override
  String get rechercheIndice => 'Robe, téléphone, boutique…';

  @override
  String get rechercheEffacer => 'Effacer la recherche';

  @override
  String get decouvrirProduits => 'Produits';

  @override
  String get decouvrirBoutiques => 'Boutiques';

  @override
  String get catalogueTout => 'Tout';

  @override
  String get catalogueVide => 'Aucun produit avec ces filtres';

  @override
  String get catalogueEffacerFiltres => 'Effacer les filtres';

  @override
  String get boutiquesVide => 'Aucune boutique trouvée';

  @override
  String get triRecents => 'Plus récents';

  @override
  String get triPrixCroissant => 'Prix croissant';

  @override
  String get triPrixDecroissant => 'Prix décroissant';

  @override
  String get triPopulaires => 'Les plus aimés';

  @override
  String get filtresTitre => 'Filtres';

  @override
  String get filtresPrix => 'Prix (FCFA)';

  @override
  String get filtresPrixMin => 'Min';

  @override
  String get filtresPrixMax => 'Max';

  @override
  String get filtresTri => 'Trier par';

  @override
  String get filtresEnStock => 'En stock uniquement';

  @override
  String get filtresReinitialiser => 'Réinitialiser';

  @override
  String get filtresAppliquer => 'Voir les produits';

  @override
  String prixMoinsDe(String montant) {
    return 'Moins de $montant';
  }

  @override
  String prixPlusDe(String montant) {
    return 'Plus de $montant';
  }

  @override
  String prixAPartirDe(String prix) {
    return 'À partir de $prix';
  }

  @override
  String get stockEnStock => 'En stock';

  @override
  String get stockRupture => 'Rupture de stock';

  @override
  String stockPlusQue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plus que $count en stock',
      one: 'Plus qu\'1 en stock',
    );
    return '$_temp0';
  }

  @override
  String varianteNumero(int numero) {
    return 'Option $numero';
  }

  @override
  String get avisTitre => 'Avis';

  @override
  String avisTitreNombre(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Avis ($count)',
      zero: 'Avis',
    );
    return '$_temp0';
  }

  @override
  String avisNombre(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
      zero: 'aucun avis',
    );
    return '$_temp0';
  }

  @override
  String get avisAucun => 'Pas encore d\'avis sur ce produit.';

  @override
  String avisVoirTous(int count) {
    return 'Voir les $count avis';
  }

  @override
  String avisNote(int note) {
    return '$note étoiles sur 5';
  }

  @override
  String avisMoyenne(String note) {
    return 'Note moyenne : $note sur 5';
  }

  @override
  String get avisAchatVerifie => 'Achat vérifié';

  @override
  String get boutiqueSuivre => 'Suivre';

  @override
  String get boutiqueAbonne => 'Abonné';

  @override
  String boutiqueAbonnes(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString abonnés',
      one: '1 abonné',
      zero: 'aucun abonné',
    );
    return '$_temp0';
  }

  @override
  String boutiqueAbonnesLibelle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'abonnés',
      one: 'abonné',
    );
    return '$_temp0';
  }

  @override
  String boutiqueProduitsLibelle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'produits',
      one: 'produit',
    );
    return '$_temp0';
  }

  @override
  String get boutiquePublications => 'Publications';

  @override
  String get boutiqueAucunProduit => 'Aucun produit en ligne pour le moment.';

  @override
  String get boutiqueAucunePublication => 'Aucune publication pour le moment.';

  @override
  String get abonnementsTitre => 'Mes abonnements';

  @override
  String get abonnementsVideTitre => 'Tu ne suis encore aucune boutique';

  @override
  String abonnementsDepuis(String date) {
    return 'Abonné depuis le $date';
  }

  @override
  String get champEmail => 'Adresse email';

  @override
  String get erreurEmailUtilisee => 'Cette adresse email est déjà utilisée.';

  @override
  String get erreurMotDePasseIncorrect => 'Mot de passe incorrect.';

  @override
  String get emailTitre => 'Confirme ton adresse email';

  @override
  String emailSousTitre(String email) {
    return 'Nous avons envoyé un code à $email. Elle servira à récupérer ton compte.';
  }

  @override
  String get emailConfirmer => 'Confirmer';

  @override
  String get emailConfirmee => 'Adresse email confirmée.';

  @override
  String get emailPlusTard => 'Plus tard';

  @override
  String get emailChangerLien => 'Changer d\'adresse';

  @override
  String get emailAjouterTitre => 'Ajoute ton adresse email';

  @override
  String get emailChangerTitre => 'Changer d\'adresse email';

  @override
  String get emailChangerSousTitre =>
      'Un code sera envoyé à la nouvelle adresse. L\'ancienne reste active jusqu\'à la confirmation.';

  @override
  String get emailRecevoirCode => 'Recevoir le code';

  @override
  String get emailTitreConfirmee => 'Adresse email confirmée';

  @override
  String emailDejaConfirmee(String email) {
    return '$email est confirmée. Tu peux t\'en servir pour récupérer ton compte.';
  }

  @override
  String get enregistrer => 'Enregistrer';

  @override
  String get aujourdhui => 'Aujourd\'hui';

  @override
  String get hier => 'Hier';

  @override
  String get mediaGaleriePhoto => 'Photo de la galerie';

  @override
  String get mediaPrendrePhoto => 'Prendre une photo';

  @override
  String get mediaGalerieVideo => 'Vidéo de la galerie';

  @override
  String get mediaFilmer => 'Filmer une vidéo';

  @override
  String fichierTropGros(int mo) {
    return 'Fichier trop volumineux : $mo Mo au maximum.';
  }

  @override
  String get fichierFormatRefuse =>
      'Format non pris en charge. Choisis une photo (JPEG, PNG, WebP) ou une vidéo (MP4, MOV).';

  @override
  String get panierVide => 'Ton panier est vide';

  @override
  String get panierVideTexte =>
      'Ajoute des articles depuis la fiche d\'un produit.';

  @override
  String panierNombreArticles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String get panierAjouter => 'Ajouter au panier';

  @override
  String get panierChoisirOption => 'Choisis une option';

  @override
  String get panierAjoute => 'Ajouté au panier';

  @override
  String get panierVoir => 'Voir';

  @override
  String get panierStockInsuffisant => 'Stock insuffisant pour cette quantité.';

  @override
  String panierStockRestant(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plus que $count en stock : réduis la quantité',
      one: 'Plus qu\'1 en stock : réduis la quantité',
    );
    return '$_temp0';
  }

  @override
  String get panierIndisponible => 'Plus disponible : retire-le pour commander';

  @override
  String get panierPrixModifie => 'Prix mis à jour depuis l\'ajout';

  @override
  String panierQuantite(int count) {
    return 'Quantité : $count';
  }

  @override
  String get panierMoins => 'Diminuer la quantité';

  @override
  String get panierPlus => 'Augmenter la quantité';

  @override
  String get panierSousTotal => 'Sous-total';

  @override
  String get panierLivraison => 'Livraison';

  @override
  String get panierLivraisonPlusTard => 'Calculée à l\'étape suivante';

  @override
  String get panierTotal => 'Total';

  @override
  String get panierProtection =>
      'Paiement protégé : le vendeur est payé après la livraison.';

  @override
  String get panierNonCommandable =>
      'Retire les articles indisponibles pour commander.';

  @override
  String panierCommander(String prix) {
    return 'Commander · $prix';
  }

  @override
  String get commanderTitre => 'Passer la commande ?';

  @override
  String commanderTexte(int minutes) {
    return 'Les articles sont réservés pendant $minutes minutes, le temps du paiement. Sans paiement, la commande est annulée et le stock rendu.';
  }

  @override
  String get commanderConfirmer => 'Commander';

  @override
  String get commanderPanierChange =>
      'Ton panier a changé (stock ou prix). Vérifie-le avant de commander.';

  @override
  String get commandesTitre => 'Mes commandes';

  @override
  String get commandesVide => 'Aucune commande pour le moment';

  @override
  String get commandeTitre => 'Commande';

  @override
  String commandeDu(String date) {
    return 'Commande du $date';
  }

  @override
  String get commandeAPayerAvant => 'À payer avant l\'annulation automatique';

  @override
  String get commandeDelaiDepasse =>
      'Délai dépassé : la commande va être annulée.';

  @override
  String get commandePaiementBientot =>
      'Le paiement par Mobile Money (MTN MoMo, Orange Money) arrive très bientôt dans l\'application.';

  @override
  String get commandeAnnuler => 'Annuler la commande';

  @override
  String get commandeAnnulerTitre => 'Annuler cette commande ?';

  @override
  String get commandeAnnulerTexte => 'Les articles seront remis en vente.';

  @override
  String get commandeGarder => 'Garder';

  @override
  String get commandeDejaTraitee => 'Cette commande a déjà été traitée.';

  @override
  String get statutEnAttentePaiement => 'En attente de paiement';

  @override
  String get statutNouvelle => 'Payée';

  @override
  String get statutEnCours => 'En préparation';

  @override
  String get statutExpediee => 'Expédiée';

  @override
  String get statutLivree => 'Livrée';

  @override
  String get statutAnnulee => 'Annulée';

  @override
  String get statutEnLitige => 'En litige';

  @override
  String get adressesTitre => 'Mes adresses';

  @override
  String get adressesVide => 'Aucune adresse enregistrée';

  @override
  String get adressesVideTexte =>
      'Ajoute une adresse pour être livré plus vite.';

  @override
  String get adresseAjouter => 'Ajouter une adresse';

  @override
  String get adresseModifier => 'Modifier l\'adresse';

  @override
  String get adresseSupprimerTitre => 'Supprimer cette adresse ?';

  @override
  String get adresseLivraison => 'Livraison';

  @override
  String get adresseFacturation => 'Facturation';

  @override
  String get adresseAutre => 'Autre';

  @override
  String get adressePrincipale => 'Principale';

  @override
  String get adresseLigne1 => 'Quartier, rue, point de repère';

  @override
  String get adresseLigne2 => 'Complément (bâtiment, étage…)';

  @override
  String get adresseVille => 'Ville';

  @override
  String get adresseRegion => 'Région';

  @override
  String get adressePays => 'Pays';

  @override
  String get adresseCodePostal => 'Code postal';

  @override
  String get adresseDefinirPrincipale => 'Adresse principale';

  @override
  String get avisANoterTitre => 'Avis à laisser';

  @override
  String get avisANoterVide => 'Rien à noter pour le moment';

  @override
  String get avisANoterVideTexte => 'Tes articles livrés apparaîtront ici.';

  @override
  String avisCommandeLe(String date) {
    return 'commandé le $date';
  }

  @override
  String get avisNoter => 'Noter';

  @override
  String get avisTonAvis => 'Ton avis';

  @override
  String get avisCommentaireIndice =>
      'Qualité, taille, livraison… (facultatif)';

  @override
  String get avisPublier => 'Publier l\'avis';

  @override
  String get avisModifier => 'Modifier mon avis';

  @override
  String get avisSupprimerTitre => 'Supprimer ton avis ?';

  @override
  String get avisMesActions => 'Gérer mon avis';

  @override
  String get avisNonModifiable =>
      'Un avis n\'est plus modifiable après 30 jours.';

  @override
  String get avisDejaDonne => 'Tu as déjà donné ton avis sur cet article.';

  @override
  String get boutiqueMessage => 'Message';

  @override
  String get boutiqueEcrire => 'Écrire à la boutique';

  @override
  String get conversationsVide => 'Aucune conversation';

  @override
  String get conversationsVideTexte =>
      'Écris à une boutique depuis la fiche d\'un produit ou sa page.';

  @override
  String get conversationCompteSupprime => 'Compte supprimé';

  @override
  String messageDeMoi(String texte) {
    return 'Toi : $texte';
  }

  @override
  String get messagePhoto => '📷 Photo';

  @override
  String get messageVideo => '🎥 Vidéo';

  @override
  String get messagePieceJointe => '📎 Pièce jointe';

  @override
  String get messageIndice => 'Écris un message…';

  @override
  String get messageEnvoyer => 'Envoyer';

  @override
  String get messageJoindre => 'Joindre une photo ou une vidéo';

  @override
  String messagePiecesMax(int max) {
    return '$max fichiers au plus par message.';
  }

  @override
  String messageFichiers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$_temp0';
  }

  @override
  String get messageEnvoi => 'Envoi…';

  @override
  String get messageEnvoye => 'Envoyé';

  @override
  String get messageLu => 'Lu';

  @override
  String get messageEnvoiInterdit =>
      'Impossible d\'écrire dans cette conversation.';

  @override
  String get discussionDebut => 'Début de la conversation';

  @override
  String get discussionFermee => 'Cette conversation est fermée.';

  @override
  String get plusDOptions => 'Plus d\'options';

  @override
  String get discussionEcrit => 'en train d\'écrire…';

  @override
  String get signaler => 'Signaler';

  @override
  String get signalerTitre => 'Signaler ce contenu';

  @override
  String get signalementDescriptionObligatoire =>
      'Explique ce qui ne va pas (obligatoire)';

  @override
  String get signalementDescriptionFacultative => 'Précisions (facultatif)';

  @override
  String get signalementEnvoyer => 'Envoyer le signalement';

  @override
  String get signalementAnonyme =>
      'La personne signalée ne saura pas que c\'est toi.';

  @override
  String get signalementEnvoye => 'Merci. Notre équipe va examiner ce contenu.';

  @override
  String get signalementDejaFait =>
      'Tu as déjà signalé ce contenu : il est en cours d\'examen.';

  @override
  String get signalementPropreContenu =>
      'Tu ne peux pas signaler ton propre contenu.';

  @override
  String get signalementsTitre => 'Mes signalements';

  @override
  String get signalementsVide => 'Aucun signalement';

  @override
  String get signalementOuvert => 'Reçu';

  @override
  String get signalementEnCours => 'En examen';

  @override
  String get signalementTraite => 'Traité';

  @override
  String get signalementRejete => 'Sans suite';

  @override
  String get ciblePublication => 'Publication';

  @override
  String get cibleCommentaire => 'Commentaire';

  @override
  String get cibleProduit => 'Produit';

  @override
  String get cibleBoutique => 'Boutique';

  @override
  String get cibleMessage => 'Message';

  @override
  String get bloquer => 'Bloquer';

  @override
  String get debloquer => 'Débloquer';

  @override
  String bloquerTitre(String nom) {
    return 'Bloquer $nom ?';
  }

  @override
  String get bloquerTexte =>
      'Vous ne pourrez plus vous écrire, et cette personne ne pourra plus commenter tes publications ni te suivre. Tu pourras la débloquer depuis ton profil.';

  @override
  String bloqueConfirme(String nom) {
    return '$nom est bloqué.';
  }

  @override
  String get bloquesTitre => 'Utilisateurs bloqués';

  @override
  String get bloquesVide => 'Personne n\'est bloqué';

  @override
  String get bloquesVideTexte =>
      'Tu peux bloquer quelqu\'un depuis une conversation ou une page boutique.';

  @override
  String bloqueLe(String date) {
    return 'Bloqué le $date';
  }

  @override
  String get notificationsTitre => 'Notifications';

  @override
  String notificationsNonLues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notifications non lues',
      one: '1 notification non lue',
    );
    return '$_temp0';
  }

  @override
  String get notificationsToutLire => 'Tout marquer comme lu';

  @override
  String get notificationsPreferences => 'Préférences de notification';

  @override
  String get notificationsVide => 'Aucune notification';

  @override
  String get notificationNonLue => 'Non lue';

  @override
  String get preferenceMessages => 'Messages';

  @override
  String get preferenceSocial => 'J\'aime, commentaires, abonnés';

  @override
  String get preferencePromotions => 'Promotions';

  @override
  String get preferencesExplication =>
      'Choisis les notifications envoyées sur ton téléphone. Elles restent toutes visibles dans l\'application. Les commandes, paiements et alertes de sécurité sont toujours envoyés.';

  @override
  String get favorisTitre => 'Mes favoris';

  @override
  String get favorisProduitsVide => 'Aucun produit en favori';

  @override
  String get favorisPublicationsVide => 'Aucune publication enregistrée';

  @override
  String get favoriPlusEnVente => 'plus en vente';

  @override
  String get profilPhoto => 'Photo de profil';

  @override
  String get profilChangerPhoto => 'Changer la photo';

  @override
  String get profilRetirerPhoto => 'Retirer la photo';

  @override
  String get profilModifier => 'Modifier le profil';

  @override
  String get profilSansPseudo => 'Pas encore de pseudo';

  @override
  String get profilEmail => 'Adresse email';

  @override
  String get profilEmailAbsent => 'Aucune adresse email';

  @override
  String profilEmailAConfirmer(String email) {
    return '$email · à confirmer';
  }

  @override
  String get profilSectionAchats => 'ACHATS';

  @override
  String get profilSectionSocial => 'SUIVIS ET FAVORIS';

  @override
  String get profilSectionCompte => 'COMPTE';

  @override
  String get profilSectionVendeur => 'VENDRE SUR DROPP';

  @override
  String get profilEspaceVendeur => 'Espace vendeur';

  @override
  String get profilDevenirVendeur => 'Devenir vendeur';

  @override
  String get deconnexion => 'Se déconnecter';

  @override
  String get deconnexionTitre => 'Se déconnecter de cet appareil ?';

  @override
  String get champPseudo => 'Pseudo (@)';

  @override
  String get pseudoDisponible => 'Ce pseudo est disponible.';

  @override
  String get pseudoPris => 'Ce pseudo est déjà pris.';

  @override
  String get pseudoReserve => 'Ce pseudo est réservé. Choisis-en un autre.';

  @override
  String get pseudoFormat =>
      '3 à 30 caractères : lettres minuscules, chiffres, « _ » ou « . ».';

  @override
  String get securiteTitre => 'Sécurité';

  @override
  String get securiteIdentifiants => 'IDENTIFIANTS';

  @override
  String get securiteAppareils => 'APPAREILS CONNECTÉS';

  @override
  String get securiteCompte => 'COMPTE';

  @override
  String get motDePasseChanger => 'Changer le mot de passe';

  @override
  String get motDePasseChangerTexte =>
      'Tes autres appareils seront déconnectés.';

  @override
  String get champMotDePasseActuel => 'Mot de passe actuel';

  @override
  String get motDePasseChange => 'Mot de passe changé.';

  @override
  String get erreurMotDePasseActuel => 'Mot de passe actuel incorrect.';

  @override
  String get erreurMotDePasseRefuse =>
      'Ce mot de passe n\'est pas accepté : il doit être différent de l\'actuel et plus solide.';

  @override
  String get telephoneChanger => 'Changer de numéro';

  @override
  String get telephoneChangerTexte =>
      'Un code sera envoyé par SMS au nouveau numéro.';

  @override
  String get telephoneDejaUtilise =>
      'Ce numéro est déjà utilisé par un autre compte.';

  @override
  String get telephoneChange => 'Numéro de téléphone changé.';

  @override
  String get appareilInconnu => 'Appareil';

  @override
  String get appareilActuel => 'Cet appareil';

  @override
  String appareilDerniereUtilisation(String quand) {
    return 'Dernière activité : $quand';
  }

  @override
  String get deconnecterPartout => 'Déconnecter tous les appareils';

  @override
  String get deconnecterPartoutTitre => 'Déconnecter tous les appareils ?';

  @override
  String get deconnecterPartoutTexte =>
      'Y compris celui-ci : il faudra te reconnecter partout.';

  @override
  String get compteSupprimer => 'Supprimer mon compte';

  @override
  String get compteSupprimerTitre => 'Supprimer ton compte ?';

  @override
  String get compteSupprimerTexte =>
      'Ton profil, tes favoris, tes messages et ta boutique éventuelle seront supprimés. C\'est définitif. Saisis ton mot de passe pour confirmer.';

  @override
  String get compteSupprimerConfirmer => 'Supprimer définitivement';

  @override
  String get compteSupprime => 'Ton compte a été supprimé.';

  @override
  String get compteCommandesEnCours =>
      'Des commandes sont encore en cours : attends leur livraison ou annule-les avant de supprimer ton compte.';

  @override
  String get bienvenue1Titre => 'Suis les boutiques que tu aimes';

  @override
  String get bienvenue1Texte =>
      'Découvre leurs nouveautés en vidéo, discute avec le vendeur et achète en Mobile Money.';

  @override
  String get bienvenue2Titre => 'Discute avec le vendeur';

  @override
  String get bienvenue2Texte =>
      'Pose tes questions, demande une taille ou une couleur avant de commander, directement dans l\'app.';

  @override
  String get bienvenue3Titre => 'Paie en Mobile Money, en confiance';

  @override
  String get bienvenue3Texte =>
      'MTN MoMo ou Orange Money. Ton argent est bloqué jusqu\'à la réception du colis.';

  @override
  String bienvenuePage(int numero, int total) {
    return 'Page $numero sur $total';
  }

  @override
  String get vendeurTitre => 'Devenir vendeur';

  @override
  String get vendeurIntro =>
      'Vends tes produits aux clients de DROPP. Nous vérifions ton identité pour protéger les acheteurs.';

  @override
  String get vendeurPrerequisTitre => 'Ce qu\'il te faut';

  @override
  String get vendeurPrerequisTelephone => 'Un téléphone vérifié';

  @override
  String get vendeurPrerequisCni => 'Ta carte nationale d\'identité (CNI)';

  @override
  String get vendeurPrerequisSelfie => 'Un selfie de vérification';

  @override
  String get vendeurDelai =>
      'Validation par l\'équipe DROPP : prévois 24 à 48 h.';

  @override
  String get vendeurCommencer => 'Commencer';

  @override
  String get vendeurSuite => 'Prochaine étape : l\'envoi de tes documents.';

  @override
  String get vendeurSuspendu =>
      'Ton compte vendeur est suspendu. Contacte le support DROPP.';

  @override
  String get kycIntro =>
      'Envoie ta carte d\'identité (recto et verso) et un selfie. Ces documents ne servent qu\'à vérifier ton identité.';

  @override
  String get kycTitreDocuments => 'Tes documents';

  @override
  String get kycCniRecto => 'Carte d\'identité · recto';

  @override
  String get kycCniVerso => 'Carte d\'identité · verso';

  @override
  String get kycSelfie => 'Selfie de vérification';

  @override
  String get kycAideCni =>
      'Pose ta carte à plat, bien éclairée, sans reflet. Les quatre coins doivent être visibles.';

  @override
  String get kycAideSelfie =>
      'Ton visage de face, bien éclairé, sans lunettes ni casquette.';

  @override
  String get kycPrendrePhoto => 'Prendre la photo';

  @override
  String get kycReprendrePhoto => 'Reprendre';

  @override
  String get kycGalerie => 'Choisir dans la galerie';

  @override
  String get kycEnvoye => 'Envoyé';

  @override
  String get kycRefuse => 'Refusé, à refaire';

  @override
  String get kycEnvoiEnCours => 'Envoi en cours…';

  @override
  String get kycPhotoTropLourde =>
      'Photo trop lourde (10 Mo maximum). Reprends-la.';

  @override
  String get kycCameraIndisponible =>
      'Impossible d\'ouvrir l\'appareil photo. Vérifie les autorisations de l\'app.';

  @override
  String get kycFormatNonSupporte =>
      'Format non accepté. Utilise une photo JPEG, PNG ou WebP.';

  @override
  String kycDossierRefuse(String motif) {
    return 'Ton dossier a été refusé : $motif';
  }

  @override
  String get kycDossierRefuseSansMotif =>
      'Ton dossier a été refusé. Reprends tes documents.';

  @override
  String get kycEnVerificationTitre => 'Vérification en cours';

  @override
  String get kycEnVerificationTexte =>
      'Nous vérifions ton identité pour protéger les acheteurs. Prévois 24 à 48 h.';

  @override
  String get kycEtapeTelephone => 'Téléphone vérifié';

  @override
  String get kycEtapeCni => 'Pièce d\'identité (CNI) envoyée';

  @override
  String get kycEtapeSelfie => 'Selfie de vérification';

  @override
  String get kycEtapeValidation => 'Validation par l\'équipe DROPP';

  @override
  String get kycActualiser => 'Actualiser';

  @override
  String get kycRetourProfil => 'Retour au profil';

  @override
  String etapeSur(int etape, int total) {
    return 'Étape $etape sur $total';
  }

  @override
  String get kycCniTitre => 'Ta carte d\'identité';

  @override
  String get kycCniExplication =>
      'Importe le recto, puis le verso. Vérifie que la photo est bien nette avant de continuer.';

  @override
  String get kycApercuRecto => 'Aperçu du recto de la carte d\'identité';

  @override
  String get kycApercuVerso => 'Aperçu du verso de la carte d\'identité';

  @override
  String get kycApercuAbsent =>
      'Document envoyé. L\'aperçu n\'est pas disponible sur cet appareil.';

  @override
  String get kycStatutAImporter => 'À importer';

  @override
  String get kycStatutAVerifier => 'À vérifier';

  @override
  String get kycUtiliserPhoto => 'Utiliser cette photo';

  @override
  String get kycRemplacerPhoto => 'Remplacer';

  @override
  String get kycVersoApresRecto => 'Importe d\'abord le recto.';

  @override
  String get kycContinuer => 'Continuer';

  @override
  String get kycRetour => 'Retour';

  @override
  String get kycAgrandir => 'Toucher pour agrandir';

  @override
  String get kycFermer => 'Fermer';

  @override
  String get kycCommencer => 'Commencer la vérification';

  @override
  String get kycReprendre => 'Reprendre ma vérification';

  @override
  String get kycTonParcours => 'Ton parcours';

  @override
  String get kycEtapeCniTitre => 'Carte d\'identité';

  @override
  String get kycEtapeInfosTitre => 'Informations de la carte';

  @override
  String get kycEtapeSelfieTitre => 'Selfie de vérification';

  @override
  String get kycEtapeRecapTitre => 'Récapitulatif et envoi';

  @override
  String get kycEtapeTerminee => 'Terminé · toucher pour modifier';

  @override
  String get kycEtapeAFaire => 'À faire';

  @override
  String get kycEtapeVerrouillee => 'Disponible après l\'étape précédente';

  @override
  String get kycInfosTitre => 'Informations de ta carte';

  @override
  String get kycInfosExplication =>
      'Vérifie que ces informations correspondent exactement à ta carte d\'identité.';

  @override
  String get kycAutoTitre => 'Remplir automatiquement';

  @override
  String get kycAutoExplication =>
      'Nous pouvons lire les informations visibles sur ta carte d\'identité pour préremplir ce formulaire. Vérifie chaque information et corrige les erreurs avant de continuer.';

  @override
  String get kycLectureEnCours => 'Lecture de ta carte en cours…';

  @override
  String get kycLectureEchec =>
      'Nous n\'avons pas réussi à lire ta carte. Remplis les informations à la main.';

  @override
  String get kycLectureIntrouvable =>
      'Nous ne trouvons pas ta carte. Reviens à l\'étape précédente et importe-la de nouveau.';

  @override
  String get kycLectureLente =>
      'La lecture prend trop de temps. Réessaie ou remplis les informations à la main.';

  @override
  String get kycLectureIncertaine =>
      'Certaines informations sont difficiles à lire. Vérifie-les avec attention.';

  @override
  String get kycOuMain => 'ou remplis à la main';

  @override
  String get kycChampNom => 'Nom (sur la carte)';

  @override
  String get kycChampPrenom => 'Prénom(s) (sur la carte)';

  @override
  String get kycChampNumero => 'Numéro de la carte';

  @override
  String get kycChampNaissance => 'Date de naissance';

  @override
  String get kycChampLieu => 'Lieu de naissance';

  @override
  String get kycChampDelivrance => 'Date de délivrance';

  @override
  String get kycChampExpiration => 'Date d\'expiration';

  @override
  String get kycFormatDate => 'JJ/MM/AAAA';

  @override
  String get kycChoisirDate => 'Choisir une date';

  @override
  String get kycLuSurCarte => 'Lu sur ta carte : vérifie';

  @override
  String get kycChampAComplete => 'Non lu : à compléter';

  @override
  String get kycCarteExpiree =>
      'Cette carte semble expirée. Elle risque d\'être refusée.';

  @override
  String get kycInfosConformes =>
      'Ces informations correspondent à ma carte d\'identité.';

  @override
  String get kycInfosConfirmer => 'Confirmer et continuer';

  @override
  String get kycInfosRefusees =>
      'Certaines informations n\'ont pas été acceptées. Vérifie-les.';

  @override
  String get kycRemplacerSaisieTitre => 'Remplacer ta saisie ?';

  @override
  String get kycRemplacerSaisieTexte =>
      'Les informations déjà saisies seront remplacées par celles lues sur ta carte.';

  @override
  String get kycRemplacer => 'Remplacer';

  @override
  String get erreurNumeroCni => '6 à 20 lettres ou chiffres';

  @override
  String get erreurDateInvalide => 'Date invalide (JJ/MM/AAAA)';

  @override
  String get erreurDateNaissance => 'Date de naissance impossible';

  @override
  String get erreurDateFuture => 'La date ne peut pas être dans le futur';

  @override
  String get erreurExpirationAvantDelivrance =>
      'L\'expiration doit venir après la délivrance';

  @override
  String get erreurCarteExpiree => 'Cette carte est expirée';

  @override
  String get erreurNaissanceIncoherente =>
      'La naissance doit précéder la délivrance';

  @override
  String get kycServeurCarteExpiree =>
      'Ta carte d\'identité est expirée. Utilise une carte en cours de validité.';

  @override
  String get kycServeurDatesIncoherentes =>
      'Les dates de ta carte sont incohérentes. Vérifie la délivrance et l\'expiration.';

  @override
  String get kycServeurNaissanceIncoherente =>
      'Ta date de naissance semble incohérente. Vérifie-la.';

  @override
  String kycServeurAgeMinimum(int age) {
    return 'Tu dois avoir au moins $age ans pour vendre sur DROPP.';
  }

  @override
  String get kycSelfieTitre => 'Ton selfie';

  @override
  String get kycSelfieExplication =>
      'Cette photo sert à vérifier que tu es bien le titulaire de la carte d\'identité.';

  @override
  String get kycConsignesTitre => 'Avant de commencer';

  @override
  String get kycConsigne1 =>
      'Place-toi dans un endroit bien éclairé, la lumière devant toi.';

  @override
  String get kycConsigne2 => 'Regarde l\'objectif.';

  @override
  String get kycConsigne3 =>
      'Garde ton visage entièrement visible et bien centré.';

  @override
  String get kycConsigne4 => 'Retire tes lunettes, ta casquette ou ton masque.';

  @override
  String get kycConsigne5 => 'Évite les photos floues et le contre-jour.';

  @override
  String get kycPrendreSelfie => 'Prendre mon selfie';

  @override
  String get kycApercuSelfie => 'Aperçu de ton selfie';

  @override
  String get kycCameraGuide => 'Place ton visage dans l\'ovale';

  @override
  String get kycCameraRefusee =>
      'L\'accès à la caméra est refusé. Autorise-le dans les réglages de ton téléphone (Applications, DROPP, Autorisations), puis reviens ici.';

  @override
  String get kycCameraAvantIndisponible =>
      'Nous ne trouvons pas de caméra avant sur ce téléphone. Le selfie est nécessaire pour vérifier ton identité.';

  @override
  String get kycCameraErreur => 'Impossible d\'ouvrir la caméra. Réessaie.';

  @override
  String get kycRecapTitre => 'Récapitulatif';

  @override
  String get kycRecapExplication =>
      'Vérifie ton dossier. Tu peux modifier chaque élément avant de l\'envoyer.';

  @override
  String get kycRecapInfosTitre => 'Informations de la carte';

  @override
  String get kycRecapDocumentsTitre => 'Documents';

  @override
  String get kycModifier => 'Modifier';

  @override
  String get kycAfficher => 'Afficher';

  @override
  String get kycMasquer => 'Masquer';

  @override
  String get kycDonneeNonRenseignee => 'Non renseigné';

  @override
  String get kycConsentement =>
      'J\'accepte que ma pièce d\'identité et mon selfie soient traités pour vérifier mon identité, y compris par une comparaison faciale réalisée par un prestataire externe.';

  @override
  String get kycSoumettreExplication =>
      'En soumettant ton dossier, tu le transmets à l\'équipe DROPP pour vérification. Tant qu\'il est en cours d\'examen, tu ne peux plus le modifier.';

  @override
  String get kycSoumettre => 'Soumettre mon dossier';

  @override
  String get kycSoumisSucces =>
      'Ton dossier a bien été transmis. Nous t\'informerons dès que sa vérification sera terminée.';

  @override
  String get kycSoumettreIncomplet =>
      'Complète les étapes suivantes avant d\'envoyer ton dossier.';

  @override
  String get kycPhotoEnAttente =>
      'Une photo n\'a pas encore été envoyée. Termine l\'étape correspondante.';

  @override
  String get kycSoumissionRefusee =>
      'Ton dossier n\'a pas pu être envoyé. Vérifie chaque étape, puis réessaie.';

  @override
  String get kycSoumissionEnCours =>
      'Une soumission est déjà en cours. Patiente un instant.';

  @override
  String get kycErrProfilIntrouvable =>
      'Ton profil vendeur est introuvable. Reviens à l\'écran « Devenir vendeur » pour le créer.';

  @override
  String get kycErrOcrIndisponible =>
      'La lecture automatique de la carte est indisponible pour le moment. Remplis les informations à la main.';

  @override
  String get kycErrDossierIntrouvable =>
      'Aucun dossier de vérification n\'a été trouvé. Commence la vérification pour en créer un.';

  @override
  String get kycErrDossierNonModifiable =>
      'Ton dossier ne peut pas être modifié dans son état actuel.';

  @override
  String get kycErrDejaVerifie => 'Ton identité est déjà vérifiée.';

  @override
  String get kycErrEnCoursDeRevue =>
      'Ton dossier est en cours de vérification. Tu ne peux pas le modifier pour le moment.';

  @override
  String get kycErrDejaSoumis => 'Ton dossier a déjà été envoyé.';

  @override
  String get kycErrCniRectoManquant =>
      'Importe d\'abord le recto de ta carte d\'identité.';

  @override
  String get kycErrNumeroCniInvalide =>
      'Le numéro de ta carte n\'est pas valide. Vérifie-le.';

  @override
  String get kycErrNaissanceInvalide =>
      'Ta date de naissance n\'est pas valide. Vérifie-la.';

  @override
  String get kycErrDelivranceInvalide =>
      'La date de délivrance n\'est pas valide. Vérifie-la.';

  @override
  String get kycErrExpirationInvalide =>
      'La date d\'expiration n\'est pas valide. Vérifie-la.';

  @override
  String get kycErrAgeMinimum =>
      'Tu n\'as pas l\'âge minimum requis pour vendre sur DROPP.';

  @override
  String get kycErrDonneesIncompletes =>
      'Certaines informations de ta carte sont manquantes. Complète tous les champs.';

  @override
  String get kycErrDocumentsManquants =>
      'Il manque des documents. Importe ta carte (recto et verso) et ton selfie.';

  @override
  String get kycErrConsentementRequis =>
      'Tu dois accepter le traitement de tes documents pour envoyer ton dossier.';

  @override
  String get erreurNomTropCourt => '3 caractères minimum.';

  @override
  String get erreurDescriptionTropCourte =>
      '10 caractères minimum : décris ton produit.';

  @override
  String get erreurMontantInvalide => 'Montant invalide.';

  @override
  String get vendeurEspaceTitre => 'Espace vendeur';

  @override
  String get vendeurPublierTitre => 'Publier sur DROPP';

  @override
  String get vendeurPublierProduit => 'Un produit';

  @override
  String get vendeurPublierProduitTexte =>
      'Photos, prix et stock : il apparaît dans le Marché.';

  @override
  String get vendeurPublierPublication => 'Une publication';

  @override
  String get vendeurPublierPublicationTexte =>
      'Photo, vidéo ou carrousel dans le fil, avec tes produits.';

  @override
  String get vendeurPublierStory => 'Une story';

  @override
  String get vendeurPublierStoryTexte =>
      'Photo ou vidéo de 15 s, visible 24 h.';

  @override
  String get vendeurMesProduits => 'Mes produits';

  @override
  String get vendeurVoirMaBoutique => 'Voir ma boutique';

  @override
  String vendeurNombreEnVente(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits en vente',
      one: '1 produit en vente',
      zero: 'Aucun produit en vente',
    );
    return '$_temp0';
  }

  @override
  String vendeurNombreRuptures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en rupture',
      one: '1 en rupture',
    );
    return '$_temp0';
  }

  @override
  String get vendeurAjouterProduit => 'Ajouter un produit';

  @override
  String get vendeurMedias => 'Photos et vidéos';

  @override
  String get vendeurMediasAide =>
      '10 au plus. La première photo sert de couverture.';

  @override
  String get vendeurAjouterMedia => 'Ajouter une photo ou une vidéo';

  @override
  String get vendeurRetirerMedia => 'Retirer';

  @override
  String get vendeurCouverture => 'Couverture';

  @override
  String vendeurVideoTropLongue(int secondes) {
    return 'Vidéo trop longue : $secondes secondes au plus.';
  }

  @override
  String get vendeurInformations => 'Informations';

  @override
  String get vendeurNomProduit => 'Nom du produit';

  @override
  String get vendeurDescription => 'Description';

  @override
  String get vendeurDescriptionAide =>
      'Matière, état, dimensions, conseils d\'entretien…';

  @override
  String get vendeurCategorie => 'Catégorie';

  @override
  String get vendeurChoisirCategorie => 'Choisir une catégorie';

  @override
  String get vendeurCategoriesChargement => 'Chargement des catégories…';

  @override
  String get vendeurPrix => 'Prix';

  @override
  String get vendeurStockEtVariantes => 'Stock et variantes';

  @override
  String get vendeurAvecVariantes => 'Plusieurs tailles ou couleurs';

  @override
  String get vendeurAvecVariantesAide =>
      'Un stock (et un prix si besoin) par variante.';

  @override
  String get vendeurStock => 'Stock';

  @override
  String get vendeurTaille => 'Taille';

  @override
  String get vendeurTailleExemple => 'M, 42…';

  @override
  String get vendeurCouleur => 'Couleur';

  @override
  String get vendeurCouleurExemple => 'Rouge…';

  @override
  String get vendeurPrixVariante => 'Prix (FCFA)';

  @override
  String get vendeurPrixDeBase => 'Prix de base';

  @override
  String get vendeurAjouterVariante => 'Ajouter une variante';

  @override
  String get vendeurVarianteStandard => 'Standard';

  @override
  String vendeurVarianteNumero(int numero) {
    return 'Variante $numero';
  }

  @override
  String get vendeurPublierLeProduit => 'Publier le produit';

  @override
  String get vendeurProduitImageRequise =>
      'Ajoute au moins une photo : elle sert de couverture dans le Marché.';

  @override
  String get vendeurEtapeProduit => 'Création du produit…';

  @override
  String vendeurEtapeVariantes(int n, int total) {
    return 'Variantes $n/$total…';
  }

  @override
  String vendeurEtapeMedias(int n, int total) {
    return 'Envoi des médias $n/$total…';
  }

  @override
  String get vendeurReprendreEnvoi =>
      'Le produit est enregistré : touche « Réessayer » pour terminer l\'envoi.';

  @override
  String get vendeurProduitPublie => 'Produit enregistré.';

  @override
  String get vendeurAucunProduit => 'Aucun produit ici';

  @override
  String get vendeurAucunProduitTexte =>
      'Ajoute ton premier produit pour qu\'il apparaisse dans le Marché.';

  @override
  String get vendeurFiltreEnVente => 'En vente';

  @override
  String get vendeurFiltreBrouillons => 'Brouillons';

  @override
  String get vendeurFiltreArchives => 'Archivés';

  @override
  String get vendeurStatutPublie => 'En vente';

  @override
  String get vendeurStatutBrouillon => 'Brouillon';

  @override
  String get vendeurStatutEnTraitement => 'En traitement';

  @override
  String get vendeurStatutRejete => 'Refusé par la modération';

  @override
  String get vendeurStatutArchive => 'Archivé';

  @override
  String get vendeurRupture => 'Rupture de stock';

  @override
  String vendeurEnStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en stock',
      one: '1 en stock',
    );
    return '$_temp0';
  }

  @override
  String get vendeurMonProduit => 'Mon produit';

  @override
  String get vendeurVoirCommeClient => 'Voir comme un client';

  @override
  String get vendeurBrouillonAide =>
      'Ce produit n\'est pas encore en vente : il lui faut une description, un prix et au moins une photo.';

  @override
  String get vendeurModifierStock => 'Modifier le stock';

  @override
  String get vendeurAjouterUn => 'Ajouter 1';

  @override
  String get vendeurRetirerUn => 'Retirer 1';

  @override
  String get vendeurRaisonAjustement => 'Ajustement manuel depuis l\'app';

  @override
  String get vendeurStockMisAJour => 'Stock mis à jour.';

  @override
  String get vendeurArchiver => 'Retirer de la vente';

  @override
  String get vendeurArchiverAide =>
      'Le produit disparaît du Marché. Tu pourras le remettre en vente.';

  @override
  String get vendeurRestaurer => 'Remettre en vente';

  @override
  String get vendeurRestaurerAide =>
      'Le produit revient dans le Marché s\'il est complet.';

  @override
  String get vendeurProduitArchive => 'Produit retiré de la vente.';

  @override
  String get vendeurProduitRestaure => 'Produit remis en vente.';

  @override
  String get vendeurSupprimerProduitTitre => 'Supprimer ce produit ?';

  @override
  String get vendeurSupprimerProduitTexte =>
      'Il sera retiré de ta boutique et de tes publications.';

  @override
  String get vendeurProduitSupprime => 'Produit supprimé.';

  @override
  String get vendeurNouvellePublication => 'Nouvelle publication';

  @override
  String get vendeurPublicationMediasAide =>
      'Une photo, une vidéo ou un carrousel de 2 à 10 médias. Le premier sert de couverture.';

  @override
  String get vendeurPublicationMediaRequis =>
      'Ajoute au moins une photo ou une vidéo.';

  @override
  String get vendeurLegende => 'Légende';

  @override
  String get vendeurLegendeAide =>
      'Raconte ton produit, donne un prix, une promo…';

  @override
  String get vendeurVisibilite => 'Visible par';

  @override
  String get vendeurVisibilitePublic => 'Tout le monde';

  @override
  String get vendeurVisibiliteAbonnes => 'Mes abonnés';

  @override
  String vendeurProduitsLies(int nombre, int max) {
    return 'Produits liés ($nombre/$max)';
  }

  @override
  String get vendeurLierProduits => 'Choisir';

  @override
  String get vendeurRetirerProduit => 'Retirer ce produit';

  @override
  String get vendeurValider => 'Valider';

  @override
  String get vendeurPublier => 'Publier';

  @override
  String get vendeurPublicationEnLigne => 'Publication en ligne.';

  @override
  String get vendeurNouvelleStory => 'Nouvelle story';

  @override
  String get vendeurStoryChoisir =>
      'Touche pour choisir une photo ou une vidéo';

  @override
  String get vendeurStoryChanger => 'Changer';

  @override
  String vendeurStoryAide(int secondes) {
    return 'Visible 24 h. Vidéo de $secondes secondes au plus.';
  }

  @override
  String get vendeurPublierStoryBouton => 'Publier la story';

  @override
  String get vendeurStoryEnLigne => 'Story en ligne pour 24 h.';

  @override
  String get creneauMatin => 'Matin · 8 h – 12 h';

  @override
  String get creneauApresMidi => 'Après-midi · 12 h – 16 h';

  @override
  String get creneauSoir => 'Soir · 16 h – 20 h';

  @override
  String get moyenMtn => 'MTN Mobile Money';

  @override
  String get moyenOrange => 'Orange Money';

  @override
  String panierFraisBoutique(String prix) {
    return 'Livraison $prix';
  }

  @override
  String get panierLivraisonSelonQuartier => 'Selon ton quartier';

  @override
  String get finaliserTitre => 'Finaliser la commande';

  @override
  String get finaliserLivraison => 'Livraison';

  @override
  String get finaliserQuartier => 'Quartier';

  @override
  String get finaliserChoisirQuartier => 'Choisis ton quartier';

  @override
  String get finaliserLieu => 'Lieu de livraison';

  @override
  String get finaliserLieuExemple => 'Ex. : Carrefour Agip, immeuble bleu';

  @override
  String get finaliserIndications => 'Indications pour le livreur (facultatif)';

  @override
  String get finaliserIndicationsExemple =>
      'Ex. : appeler en arrivant, 2e étage';

  @override
  String get finaliserCreneau => 'Créneau de livraison';

  @override
  String get finaliserPaiement => 'Paiement';

  @override
  String get finaliserChoisirMoyen =>
      'Choisis MTN ou Orange et indique un numéro valide.';

  @override
  String get finaliserNumero => 'Numéro Mobile Money';

  @override
  String get finaliserNumeroAide =>
      'La demande de paiement arrive sur ce numéro.';

  @override
  String get finaliserRecapitulatif => 'Récapitulatif';

  @override
  String finaliserBoutique(String boutique, int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre articles',
      one: '1 article',
    );
    return '$boutique · $_temp0';
  }

  @override
  String get finaliserLivraisonBoutique => 'Livraison';

  @override
  String get finaliserCalcul => 'Calcul des frais…';

  @override
  String get finaliserChoisirQuartierPourFrais =>
      'Choisis ton quartier pour voir les frais de livraison.';

  @override
  String finaliserDelai(int minutes) {
    return 'Les articles sont réservés $minutes minutes, le temps du paiement. L\'argent est gardé par DROPP jusqu\'à la livraison.';
  }

  @override
  String get finaliserPayer => 'Payer';

  @override
  String finaliserPayerMontant(String prix) {
    return 'Payer $prix';
  }

  @override
  String get validationTitre => 'Validation du paiement';

  @override
  String get validationAttenteTitre => 'Valide le paiement sur ton téléphone';

  @override
  String validationAttenteTexte(String numero) {
    return 'Une demande a été envoyée au $numero. Saisis ton code secret pour confirmer.';
  }

  @override
  String get validationAttenteTexteSansNumero =>
      'Une demande a été envoyée sur ton téléphone. Saisis ton code secret pour confirmer.';

  @override
  String get validationEchecTitre => 'Paiement non abouti';

  @override
  String get validationEchecTexte =>
      'Le paiement a été refusé ou annulé. Tes articles restent réservés : réessaie ou change de numéro.';

  @override
  String get validationExpireeTitre => 'Délai de paiement dépassé';

  @override
  String get validationExpireeTexte =>
      'La commande a été annulée et les articles remis en vente. Aucun argent n\'a été prélevé.';

  @override
  String get validationOuvrirPage => 'Ouvrir la page de paiement';

  @override
  String validationAide(String code) {
    return 'Pas reçu la demande ? Compose $code puis valide le paiement en attente.';
  }

  @override
  String get validationCopierCode => 'Copier le code';

  @override
  String get validationChangerNumero => 'Changer de numéro';

  @override
  String get validationRelancer => 'Envoyer la demande';

  @override
  String get validationDejaTraitee =>
      'Cette commande n\'attend plus de paiement.';

  @override
  String get validationRetourPanier => 'Retour au panier';

  @override
  String get validationVoirCommande => 'Voir la commande';

  @override
  String get confirmeeTitre => 'Commande confirmée !';

  @override
  String get confirmeeTexte =>
      'Paiement reçu. Le vendeur prépare ta commande ; tu seras prévenu à chaque étape.';

  @override
  String confirmeeBoutiques(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre boutiques',
      one: '1 boutique',
    );
    return '$_temp0';
  }

  @override
  String get confirmeeSuivre => 'Suivre ma commande';

  @override
  String get confirmeeContinuer => 'Continuer mes achats';

  @override
  String get commandeAPayer =>
      'Tes articles sont réservés. Paie avant la fin du délai pour confirmer la commande.';

  @override
  String get commandePayerMaintenant => 'Payer maintenant';

  @override
  String commandeRefusee(String motif) {
    return 'Refusée par le vendeur : $motif. Tu es remboursé.';
  }

  @override
  String commandeDontLivraison(String prix) {
    return 'Dont livraison $prix';
  }

  @override
  String get ventesTitre => 'Commandes à traiter';

  @override
  String get ventesAConfirmer => 'À confirmer';

  @override
  String get ventesToutes => 'Toutes';

  @override
  String get ventesVideAConfirmer => 'Rien à confirmer';

  @override
  String get ventesVide => 'Aucune commande pour l\'instant';

  @override
  String get ventesVideTexte =>
      'Les commandes payées par tes clients apparaissent ici.';

  @override
  String get ventesClient => 'Client';

  @override
  String ventesArticles(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String ventesRestant(String duree) {
    return '$duree pour confirmer';
  }

  @override
  String get ventesDelaiDepasse => 'Délai de confirmation dépassé';

  @override
  String vendeurNombreAConfirmer(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre commandes à confirmer',
      one: '1 commande à confirmer',
    );
    return '$_temp0';
  }

  @override
  String get venteTitre => 'Commande';

  @override
  String venteAConfirmerAvant(String duree) {
    return 'Confirme ou refuse dans les $duree. Sans réponse, la commande est refusée et le client remboursé.';
  }

  @override
  String venteMotifRefus(String motif) {
    return 'Refusée : $motif';
  }

  @override
  String get venteCommission => 'Commission DROPP';

  @override
  String get venteNet => 'Tu reçois';

  @override
  String get venteSequestreTexte =>
      'L\'argent est gardé par DROPP et t\'est versé après la livraison.';

  @override
  String get venteConfirmer => 'Confirmer la commande';

  @override
  String get venteRefuser => 'Refuser';

  @override
  String get venteConfirmee => 'Commande confirmée. Prépare les articles.';

  @override
  String get venteRefusee => 'Commande refusée. Le client est remboursé.';

  @override
  String get venteDejaTraitee => 'Cette commande a déjà été traitée.';

  @override
  String get venteRefuserTitre => 'Refuser la commande ?';

  @override
  String get venteRefuserTexte =>
      'Le client sera remboursé. Indique-lui pourquoi.';

  @override
  String get venteMotif => 'Motif';

  @override
  String get refusMotifRupture => 'Article en rupture';

  @override
  String get refusMotifIndisponible => 'Je ne suis pas disponible';

  @override
  String get refusMotifZone => 'Quartier non desservi';

  @override
  String get argentTitre => 'Mon argent';

  @override
  String get argentEnSequestre => 'En attente';

  @override
  String get argentLibere => 'Disponible';

  @override
  String get argentExplication =>
      'L\'argent d\'une vente reste gardé par DROPP jusqu\'à la livraison, puis devient disponible. L\'équipe DROPP te le verse ensuite sur ton compte Mobile Money.';

  @override
  String argentCommission(String prix) {
    return 'Commission : $prix';
  }

  @override
  String argentRembourse(String prix) {
    return 'Remboursé : $prix';
  }

  @override
  String get argentMouvements => 'Derniers mouvements';

  @override
  String get argentVide => 'Pas encore de vente';

  @override
  String get argentVideTexte => 'Tes ventes payées apparaîtront ici.';

  @override
  String get argentStatutSequestre => 'En attente de livraison';

  @override
  String get argentStatutLibere => 'Disponible';

  @override
  String get argentStatutRembourse => 'Remboursée au client';

  @override
  String argentLiberationPrevue(String date) {
    return 'Disponible vers le $date';
  }

  @override
  String get livraisonAAttribuer => 'En attente d\'un livreur';

  @override
  String get livraisonAttribuee => 'Livreur attribué';

  @override
  String get livraisonEnCollecte => 'Collecte en cours';

  @override
  String get livraisonAuHub => 'Au hub DROPP';

  @override
  String get livraisonEnRemise => 'En cours de remise';

  @override
  String get livraisonLivree => 'Livrée';

  @override
  String get livraisonAnnulee => 'Livraison annulée';

  @override
  String get articleACollecter => 'En préparation';

  @override
  String get articleCollecte => 'Collecté';

  @override
  String get articleAuHub => 'Au hub';

  @override
  String get articleARemettre => 'En remise';

  @override
  String get articleRemis => 'Remis';

  @override
  String get profilSectionLivreur => 'Livraison';

  @override
  String get livreurEspaceTitre => 'Mes missions';

  @override
  String get livreurGainsTitre => 'Mes gains';

  @override
  String livreurGainsDuJour(String montant, int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre livraisons',
      one: '1 livraison',
      zero: 'aucune livraison',
    );
    return 'Aujourd\'hui : $montant · $_temp0';
  }

  @override
  String get livreurAucuneMission => 'Aucune mission pour l\'instant';

  @override
  String get livreurAucuneMissionTexte =>
      'Les missions attribuées par l\'équipe DROPP apparaissent ici. Tire vers le bas pour actualiser.';

  @override
  String get livreurLivreesAujourdhui => 'Livrées aujourd\'hui';

  @override
  String livreurBoutiques(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre boutiques',
      one: '1 boutique',
    );
    return '$_temp0';
  }

  @override
  String livreurColis(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre colis',
      one: '1 colis',
      zero: 'aucun colis',
    );
    return '$_temp0';
  }

  @override
  String livreurColisRestants(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre restants',
      one: '1 restant',
      zero: 'tout est remis',
    );
    return '$_temp0';
  }

  @override
  String get livreurTourneeTitre => 'Tournée';

  @override
  String get livreurEtapeCollecte => 'Collecte chez les boutiques';

  @override
  String get livreurEtapeHub => 'Dépôt au hub';

  @override
  String get livreurEtapeRemise => 'Remise au client';

  @override
  String get livreurScannerCollecte => 'Scanner à la collecte';

  @override
  String get livreurScannerHub => 'Scanner au hub';

  @override
  String get livreurScannerRemise => 'Scanner chez le client';

  @override
  String get livreurSaisirCode => 'Saisir le code du client';

  @override
  String get livreurAttenteVendeur =>
      'En attente de confirmation d\'une boutique';

  @override
  String get livreurVenteNonConfirmee =>
      'La boutique n\'a pas encore confirmé : rien à collecter pour l\'instant.';

  @override
  String get livreurAppeler => 'Appeler';

  @override
  String get livreurCodeTitre => 'Code de remise';

  @override
  String get livreurCodeTexte =>
      'Demande au client son code à 4 chiffres, affiché dans sa commande. 5 essais au plus.';

  @override
  String get livreurValiderRemise => 'Valider la remise';

  @override
  String get livreurCodeIncorrect =>
      'Code incorrect. Vérifie-le avec le client.';

  @override
  String get livreurRemiseBloquee =>
      'Remise impossible pour l\'instant (trop d\'essais ou colis manquant). Appelle le support DROPP.';

  @override
  String get livreurRemiseReussie => 'Commande livrée. Merci !';

  @override
  String get livreurLampe => 'Lampe';

  @override
  String livreurScanOk(String nom) {
    return '$nom : scanné';
  }

  @override
  String livreurScanDeja(String nom) {
    return '$nom : déjà scanné à cette étape';
  }

  @override
  String get livreurScanInconnu => 'Étiquette inconnue. Vérifie le code.';

  @override
  String get livreurScanAutreMission =>
      'Ce colis ne fait pas partie de tes missions.';

  @override
  String get livreurScanMauvaiseEtape =>
      'Ce colis ne peut pas être scanné à cette étape.';

  @override
  String livreurScanProgression(int faits, int total) {
    return '$faits sur $total colis scannés';
  }

  @override
  String get livreurScanTermine => 'Tous les colis sont scannés.';

  @override
  String get livreurSaisieManuelle => 'Saisir le code';

  @override
  String get livreurCodeEtiquette => 'Code de l\'étiquette';

  @override
  String get livreurValiderCode => 'Valider';

  @override
  String get livreurContinuer => 'Continuer';

  @override
  String get livreurTerminerScan => 'Terminer';

  @override
  String get livreurCameraIndisponible =>
      'Caméra indisponible. Autorise l\'accès à la caméra ou saisis le code imprimé sous le QR.';

  @override
  String get livreurGainsEnAttente => 'À verser';

  @override
  String get livreurGainsVerses => 'Déjà versé';

  @override
  String get livreurGainsExplication =>
      'Tu touches 75 % des frais de chaque livraison. L\'équipe DROPP verse tes gains sur ton Mobile Money.';

  @override
  String livreurLivraisons(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre livraisons',
      one: '1 livraison',
      zero: 'Aucune livraison',
    );
    return '$_temp0';
  }

  @override
  String get livreurGainVerse => 'versé';

  @override
  String get livreurGainEnAttente => 'à verser';

  @override
  String get suiviPreparation => 'Préparation';

  @override
  String get suiviCollecte => 'Collecte';

  @override
  String get suiviHub => 'Hub';

  @override
  String get suiviLivree => 'Livrée';

  @override
  String get suiviCodeTitre => 'Ton code de remise';

  @override
  String get suiviCodeTexte =>
      'Donne-le au livreur seulement quand tu as tous tes articles en main.';

  @override
  String suiviLivreur(String prenom) {
    return 'Livreur : $prenom';
  }

  @override
  String get problemeSignaler => 'Signaler un problème';

  @override
  String get problemeTitre => 'Signaler un problème';

  @override
  String get problemeArticleManquant => 'Article manquant';

  @override
  String get problemeArticleEndommage => 'Article endommagé';

  @override
  String get problemeNonConforme => 'Pas conforme à l\'annonce';

  @override
  String get problemeNonRecu => 'Commande non reçue';

  @override
  String get problemeAutre => 'Autre';

  @override
  String get problemeDescription => 'Décris le problème';

  @override
  String get problemeDescriptionAide =>
      '10 caractères au moins. Le support DROPP te contactera.';

  @override
  String get problemeArgentBloque =>
      'Le paiement de cette boutique reste bloqué le temps du traitement.';

  @override
  String get problemeEnvoyer => 'Envoyer';

  @override
  String get problemeEnvoye =>
      'Signalement envoyé. Le support te contacte rapidement.';

  @override
  String get problemeEnCours =>
      'Problème signalé : le support DROPP te contacte.';

  @override
  String get problemeImpossible =>
      'Signalement impossible : déjà en cours, ou délai dépassé. Contacte le support.';

  @override
  String get venteEtiquettesTitre => 'Étiquettes à coller';

  @override
  String get venteEtiquettesTexte =>
      'Colle chaque étiquette sur l\'article correspondant (imprimée, ou code recopié lisiblement). Le livreur la scanne à la collecte.';

  @override
  String get vendeurStoryLierProduit => 'Lier un produit (facultatif)';

  @override
  String get storyVoirProduit => 'Voir le produit';

  @override
  String get livreurEnService => 'En service';

  @override
  String get livreurHorsService => 'Hors service';

  @override
  String get livreurServiceAide =>
      'Active-le quand tu es prêt à recevoir des missions.';

  @override
  String argentVerse(String prix) {
    return 'Versé : $prix';
  }

  @override
  String get argentStatutVerse => 'Versé sur ton Mobile Money';
}
