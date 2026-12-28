'use client';

import { useRouter } from 'next/navigation';
import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';

import { aUneSession, appeler, connecter, deconnecter, ErreurApi, oublierSession, quandSessionExpiree } from './api';

export type RoleAdmin = 'SUPER_ADMIN' | 'MODERATEUR' | 'GESTIONNAIRE_FINANCIER';

export interface ProfilAdmin {
  id: string;
  prenom: string;
  nom: string;
  roles: RoleAdmin[];
}

type EtatSession =
  | { etat: 'chargement' }
  | { etat: 'deconnecte' }
  | { etat: 'connecte'; profil: ProfilAdmin };

interface Session {
  session: EtatSession;
  seConnecter: (identifiant: string, motDePasse: string) => Promise<void>;
  seDeconnecter: () => Promise<void>;
}

const ContexteSession = createContext<Session | null>(null);

/** Charge /me et refuse un compte sans rôle d'administration. */
async function chargerProfil(): Promise<ProfilAdmin> {
  const profil = await appeler<ProfilAdmin>('/auth/me');
  if (!profil.roles?.length) {
    oublierSession();
    throw new ErreurApi(403, 'Ce compte n’a pas accès à l’administration.');
  }
  return profil;
}

export function FournisseurSession({ children }: { children: React.ReactNode }) {
  const [session, setSession] = useState<EtatSession>({ etat: 'chargement' });

  useEffect(() => {
    quandSessionExpiree(() => setSession({ etat: 'deconnecte' }));
    if (!aUneSession()) {
      setSession({ etat: 'deconnecte' });
      return;
    }
    chargerProfil()
      .then((profil) => setSession({ etat: 'connecte', profil }))
      .catch(() => setSession({ etat: 'deconnecte' }));
  }, []);

  const seConnecter = useCallback(async (identifiant: string, motDePasse: string) => {
    await connecter(identifiant, motDePasse);
    const profil = await chargerProfil();
    setSession({ etat: 'connecte', profil });
  }, []);

  const seDeconnecter = useCallback(async () => {
    await deconnecter();
    setSession({ etat: 'deconnecte' });
  }, []);

  const valeur = useMemo(() => ({ session, seConnecter, seDeconnecter }), [session, seConnecter, seDeconnecter]);
  return <ContexteSession.Provider value={valeur}>{children}</ContexteSession.Provider>;
}

export function useSession(): Session {
  const session = useContext(ContexteSession);
  if (!session) throw new Error('useSession hors de FournisseurSession');
  return session;
}

/** Page protégée : renvoie le profil, ou redirige vers la connexion. */
export function useProfilRequis(): ProfilAdmin | null {
  const { session } = useSession();
  const router = useRouter();
  useEffect(() => {
    if (session.etat === 'deconnecte') router.replace('/connexion/');
  }, [session.etat, router]);
  return session.etat === 'connecte' ? session.profil : null;
}

export function aLeRole(profil: ProfilAdmin, ...roles: RoleAdmin[]): boolean {
  return profil.roles.some((r) => roles.includes(r));
}
