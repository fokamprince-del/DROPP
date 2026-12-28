# Recette V1 — Douala, 12 et 13 janvier

Objectif : faire passer de vraies commandes, payées avec de vrais
paiements, de bout en bout, avant l'ouverture du 15. On ne corrige que les
problèmes **bloquants** (le 13). Le reste va dans la liste d'après
lancement.

## Préparation (11 janvier, après le gel du code)

- API et worker déployés en production (`docs/mise-en-production.md`),
  avec `PAIEMENT_DRIVER=saspay` et la clé **live**.
- `AUTORISER_MODE_TEST_PRODUCTION=true` seulement si l'équipe a besoin de
  l'OTP fixe pendant la recette. Sinon, les SMS sont réels.
- Build release installé sur les téléphones (pas de build debug).
- Participants : **3 vendeurs** (boutiques réelles, KYC validé),
  **1 livreur** (ajouté depuis l'admin web) et 2 ou 3 clients
  avec MTN MoMo et Orange Money.
- Petits produits réels, à **500–1 000 FCFA**.

## Parcours à faire passer

Noter pour chaque parcours : OK, ou bien KO avec une capture et l'heure.

| # | Parcours | Résultat attendu |
|---|---|---|
| 1 | Vendeur : publier un produit (photos, prix, stock) et une story | Visible dans le fil et la boutique |
| 2 | Client : commander et payer en **MTN MoMo** | Commande « payée » sans action manuelle |
| 3 | Client : commander et payer en **Orange Money** | Idem |
| 4 | Client : laisser expirer un paiement (ne pas valider sur le téléphone) | Commande expirée après 30 min, stock rendu |
| 5 | Vendeur : confirmer la vente, imprimer ou afficher les étiquettes QR | Mission créée, une étiquette par article |
| 6 | Admin web : attribuer la mission au livreur (onglet « À attribuer ») | La mission apparaît dans l'app du livreur |
| 7 | Livreur : scan **collecte** chez le vendeur, puis scan **hub** | Statuts mis à jour dans le suivi du client |
| 8 | Livreur : scan **remise**, puis saisie du code à 4 chiffres du client | Commande livrée |
| 9 | Livreur : saisir 5 fois un mauvais code | Remise bloquée, message clair |
| 10 | Client : signaler un problème sur une commande | Litige ouvert ; le séquestre n'est pas libéré |
| 11 | 48 h après la remise (parcours 8) | Vente visible dans l'admin web, page Versements, onglet « Vendeurs » |
| 12 | Livreur : écran des gains | 75 % des frais de livraison des missions remises |
| 13 | Vendeur : écran « Argent » | Montants bloqués, disponibles, puis versés |
| 14 | Admin web : verser à un vendeur, puis à un livreur | « Effectué » dans l'historique, montant exact reçu sur le téléphone |
| 15 | Vendeur : refuser une vente payée ; admin : rembourser le client | Remboursement reçu par le client, une seule fois |
| 16 | Admin web : valider un dossier KYC, traiter un signalement | Le vendeur peut vendre ; le contenu est masqué |

Pendant toute la recette, surveiller **Sentry** et les logs Render. Toute
erreur 500 est à examiner, même si l'utilisateur n'a rien remarqué.

## Qu'est-ce qui est bloquant ?

Bloquant (corrigé le 13) :

- un paiement réussi qui n'apparaît pas comme payé ;
- de l'argent perdu ou compté deux fois ;
- un parcours 1 à 8 impossible ;
- un plantage de l'app.

Le reste va dans la liste d'après lancement (textes, mise en page, lenteurs
non bloquantes).

## Le soir du 13

- Retirer `OTP_TEST_*`, `SEED_*` (hors admin) et
  `AUTORISER_MODE_TEST_PRODUCTION`, puis redémarrer (garde-fou :
  `docs/mise-en-production.md` § 7).
- Rembourser les commandes de recette, ou les garder comme premières
  ventes : décider avec les vendeurs.
- Suspendre les comptes de test restants.
