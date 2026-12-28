'use client';

import type { ActionModerationAdmin, PageAdmin, SignalementAdmin, StatutSignalementAdmin } from '@dropp/contrats';
import { useState } from 'react';

import { appeler } from '@/lib/api';
import { Cadre } from '@/lib/cadre';
import { type Avis, dateHeure, Etat, Message, messageErreur, Onglets, Pages, useDonnees } from '@/lib/outils';

const STATUTS: Record<StatutSignalementAdmin, string> = {
  OUVERT: 'Ouverts',
  EN_COURS: 'En cours',
  TRAITE: 'Traités',
  REJETE: 'Rejetés',
};
const ACTIONS: Record<ActionModerationAdmin, string> = {
  REJETER: 'Non fondé : rejeter le signalement',
  AUCUNE: 'Fondé, sans action',
  MASQUER: 'Masquer le contenu',
  SUPPRIMER: 'Supprimer le contenu (définitif)',
  SUSPENDRE: 'Masquer et suspendre l’auteur',
};

function cible(s: SignalementAdmin): string {
  if (s.produit) return `Produit « ${s.produit.nom} »`;
  if (s.boutique) return `Boutique « ${s.boutique.nom} »`;
  if (s.publication) return `Publication ${s.publication.id.slice(0, 8)}`;
  if (s.commentaire) return `Commentaire ${s.commentaire.id.slice(0, 8)}`;
  if (s.messageId) return `Message ${s.messageId.slice(0, 8)}`;
  return 'Contenu supprimé';
}

export default function PageModeration() {
  return (
    <Cadre titre="Modération" roles={['SUPER_ADMIN', 'MODERATEUR']}>
      {() => <Moderation />}
    </Cadre>
  );
}

function Moderation() {
  const [statut, setStatut] = useState<StatutSignalementAdmin>('OUVERT');
  const [page, setPage] = useState(1);
  const [avis, setAvis] = useState<Avis>(null);
  const { donnees, erreur, recharger } = useDonnees<PageAdmin<SignalementAdmin>>(
    `/admin/signalements?statut=${statut}&page=${page}`,
  );
  return (
    <div className="contenu">
      <Onglets
        choix={STATUTS}
        valeur={statut}
        surChoix={(s) => {
          setStatut(s);
          setPage(1);
        }}
      />
      <Message avis={avis} />
      <Etat erreur={erreur} charge={!!donnees} vide={donnees?.donnees.length === 0 && 'Aucun signalement.'} />
      <div className="liste">
        {donnees?.donnees.map((s) => (
          <Signalement
            key={s.id}
            signalement={s}
            surTraite={(a) => {
              setAvis(a);
              if (a?.ok) void recharger();
            }}
          />
        ))}
      </div>
      {donnees && <Pages pagination={donnees.pagination} surPage={setPage} />}
    </div>
  );
}

function Signalement({ signalement: s, surTraite }: { signalement: SignalementAdmin; surTraite: (a: Avis) => void }) {
  const [action, setAction] = useState<ActionModerationAdmin | ''>('');
  const [commentaire, setCommentaire] = useState('');
  const [envoi, setEnvoi] = useState(false);

  async function traiter() {
    if (!action || !window.confirm(`${ACTIONS[action]} ?\n${cible(s)}`)) return;
    setEnvoi(true);
    try {
      await appeler(`/admin/signalements/${s.id}/traiter`, {
        methode: 'POST',
        corps: { action, commentaire: commentaire.trim() || undefined },
      });
      surTraite({ ok: true, texte: 'Signalement traité.' });
    } catch (e) {
      surTraite({ ok: false, texte: messageErreur(e) });
      setEnvoi(false);
    }
  }

  return (
    <article className="carte ligne">
      <header>
        <h3>{cible(s)}</h3>
        <span className="pastille attente">{s.motif}</span>
        <span className="discret">
          Priorité {s.priorite.toLowerCase()} · {dateHeure(s.dateCreation)} · par {s.utilisateur.prenom}{' '}
          {s.utilisateur.nom}
        </span>
      </header>
      {s.description && <p>{s.description}</p>}
      {(s.statut === 'OUVERT' || s.statut === 'EN_COURS') && (
        <div className="attribution">
          <select
            aria-label="Décision"
            value={action}
            onChange={(e) => setAction(e.target.value as ActionModerationAdmin | '')}
          >
            <option value="">Choisir une décision…</option>
            {Object.entries(ACTIONS).map(([cle, libelle]) => (
              <option key={cle} value={cle}>
                {libelle}
              </option>
            ))}
          </select>
          <input
            aria-label="Commentaire interne"
            placeholder="Commentaire interne (facultatif)"
            maxLength={1000}
            value={commentaire}
            onChange={(e) => setCommentaire(e.target.value)}
          />
          <button type="button" className="principal" disabled={!action || envoi} onClick={() => void traiter()}>
            Appliquer
          </button>
        </div>
      )}
    </article>
  );
}
