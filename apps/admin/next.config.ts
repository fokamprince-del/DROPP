import type { NextConfig } from 'next';

/**
 * Export statique (dossier out/) : l'admin est un site sans serveur, servi
 * par Render « Static Site » sur admin.mondomaine. Il ne parle qu'à l'API.
 */
const config: NextConfig = {
  output: 'export',
  reactStrictMode: true,
  trailingSlash: true,
  images: { unoptimized: true },
  poweredByHeader: false,
};

export default config;
