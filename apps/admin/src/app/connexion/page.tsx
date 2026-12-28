'use client';

import { useRouter } from 'next/navigation';
import { useEffect, useState } from 'react';

import { ErreurApi } from '@/lib/api';
import { useSession } from '@/lib/session';

export default function Connexion() {
  const { session, seConnecter } = useSession();
  const router = useRouter();
  const [identifiant, setIdentifiant] = useState('');
  const [motDePasse, setMotDePasse] = useState('');
  const [erreur, setErreur] = useState<string | null>(null);
  const [envoi, setEnvoi] = useState(false);

  useEffect(() => {
    if (session.etat === 'connecte') router.replace('/');
  }, [session.etat, router]);

  async function soumettre(e: React.FormEvent) {
    e.preventDefault();
    setErreur(null);
    setEnvoi(true);
    try {
      await seConnecter(identifiant.trim(), motDePasse);
    } catch (err) {
      setErreur(
        err instanceof ErreurApi && err.statut === 401
          ? 'Identifiant ou mot de passe incorrect.'
          : err instanceof Error
            ? err.message
            : 'Connexion impossible.',
      );
    } finally {
      setEnvoi(false);
    }
  }

  return (
    <main className="connexion">
      <form className="carte" onSubmit={soumettre}>
        <h1>
          DROPP <span>Administration</span>
        </h1>
        <label>
          Téléphone ou email
          <input
            value={identifiant}
            onChange={(e) => setIdentifiant(e.target.value)}
            autoComplete="username"
            required
            autoFocus
          />
        </label>
        <label>
          Mot de passe
          <input
            type="password"
            value={motDePasse}
            onChange={(e) => setMotDePasse(e.target.value)}
            autoComplete="current-password"
            minLength={8}
            required
          />
        </label>
        {erreur && (
          <p className="erreur" role="alert">
            {erreur}
          </p>
        )}
        <button type="submit" className="principal" disabled={envoi}>
          {envoi ? 'Connexion…' : 'Se connecter'}
        </button>
      </form>
    </main>
  );
}
