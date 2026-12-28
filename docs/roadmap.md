# Roadmap DROPP — mise en ligne le 15 janvier 2027

Date : 20 décembre 2026 · Échéance : **tout déployé avant le 15 janvier 2027** · Référence : maquettes v4/v5 · Version tableur à partager : `docs/roadmap-dropp-v1.xlsx`

## 0. Le constat, sans détour

Il reste **18 jours ouvrés** (du lundi 21 décembre au vendredi 15 janvier, sans le 25 décembre ni le 1er janvier), dont 14 avant le gel du code. La roadmap complète (67 écrans, 12 pages admin, app livreur, paiement, séquestre, solde, parrainage…) représente environ **5 mois à 2 développeurs**. Elle ne tient pas en 3 semaines.

Le plan ci-dessous met donc en ligne le 15 janvier **une V1 complète sur le parcours essentiel** :

> un vendeur publie → un client achète chez plusieurs boutiques et paie en MTN MoMo ou Orange Money → un livreur collecte, passe au hub et remet un seul colis (3 scans, code de remise) → le vendeur est payé → l'équipe pilote tout depuis l'admin web.

Le reste des maquettes arrive par versions successives jusqu'à fin mars (§ 5).

**Équipe : 2 développeurs à plein temps pendant les fêtes.**
- **Dev A** : Flutter (vendeur, achat, livreur, suivi client).
- **Dev B** : API, worker et admin web.

**Paiement :** les clés MTN MoMo et Orange Money sont **déjà obtenues** via un agrégateur (un seul fournisseur pour les deux opérateurs). La base prévoit déjà `CAMPAY` et `MONETBIL` dans `FournisseurPaiement`. On code donc **un seul driver** pour cet agrégateur, plus le simulateur pour les tests.

---

## 1. Le contenu de la V1 (15 janvier)

### ✅ Déjà prêt
Auth (SMS, email, sessions), fil, stories, likes, commentaires, abonnements, favoris, catalogue, boutique, panier, messagerie temps réel, notifications push, signalements, blocage, adresses, profil, KYC vendeur (app et API).

### 🔨 À construire pour le 15 janvier

