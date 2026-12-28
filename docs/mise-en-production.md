# Mise en production de DROPP

Checklist à suivre dans l'ordre le jour où le domaine est disponible. Dans
ce document, `mondomaine` est à remplacer par le vrai domaine.

Chaque service refuse de démarrer en production s'il manque une clé
obligatoire (validation Joi au lancement) : une erreur au démarrage indique
la variable à renseigner.

---

## 1. Sous-domaines à prévoir

| Sous-domaine | Usage |
|---|---|
| `api.mondomaine` | API (HTTPS obligatoire : l'app mobile refuse `http` en release). |
| `medias.mondomaine` | Domaine personnalisé du bucket R2 public (images, vidéos). |
| `admin.mondomaine` | Administration web (site statique, voir § 10). |
| `mail.mondomaine` | Envoi des emails par Resend (sous-domaine dédié : la réputation d'envoi reste séparée du domaine principal). |
| `mondomaine` (plus tard) | Site et liens de partage `https://mondomaine/p/<id>` (voir § 11). |

## 2. Emails (Resend) — service : worker

1. resend.com → **Domains** → *Add domain* → `mail.mondomaine`.
2. Créer chez l'hébergeur DNS les enregistrements affichés par Resend :
   - **MX** et **TXT (SPF)** sur `send.mail.mondomaine` ;
   - **TXT (DKIM)** sur `resend._domainkey.mail.mondomaine`.
3. Ajouter un **DMARC** sur le domaine : TXT `_dmarc.mondomaine` =
   `v=DMARC1; p=none; rua=mailto:dmarc@mondomaine` (passer à
   `p=quarantine` après quelques semaines sans problème).
4. Attendre le statut **Verified** dans Resend.
5. **API Keys** → *Create API Key* → permission **Sending access**,
   limitée au domaine `mail.mondomaine`.
6. Dans l'environnement du **worker** (pas de l'API) :

   ```
   RESEND_API_KEY=re_...
   EMAIL_EXPEDITEUR=DROPP <no-reply@mail.mondomaine>
   EMAIL_REPONDRE_A=support@mondomaine
   ```

   ⚠️ L'expéditeur doit appartenir au domaine vérifié, sinon chaque envoi
   est refusé (403, sans nouvel essai). La valeur par défaut
   (`no-reply@dropp.cm`) ne convient que si `dropp.cm` est ce domaine.

Ce que Resend envoie : code de confirmation de l'adresse email (après
l'activation du compte, puis depuis le profil), code « mot de passe
oublié » si l'adresse est confirmée, alerte « quelqu'un a tenté de créer
un compte avec votre email », messages de décision KYC.

Test : créer un compte avec un email → après le code SMS, l'écran
« Confirme ton adresse email » s'ouvre et le code arrive par email.

## 3. SMS (Twilio) — service : worker

```
SMS_DRIVER=twilio
TWILIO_ACCOUNT_SID=AC...
TWILIO_AUTH_TOKEN=...
TWILIO_EXPEDITEUR=DROPP
```

- Obligatoire en production : sans SMS, personne ne peut activer son compte.
- **Vérifier auprès de Twilio** que l'expéditeur alphanumérique « DROPP »
  est autorisé pour le Cameroun (enregistrement préalable souvent exigé) ;
  sinon utiliser un numéro Twilio au format E.164.
- Prévoir du crédit : chaque inscription, connexion d'un compte non vérifié
  et « mot de passe oublié » par SMS envoie un message.

## 4. Vérification faciale KYC (Face++) — service : worker

```
FACEPP_API_KEY=...
FACEPP_API_SECRET=...
```

Obligatoires en production (sinon la comparaison serait simulée).

## 5. Notifications push (Firebase) — service : worker

```
FIREBASE_PROJECT_ID=...
FIREBASE_CLIENT_EMAIL=...@....iam.gserviceaccount.com
FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n"
```

Console Firebase → Paramètres du projet → Comptes de service → *Générer une
nouvelle clé privée*. Sans ces clés, le worker démarre mais écrit une
**erreur** au lancement : aucun push n'est envoyé.

⚠️ Côté mobile, les push ne sont **pas encore branchés** (paquet
`firebase_messaging`, `google-services.json`, appel de
`POST /notifications/appareils`) : à faire avant d'annoncer les
notifications.

## 6. Stockage des médias (Cloudflare R2) — service : API

1. Créer deux buckets : **public** (`dropp-medias`) et **privé**
   (`dropp-prive`, sans accès public : pièces d'identité KYC, messagerie,
   contenus réservés aux abonnés).
2. Bucket public → *Settings* → **Custom domain** → `medias.mondomaine`.
3. Optionnel : activer **Images → Transformations** sur ce domaine (images
   redimensionnées à la volée, moins de données mobiles).
4. *Manage API tokens* → jeton **Object Read & Write** limité aux deux
   buckets.

```
STOCKAGE_DRIVER=r2
R2_ACCOUNT_ID=...
R2_ACCESS_KEY_ID=...
R2_SECRET_ACCESS_KEY=...
R2_BUCKET=dropp-medias
R2_BUCKET_PRIVE=dropp-prive        # obligatoire en production, différent de R2_BUCKET
R2_ENDPOINT=https://<R2_ACCOUNT_ID>.r2.cloudflarestorage.com
R2_PUBLIC_URL=https://medias.mondomaine
R2_TRANSFORMATIONS_IMAGES=true     # seulement si l'étape 3 est faite
```

5. **CORS du bucket public** : autoriser `PUT` depuis l'app (envoi direct
   des fichiers par URL signée).

