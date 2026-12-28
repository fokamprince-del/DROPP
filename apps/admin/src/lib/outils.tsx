'use client';

import type { Pagination } from '@dropp/contrats';
import { useCallback, useEffect, useRef, useState } from 'react';

import { appeler } from './api';

const nombre = new Intl.NumberFormat('fr-FR', { maximumFractionDigits: 0 });
export const prix = (montant: number) => `${nombre.format(montant)} FCFA`;
export const jour = (iso: string | null) => (iso ? new Date(iso).toLocaleDateString('fr-FR', { timeZone: 'UTC' }) : '—');
export const dateHeure = (iso: string | null) =>
  iso
    ? new Date(iso).toLocaleString('fr-FR', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' })
    : '—';
export const messageErreur = (e: unknown) => (e instanceof Error ? e.message : 'Action impossible.');
export const refCourte = (id: string) => `#${id.slice(0, 8).toUpperCase()}`;

/** Charge une route GET ; `null` : ne rien charger. Une réponse dépassée est ignorée. */
export function useDonnees<T>(chemin: string | null) {
  const [etat, setEtat] = useState<{ chemin: string | null; donnees: T | null; erreur: string | null }>({
    chemin: null,
    donnees: null,
    erreur: null,
  });
  const courant = useRef(0);
  const recharger = useCallback(async () => {
    const numero = ++courant.current;
    if (!chemin) return;
    try {
      const donnees = await appeler<T>(chemin);
      if (numero === courant.current) setEtat({ chemin, donnees, erreur: null });
    } catch (e) {
      if (numero === courant.current) setEtat({ chemin, donnees: null, erreur: messageErreur(e) });
    }
  }, [chemin]);
  useEffect(() => {
    void recharger();
  }, [recharger]);
  const aJour = etat.chemin === chemin;
  return { donnees: aJour ? etat.donnees : null, erreur: aJour ? etat.erreur : null, recharger };
}

export function Etat({ erreur, charge, vide }: { erreur: string | null; charge: boolean; vide?: string | false }) {
  if (erreur) {
    return (
      <p className="erreur" role="alert">
        {erreur}
      </p>
    );
  }
  if (!charge) return <p className="chargement">Chargement…</p>;
  return vide ? <div className="carte vide">{vide}</div> : null;
}

export function Onglets<T extends string>({
  choix,
  valeur,
  surChoix,
}: {
  choix: Record<T, string>;
  valeur: T;
  surChoix: (v: T) => void;
}) {
  return (
    <div className="barre">
      {(Object.keys(choix) as T[]).map((c) => (
        <button key={c} type="button" className="onglet" aria-pressed={valeur === c} onClick={() => surChoix(c)}>
          {choix[c]}
        </button>
      ))}
    </div>
  );
}

export function Pages({ pagination, surPage }: { pagination: Pagination; surPage: (p: number) => void }) {
  if (pagination.pages <= 1) return null;
  const { page, pages, total } = pagination;
  return (
    <div className="pagination">
      <button type="button" disabled={page <= 1} onClick={() => surPage(page - 1)}>
        Précédent
      </button>
      <span className="discret">
        Page {page} / {pages} · {total} au total
      </span>
      <button type="button" disabled={page >= pages} onClick={() => surPage(page + 1)}>
        Suivant
      </button>
    </div>
  );
}

export type Avis = { ok: boolean; texte: string } | null;

export function Message({ avis }: { avis: Avis }) {
  if (!avis) return null;
  return (
    <p className={avis.ok ? 'succes' : 'erreur'} role="status">
      {avis.texte}
    </p>
  );
}

/** Demande un texte obligatoire (motif, référence…). `null` : annulé ou trop court. */
export function demanderTexte(question: string, minimum = 3): string | null {
  const saisie = window.prompt(question)?.trim();
  if (saisie === undefined) return null;
  if (saisie.length < minimum) {
    window.alert(`Écris au moins ${minimum} caractères.`);
    return null;
  }
  return saisie.slice(0, 300);
}