| Domaine | Inclus dans la V1 | Simplifié en V1 / repoussé |
|---|---|---|
| **Vendeur (Flutter)** | Créer un produit (médias, variantes, stock), une publication (produits liés), une story (photo ou vidéo 15 s) ; Mes produits ; Commande à traiter (confirmer/refuser) ; Mon argent (lecture) | Tableau de bord chiffré, horaires et mode vacances, épingle, « qui a vu ma story » → V1.1 |
| **Paiement** | MTN MoMo + Orange Money via l'agrégateur (clés déjà disponibles) : finaliser la commande (adresse, créneau, moyen de paiement), validation MoMo, webhook signé, annulation après 30 min ; driver `simulateur` pour les tests automatiques | Solde DROPP, recharge, retrait, PIN, paiement mixte → V1.2 |
| **Séquestre et versements** | Argent bloqué à la commande, libéré automatiquement 48 h après la remise sans litige, commission de 8 %, écritures comptables ; versements MoMo par l'API de transfert de l'agrégateur | Versements **déclenchés depuis l'admin** (un clic par lot) en V1, par prudence ; versement automatique à 20 h → V1.1 |
| **Livraison (API)** | Barème par boutique (1 000 + zone + articles), zones de Douala, 1 hub (Akwa), missions, étiquettes QR par article, 3 scans, code de remise à 4 chiffres, 75 % au livreur | Interurbain par agence → V1.2. Optimisation de tournée → plus tard. |
| **Livreur (Flutter)** | Rôle livreur : missions du jour, détail de la tournée (liste des arrêts), scan à la collecte, au hub et à la remise, saisie du code, gains (lecture) | Carte de tournée, retrait des gains depuis l'app → V1.1. KYC livreur : **validé à la main** par l'équipe en V1 (comptes créés depuis l'admin). |
| **Client (Flutter)** | Frais de livraison par boutique dans le panier ; suivi de commande avec l'état de chaque article ; code de remise affiché ; avis après livraison (déjà codés, débloqués) | Carte et position du livreur en direct → V1.1. Retours et litiges : **formulaire simple + traitement par le support** en V1, écrans complets en V1.1. |
| **Admin web** | Connexion admin ; KYC vendeurs ; modération ; utilisateurs (dont création de comptes livreurs) ; commandes (liste, détail, scans, attribution du livreur) ; versements (lots à envoyer, gelés) ; paramètres (barème, zones, commission) ; tableau de bord simple | Ventes, Visiteurs, Livraisons en direct, Litiges, Parrainage, Annonces → V1.1 à V1.3 |
| **Production** | Domaine, HTTPS, R2 public, Resend, SMS réel, Sentry, sauvegardes ; **mode OTP fixe, comptes de test et contenu de démo désactivés** | — |
| **Stores** | Android (Play Store) | iOS dès que la revue Apple passe (souvent après le 15) |

---

## 2. Planning semaine par semaine

### Semaine 1 — 21 au 24 décembre : fondations
| Dev A (Flutter) | Dev B (API + web) | Démarches (porteur du projet) |
|---|---|---|
| Écrans vendeur : publier (+), ajouter un produit, nouvelle publication | Driver de paiement (simulateur + agrégateur), avec les clés **de test** de l'agrégateur ; modèle et transitions de commande | Transmettre à Dev B les clés test et production, l'URL du webhook à déclarer chez l'agrégateur et sa documentation |
| Story vendeur, Mes produits | Modèle livraison : zones, hub, barème, missions, étiquettes QR | Domaine + DNS (api, medias, mail, admin) |
| | Squelette `apps/admin` (Next.js + `@dropp/contrats`), connexion admin | Compte **Google Play organisation** (voir § 4) |
| | CI réactivé, `tsbuildinfo` et `src/generated` sortis de Git | |

### Semaine 2 — 28 décembre au 5 janvier : achat et paiement
| Dev A | Dev B |
|---|---|
| Panier avec frais par boutique, Finaliser la commande, Validation MoMo, Commande confirmée, Mes commandes | Webhooks, idempotence, vérification de secours, expiration 30 min |
| Commande à traiter (vendeur), Mon argent | Séquestre, libération à 48 h (job worker), commission, écritures comptables |
| | Admin : KYC vendeurs, modération, utilisateurs |

**Jalon 5 janvier :** une commande de deux boutiques est payée **en environnement de test de l'agrégateur** (MTN et Orange), puis confirmée par chaque vendeur.

### Semaine 3 — 6 au 11 janvier : livraison et admin
| Dev A | Dev B |
|---|---|
| App livreur : missions, tournée (liste), 3 scans, code de remise, gains | API missions, scans, code de remise, gains livreur |
| Suivi client par article, code de remise, formulaire de problème | Admin : commandes + attribution du livreur, versements, paramètres, tableau de bord |
| **8 janvier : build Android en test fermé sur le Play Store** | Versements via l'API de transfert de l'agrégateur ; **bascule sur les clés de production** et premier paiement réel le 8 janvier |

**Gel du code le 11 janvier au soir.** Ensuite, plus aucune nouvelle fonctionnalité : seulement des corrections.

### Semaine 4 — 12 au 15 janvier : recette et mise en ligne
- **12–13 janvier : recette réelle** à Douala avec 3 vendeurs, 1 livreur et de vrais petits paiements (500 à 1 000 FCFA) MTN et Orange. Parcours complet : commande → collecte → hub → remise → libération → versement.
- 13 janvier : corrections bloquantes uniquement.
- **14 janvier : mise en production** (checklist `docs/mise-en-production.md`), soumission Play Store en production.
- **15 janvier : ouverture.** Une personne de l'équipe surveille Sentry, les paiements en échec et les versements toute la journée.

---

## 3. Clés et accès

| Accès | État / échéance | Si en retard |
|---|---|---|
| **Agrégateur MTN + Orange** : clés test et production | ✅ **Disponibles** | — |
| Agrégateur : **transferts sortants** (versements vendeurs et livreurs) activés sur le compte | À vérifier avant le 5 janvier | Versements faits à la main depuis le tableau de bord de l'agrégateur pendant les premiers jours |
| Agrégateur : URL du webhook déclarée + secret de signature | 31 décembre | Le paiement fonctionne seulement par vérification périodique (plus lent) |
| Agrégateur : solde du compte marchand approvisionné pour les versements | 12 janvier | Versements bloqués |
| Domaine + DNS | 24 décembre | Pas de HTTPS, donc pas d'app en release |
| Compte Google Play | 24 décembre | Distribution de l'APK par lien en attendant |
| Twilio production (ou SMS local) | 5 janvier | Inscriptions impossibles |
| Sentry | 5 janvier | Lancement « à l'aveugle » |

Les clés de paiement ne bloquent plus rien. Le chemin critique est désormais **le domaine, le compte Google Play et le SMS de production**.

Les clés se rangent uniquement dans les variables d'environnement de Render, jamais dans Git ni dans l'app mobile. L'app ne parle qu'à notre API.

---

## 4. Points d'attention

- **Google Play :** un compte développeur **personnel** récent doit faire **14 jours de test fermé avec au moins 12 testeurs** avant de pouvoir publier. C'est impossible d'ici au 15. Il faut un compte **organisation**, qui demande un numéro D-U-N-S : à lancer **cette semaine**. Sinon, distribution de l'APK en direct pour le pilote.
- **Apple :** la revue est imprévisible et demande un compte de démonstration. iOS suivra probablement quelques jours après Android.
- **Fêtes de fin d'année :** les opérateurs, les agences et les vendeurs répondent lentement. Fixer les rendez-vous de recette (12–13 janvier) **dès maintenant**.
- **Séquestre :** faire confirmer le montage par l'agrégateur (fonds gardés 48 h sur le compte marchand) ou par un juriste. Ça ne bloque pas le code, mais il faut le faire avant d'encaisser à grande échelle.
- **Discipline de périmètre :** toute demande nouvelle d'ici au 11 janvier va dans la V1.1. C'est la seule façon de tenir la date.

---

## 5. Après le 15 janvier

| Version | Date visée | Contenu |
|---|---|---|
| **V1.1** | fin janvier | Versements automatiques à 20 h, carte et position du livreur en direct, retours et litiges complets (écrans + arbitrage admin), tableau de bord vendeur, horaires et mode vacances, épingle, « qui a vu ma story », retrait des gains livreur, KYC livreur dans l'app, admin Livraisons et Litiges |
| **V1.2** | mi-février | Solde DROPP (recharge, retrait, paiement mixte), PIN et biométrie, parrainage complet (code, −10 %, gain de 10 %, fraude), codes promo, envois interurbains, admin Paiements détaillé et Parrainage |
| **V1.3** | début mars | Vente en gros et prix dégressif, ventes flash, alertes de prix sur les favoris, recherche avancée (historique, tendances), connexion Google, mode hors connexion, admin Ventes, Visiteurs et Annonces, certification boutique niveaux 2 et 3 |
| **V2** | fin mars et après | Recherche par photo, recommandations, Yaoundé et autres villes, site public `/p/<id>` |