## 7. API — service : api

```
NODE_ENV=production
PORT=3000
TRUST_PROXY=1                      # nombre exact de proxys devant l'API
CORS_ORIGINS=https://admin.mondomaine   # l'admin web appelle l'API depuis le navigateur
DATABASE_URL=postgresql://...
REDIS_HOST=... REDIS_PORT=... REDIS_PASSWORD=...
APP_DEEP_LINK_SCHEME=dropp
```

**Secrets : nouvelles valeurs pour la production**, jamais celles de
développement. Générer chacune avec `openssl rand -base64 48` :

```
JWT_ACCESS_SECRET=
AUTH_PASSWORD_PEPPER=
AUTH_OTP_PEPPER=
AUTH_VERIFICATION_SECRET=
```

⚠️ `AUTH_PASSWORD_PEPPER` ne doit **plus jamais changer** une fois des
comptes créés : changer le pepper rend tous les mots de passe invalides.
Le conserver dans un coffre (gestionnaire de secrets de l'hébergeur).

Le worker utilise la même `DATABASE_URL` et le même Redis que l'API.

### Garde-fou : aucune fonction de test en production

Avec `NODE_ENV=production`, l'API **refuse de démarrer** si l'une de ces
variables est encore présente : `OTP_TEST_CODE`, `SEED_CLIENT_*`,
`SEED_VENDEUR_*`, `SEED_LIVREUR_*`, `SEED_DEV_*` (téléphone ou mot de
passe), `SEED_DEMO=true`, ou `PAIEMENT_DRIVER=simulateur`. Le message
d'erreur liste ce qu'il faut retirer.

Pour la recette en conditions réelles (12–13 janvier) seulement :
`AUTORISER_MODE_TEST_PRODUCTION=true` tolère l'OTP fixe et les comptes de
test. Le simulateur de paiement reste interdit, même dans ce cas.

⚠️ Le soir du 13 janvier : supprimer `OTP_TEST_*`, `SEED_*` (sauf
`SEED_ADMIN_*`, utilisé une seule fois par `seed:admin`) et
`AUTORISER_MODE_TEST_PRODUCTION`, puis redémarrer. Les comptes de test
déjà créés restent en base : les suspendre depuis l'administration.

## 8. Paiement Mobile Money (SasPay) — service : API

1. Tableau de bord SasPay → passer le compte en **production** et créer
   une clé API **live** (`sk_live_…`). La clé sandbox ne fonctionne pas
   avec `https://api.saspay.me`.
2. **Webhook** → URL `https://api.mondomaine/v1/paiements/webhooks/saspay`.
   Le `signing_secret` n'est affiché qu'**une seule fois** : le recopier
   tout de suite.
3. **Codes réseau** : les valeurs par défaut (`mtn_cm`, `orange_cm`) sont
   celles de la documentation SasPay. Les vérifier une fois avec
   `GET /networks/` et la clé live.
4. **Transferts sortants** (versements et remboursements). Chacun de ces
   points bloque les versements s'il manque :
   - la clé API a la portée `BOTH` (paiements **et** transferts) ;
   - les transferts sont activés sur le compte (sinon `payout_not_enabled`) ;
   - les **adresses IP de sortie** de l'API sont autorisées chez SasPay
     (sinon `ip_not_whitelisted`). Render les affiche dans le service →
     *Connect* → *Outbound* ;
   - le compte marchand a un solde suffisant ;
   - les frais de transfert sont **à notre charge** (`ADD_ON`). Avec
     `DEDUCTED`, le bénéficiaire reçoit moins que le montant affiché.

```
PAIEMENT_DRIVER=saspay
SASPAY_API_URL=https://api.saspay.me/api/v1
SASPAY_CLE_API=sk_live_...
SASPAY_SECRET_WEBHOOK=...
SASPAY_RESEAU_MTN=mtn_cm           # voir l'étape 3
SASPAY_RESEAU_ORANGE=orange_cm     # voir l'étape 3
```

Ces clés ne vont **que** dans les variables d'environnement de Render :
jamais dans Git, jamais dans l'app mobile. L'app ne parle qu'à notre API.

Fonctionnement à connaître :

- Une commande non payée expire après `COMMANDE_DELAI_PAIEMENT_MINUTES`
  (30 par défaut) et son stock est rendu.
- L'argent payé reste **bloqué** (séquestre) jusqu'à la remise au client,
  puis il est **libéré 48 h après**, sauf si un litige est ouvert.
- ⚠️ Les **versements** ne partent pas tout seuls en V1 : on les déclenche
  depuis l'admin web, page **Versements**. Elle liste les vendeurs
  (séquestres libérés), les livreurs (75 % des frais, paramètre
  `livraison.part_livreur`) et les clients à rembourser. On coche, on
  choisit l'opérateur s'il manque, puis « Verser ».
- **Issue inconnue** (SasPay n'a pas répondu) : regarder d'abord dans SasPay
  si l'argent est parti. « Relancer » est sans risque pendant la première
  heure ; ensuite, clôturer à la main avec la référence.
- Si les transferts ne sont pas encore activés : payer depuis le tableau de
  bord SasPay, puis « Déjà payé à la main » avec la référence.
- Les ventes en **litige ouvert** sont gelées (onglet « Gelés »). L'écran
  d'arbitrage arrive en V1.1.
- Un paiement reçu **après** l'annulation d'une commande n'est pas remboursé
  automatiquement : il est signalé en erreur dans les logs de l'API, à
  rembourser depuis SasPay.

## 9. Suivi des erreurs (Sentry) — services : API, worker, mobile

Créer sur sentry.io deux projets, **Node.js** (API et worker) et
**Flutter** (mobile), puis renseigner :

```
SENTRY_DSN=https://...@....ingest.sentry.io/...   # API et worker
SENTRY_ENVIRONNEMENT=production
```

- Sans `SENTRY_DSN`, rien n'est envoyé.
- Seules les erreurs serveur (500 et plus) et les erreurs inattendues
  remontent. Les 4xx, qui font partie du fonctionnement normal, ne
  remontent pas.
- Aucune donnée personnelle n'est envoyée : ni utilisateur, ni en-têtes,
  ni cookies, ni corps de requête (mots de passe, numéros Mobile Money).
- Créer une **alerte e-mail** sur chaque nouvelle erreur des deux projets.
- Mobile : le DSN est passé au build (voir § 11) ; sans lui, Sentry reste
  désactivé.

## 10. Déploiement

Ordre au premier lancement :

```bash
pnpm install --frozen-lockfile            # génère aussi Prisma et les contrats
pnpm --filter @dropp/database migrate:deploy
pnpm api:build && pnpm worker:build
pnpm --filter api seed:admin              # premier administrateur (SEED_ADMIN_*)
pnpm api:start                            # node dist/main
pnpm worker:start
```

- Postgres **avec PostGIS** (image `postgis/postgis:17-3.5` en local) et
  Redis 7 avec mot de passe.
- Santé de l'API : `GET https://api.mondomaine/sante` (sans le préfixe `/v1`).
- Une seule instance du worker suffit au lancement ; l'API peut en avoir
  plusieurs (temps réel partagé par l'adaptateur Redis).
- Il n'existe **pas encore de Dockerfile ni de pipeline CI** : à écrire selon
  l'hébergeur choisi (attention aux modules natifs `argon2` et
  `tesseract.js`).

## 11. Application mobile

1. **Clé de signature Android** (une seule fois, à sauvegarder hors du
   dépôt : la perdre empêche toute mise à jour sur le Play Store) :

   ```bash
   keytool -genkey -v -keystore dropp-upload.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias upload
   ```

   puis créer `apps/mobile/android/key.properties` (ignoré par git) :

   ```
   storeFile=../../chemin/vers/dropp-upload.jks
   storePassword=...
   keyAlias=upload
   keyPassword=...
   ```

   `storeFile` est relatif à `apps/mobile/android/app`. Sans ce fichier, la
   release est signée avec la clé de debug (refusée par le Play Store).

2. **Build** :

   ```bash
   flutter build appbundle --release \
     --dart-define=API_URL=https://api.mondomaine/v1 \
     --dart-define=SENTRY_DSN=https://...   # projet Flutter (§ 9)
   ```

   Play Store : le scan des étiquettes utilise la **caméra** et l'appel du
   client ou du livreur utilise le **téléphone**. Les déclarer dans la fiche
   « Sécurité des données ».

3. **Liens de partage** : l'API renvoie aujourd'hui `dropp://publications/<id>`,
   non cliquable dans WhatsApp et non géré par l'app. Avec le domaine :
   - servir `https://mondomaine/.well-known/assetlinks.json` (empreinte
     SHA-256 de la clé de signature, package `cm.dropp.app`) et
     `https://mondomaine/.well-known/apple-app-site-association` ;
   - faire renvoyer par l'API un lien `https://mondomaine/p/<id>` ;
   - déclarer ce domaine dans l'app (intent-filter `autoVerify` Android,
     Associated Domains iOS) et router `/p/<id>` vers la publication.

### Administration web (apps/admin)

Site **statique** (Next.js, export dans `apps/admin/out/`), sans serveur
ni secret : il ne parle qu'à l'API.

- Render → **Static Site** ; commande de build :
  `pnpm install --frozen-lockfile && pnpm --filter admin build` ;
  dossier publié : `apps/admin/out`.
- Variable de build : `NEXT_PUBLIC_API_URL=https://api.mondomaine/v1`
  (publique : intégrée au site).
- Domaine personnalisé `admin.mondomaine`, puis ajouter cette origine dans
  `CORS_ORIGINS` de l'API (§ 7). Sans elle, la connexion échoue.
- Connexion avec un compte qui a un rôle d'administration (`seed:admin`
  crée le premier). Chaque rôle ne voit que ses pages :
  - `MODERATEUR` : KYC, modération, utilisateurs ;
  - `GESTIONNAIRE_FINANCIER` : commandes, missions (lecture), versements,
    paramètres ;
  - `SUPER_ADMIN` : tout, et lui seul attribue les missions et ajoute des
    livreurs.

