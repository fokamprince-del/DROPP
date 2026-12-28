export default () => ({
  app: {
    name: process.env.APP_NAME ?? 'DROPP API',
    environment: process.env.NODE_ENV ?? 'development',
    port: Number(process.env.PORT ?? 3000),
    trustProxy: Number(process.env.TRUST_PROXY ?? 0),
    corsOrigins: liste(process.env.CORS_ORIGINS),
    deepLinkScheme: process.env.APP_DEEP_LINK_SCHEME ?? 'dropp',
  },

  jwt: {
    accessSecret: process.env.JWT_ACCESS_SECRET!,
  },

  auth: {
    accessTokenTtlSeconds: dureeEnSecondes(process.env.JWT_ACCESS_TTL ?? '15m'),
    refreshTokenTtlSeconds: dureeEnSecondes(
      process.env.REFRESH_TOKEN_TTL ?? '30d',
    ),
    passwordPepper: process.env.AUTH_PASSWORD_PEPPER!,
    otpPepper: process.env.AUTH_OTP_PEPPER!,
    verificationSecret: process.env.AUTH_VERIFICATION_SECRET!,
    verificationTtlSeconds: dureeEnSecondes(
      process.env.AUTH_VERIFICATION_TTL ?? '15m',
    ),
    // Mode test (bêta sans SMS) : code fixe pour une liste fermée de numéros.
    otpTestCode: process.env.OTP_TEST_CODE ?? '',
    otpTestDestinations: liste(process.env.OTP_TEST_DESTINATIONS),
  },

  database: {
    url: process.env.DATABASE_URL,
    poolMax: Number(process.env.DATABASE_API_POOL_MAX ?? 10),
  },

  redis: {
    ...connexionRedis(),
    otpTtl: Number(process.env.REDIS_OTP_TTL ?? 300),
    otpCooldown: Number(process.env.REDIS_OTP_COOLDOWN ?? 60),
    otpMaxTentatives: Number(process.env.REDIS_OTP_MAX_TENTATIVES ?? 5),
    otpMaxEnvoisHeure: Number(process.env.REDIS_OTP_MAX_ENVOIS_HEURE ?? 5),
    idempotenceTtl: Number(process.env.REDIS_IDEMPOTENCE_TTL ?? 86400),
  },

  commande: {
    // Délai pour payer avant annulation automatique et libération du stock.
    delaiPaiementMinutes: Number(
      process.env.COMMANDE_DELAI_PAIEMENT_MINUTES ?? 30,
    ),
  },

  paiement: {
    // "simulateur" (dev, tests) ou "saspay" (MTN MoMo + Orange Money).
    driver: process.env.PAIEMENT_DRIVER ?? 'simulateur',
    saspay: {
      urlApi: process.env.SASPAY_API_URL ?? 'https://api.saspay.me/api/v1',
      cleApi: process.env.SASPAY_CLE_API ?? '',
      secretWebhook: process.env.SASPAY_SECRET_WEBHOOK ?? '',
      reseauMtn: process.env.SASPAY_RESEAU_MTN ?? 'mtn_cm',
      reseauOrange: process.env.SASPAY_RESEAU_ORANGE ?? 'orange_cm',
    },
  },

  stockage: {
    driver: process.env.STOCKAGE_DRIVER ?? 'stub',
    r2: {
      accountId: process.env.R2_ACCOUNT_ID,
      accessKeyId: process.env.R2_ACCESS_KEY_ID,
      secretAccessKey: process.env.R2_SECRET_ACCESS_KEY,
      bucket: process.env.R2_BUCKET,
      bucketPrive: process.env.R2_BUCKET_PRIVE!,
      endpoint: process.env.R2_ENDPOINT,
      publicUrl: process.env.R2_PUBLIC_URL,
      uploadUrlTtl: Number(process.env.R2_UPLOAD_URL_TTL ?? 600),
      transformationsImages: process.env.R2_TRANSFORMATIONS_IMAGES === 'true',
    },
  },
});

const SECONDES_PAR_UNITE = { s: 1, m: 60, h: 3_600, d: 86_400 } as const;
type Unite = keyof typeof SECONDES_PAR_UNITE;

function dureeEnSecondes(valeur: string): number {
  const m = /^([1-9]\d*)([smhd])$/.exec(valeur);
  if (!m) throw new Error(`Durée invalide : "${valeur}"`);
  return Number(m[1]) * SECONDES_PAR_UNITE[m[2] as Unite];
}

function liste(valeur: string | undefined): string[] {
  return (valeur ?? '')
    .split(',')
    .map((v) => v.trim())
    .filter((v) => v.length > 0);
}

/**
 * Connexion Redis tolérante : REDIS_URL ou REDIS_HOST peuvent contenir
 * "hote", "hote:port" ou "redis://[:motdepasse@]hote:port" (URL interne Render).
 * Le port et le mot de passe de l'URL priment sur REDIS_PORT / REDIS_PASSWORD.
 */
function connexionRedis(): { host: string; port: number; password?: string } {
  const brut = (process.env.REDIS_URL || process.env.REDIS_HOST || 'localhost').trim();
  const url = new URL(brut.includes('://') ? brut : `redis://${brut}`);
  return {
    host: url.hostname,
    port: Number(url.port || process.env.REDIS_PORT || 6379),
    // vide = Redis sans auth (réseau privé Render)
    password: decodeURIComponent(url.password) || process.env.REDIS_PASSWORD || undefined,
  };
}
