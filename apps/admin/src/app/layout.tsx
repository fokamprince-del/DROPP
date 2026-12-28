import type { Metadata } from 'next';

import { FournisseurSession } from '@/lib/session';

import './globals.css';

export const metadata: Metadata = {
  title: 'DROPP · Administration',
  robots: { index: false, follow: false },
};

export default function Mise({ children }: { children: React.ReactNode }) {
  return (
    <html lang="fr">
      <body>
        <FournisseurSession>{children}</FournisseurSession>
      </body>
    </html>
  );
}