### Livraison : préparer le hub et les livreurs

- La migration crée le hub **« Hub Akwa »**. Vérifier son adresse en base
  avant l'ouverture.
- Un livreur est un compte DROPP **déjà inscrit** (téléphone vérifié) que
  l'administration ajoute depuis l'admin web (page Missions, colonne
  « Livreurs »). À la prochaine ouverture, l'app lui montre l'espace
  livreur.
- Une mission est créée à la première confirmation d'une vente par un
  vendeur. On l'attribue depuis l'admin web (onglet « À attribuer » de la
  page Missions, rafraîchie chaque minute), qui montre les boutiques à
  visiter, le nombre de colis et l'adresse de remise.
- Le livreur se met **« en service »** dans l'app. L'admin affiche cet état
  et propose d'abord les livreurs en service, sans bloquer les autres.
- Suspendre un livreur : `POST /v1/admin/livreurs/:id/suspension`.

## 12. Vérifications finales

- [ ] `GET /sante` répond 200.
- [ ] Inscription → SMS reçu → compte activé.
- [ ] Email donné à l'inscription → code reçu → adresse confirmée.
- [ ] « Mot de passe oublié » avec l'email confirmé → code reçu par email.
- [ ] Publication d'une image par un vendeur → visible dans le fil (R2).
- [ ] Logs du worker : ni `stub` ni erreur `FIREBASE_*` au démarrage.
- [ ] Sauvegardes automatiques de la base activées.
- [ ] `PAIEMENT_DRIVER=saspay` avec la clé **live** ; l'API démarre sans
      erreur du garde-fou mode test.
- [ ] Paiement réel de 500 FCFA en **MTN MoMo**, puis en **Orange Money** :
      la commande passe à « payée » sans action manuelle (webhook reçu).
- [ ] Paiement refusé ou abandonné : la commande expire et le stock revient.
- [ ] Vendeur confirme → mission créée → attribuée → 3 scans (collecte,
      hub, remise) → code de remise du client → commande livrée.
- [ ] 48 h après la remise : séquestre libéré (sans litige ouvert).
- [ ] Admin web, page Versements : un versement réel de 500 FCFA vers MTN,
      puis vers Orange. Il passe à « Effectué » et le bénéficiaire reçoit
      le montant exact.
- [ ] Une erreur de test volontaire apparaît dans Sentry (API et mobile).
- [ ] Aucune variable `OTP_TEST_*`, `SEED_*` (hors admin) ni
      `AUTORISER_MODE_TEST_PRODUCTION` dans Render.

## 13. Jour de l'ouverture (15 janvier) : surveillance

Toutes les 2 heures environ :

- **Sentry** : nouvelles erreurs de l'API, du worker et de l'app.
- **Paiements échoués** : tableau de bord SasPay (transactions échouées ou
  en attente) et commandes restées « en attente de paiement ». Un paiement
  débité chez SasPay mais toujours en attente chez nous signale un webhook
  qui n'arrive pas : vérifier l'URL et le secret (§ 8).
- **Missions** : onglet « À attribuer » de l'admin web. Aucune
  mission ne doit attendre plus d'une heure sans livreur.
- **Problèmes signalés** par les clients : litiges ouverts dans
  l'administration.
- **Versements** : en fin de journée, page Versements de l'admin web.
  Envoyer les lots, puis vérifier dans l'historique qu'il ne reste aucune
  « Issue inconnue » (§ 8).

Ce qui n'est pas encore fait en V1 (ne pas l'annoncer) : les notifications
push côté mobile (§ 5), les liens de partage cliquables (§ 11) et les
versements automatiques (§ 8).
