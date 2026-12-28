'use client';

import type {
  MoyenPaiementAdmin,
  PageAdmin,
  ResultatVersement,
  StatutVersementAdmin,
  VersementAdmin,
  VersementAFaire,
  VersementsAFaire,
} from '@dropp/contrats';
import { useState } from 'react';

import { appeler } from '@/lib/api';
import { Cadre } from '@/lib/cadre';
import {
  type Avis,
  dateHeure,
  demanderTexte,
  Etat,
  Message,
  messageErreur,
  Onglets,
  Pages,
  prix,
  refCourte,
  useDonnees,
} from '@/lib/outils';

const ONGLETS = {
  vendeurs: 'Vendeurs',
  livreurs: 'Livreurs',
  remboursements: 'Remboursements',
  geles: 'Gelés (litige)',
  historique: 'Historique',
};
type Onglet = keyof typeof ONGLETS;

const STATUTS: Record<StatutVersementAdmin, string> = {
  EN_ATTENTE: 'Issue inconnue',
  ENVOYE: 'Envoyé, en cours',
  EFFECTUE: 'Effectué',
  ECHOUE: 'Échoué',
};
const CLASSES: Record<StatutVersementAdmin, string> = {
  EN_ATTENTE: 'erreur-p',
  ENVOYE: 'attente',
  EFFECTUE: 'succes',
  ECHOUE: 'erreur-p',
};
const OPERATEURS: Record<MoyenPaiementAdmin, string> = { MOBILE_MONEY_MTN: 'MTN', MOBILE_MONEY_ORANGE: 'Orange' };

export default function PageVersements() {
  return (
    <Cadre titre="Versements" roles={['SUPER_ADMIN', 'GESTIONNAIRE_FINANCIER']}>
      {() => <Versements />}
    </Cadre>
  );
}

function Versements() {
  const [onglet, setOnglet] = useState<Onglet>('vendeurs');
  const { donnees, erreur, recharger } = useDonnees<VersementsAFaire>('/admin/versements/a-faire');
  return (
    <div className="contenu">
      <Onglets choix={ONGLETS} valeur={onglet} surChoix={setOnglet} />
      {onglet === 'historique' ? (
        <Historique surChangement={recharger} />
      ) : (
        <>
          <Etat erreur={erreur} charge={!!donnees} />
          {donnees && onglet === 'geles' && <Geles lignes={donnees.geles} />}
          {donnees && onglet !== 'geles' && <Lot key={onglet} lignes={donnees[onglet]} recharger={recharger} />}
        </>
      )}
    </div>
  );
}

function Lot({ lignes, recharger }: { lignes: VersementAFaire[]; recharger: () => Promise<void> }) {
  const [coches, setCoches] = useState<Set<string>>(new Set());
  const [operateurs, setOperateurs] = useState<Record<string, MoyenPaiementAdmin>>({});
  const [envoi, setEnvoi] = useState<string | null>(null);
  const [avis, setAvis] = useState<Avis>(null);

  const moyen = (l: VersementAFaire) => operateurs[l.sourceId] ?? l.moyen;
  const payable = (l: VersementAFaire) => l.telephone !== null && moyen(l) !== null;
  const choisies = lignes.filter((l) => coches.has(l.sourceId) && payable(l));
  const total = choisies.reduce((t, l) => t + l.montant, 0);

  /** Un appel par ligne : un échec n'empêche pas les autres. */
  async function envoyer() {
    if (!window.confirm(`Envoyer ${prix(total)} en ${choisies.length} versement(s) ? L’argent part tout de suite.`)) {
      return;
    }
    setAvis(null);
    const problemes: string[] = [];
    for (const [i, l] of choisies.entries()) {
      setEnvoi(`Envoi ${i + 1} / ${choisies.length}…`);
      const nom = `${l.beneficiaire.prenom} ${l.beneficiaire.nom}`;
      try {
        const r = await appeler<ResultatVersement>('/admin/versements', {
          methode: 'POST',
          corps: { type: l.type, sourceId: l.sourceId, moyen: moyen(l) },
        });
        if (r.statut === 'ECHOUE' || r.statut === 'EN_ATTENTE') {
          problemes.push(`${nom} : ${STATUTS[r.statut].toLowerCase()}. ${r.note ?? ''}`);
        }
      } catch (e) {
        problemes.push(`${nom} : ${messageErreur(e)}`);
      }
    }
    setEnvoi(null);
    setCoches(new Set());
    setAvis(
      problemes.length === 0
        ? { ok: true, texte: `${choisies.length} versement(s) envoyé(s). Suis leur issue dans l’historique.` }
        : { ok: false, texte: `${problemes.length} problème(s). ${problemes.join(' ')}` },
    );
    await recharger();
  }

  async function payeALaMain(l: VersementAFaire) {
    const note = demanderTexte(
      `Tu as déjà payé ${prix(l.montant)} à ${l.beneficiaire.prenom} ${l.beneficiaire.nom} hors de l’admin ? Écris la référence du paiement :`,
    );
    if (!note) return;
    setEnvoi('Enregistrement…');
    try {
      await appeler('/admin/versements', {
        methode: 'POST',
        corps: { type: l.type, sourceId: l.sourceId, manuel: true, note, ...(moyen(l) && { moyen: moyen(l) }) },
      });
      setAvis({ ok: true, texte: 'Paiement enregistré.' });
      await recharger();
    } catch (e) {
      setAvis({ ok: false, texte: messageErreur(e) });
    } finally {
      setEnvoi(null);
    }
  }

  const payables = lignes.filter(payable);
  const toutCoche = payables.length > 0 && payables.every((l) => coches.has(l.sourceId));
  return (
    <>
      <Message avis={avis} />
      {lignes.length === 0 ? (
        <div className="carte vide">Rien à verser.</div>
      ) : (
        <>
          <div className="carte defile">
            <table>
              <thead>
                <tr>
                  <th>
                    <input
                      type="checkbox"
                      aria-label="Tout sélectionner"
                      checked={toutCoche}
                      disabled={!!envoi}
                      onChange={() => setCoches(toutCoche ? new Set() : new Set(payables.map((l) => l.sourceId)))}
                    />
                  </th>
                  <th>Bénéficiaire</th>
                  <th>Commande</th>
                  <th>Depuis</th>
                  <th>Compte</th>
                  <th className="droite">Montant</th>
                  <th />
                </tr>
              </thead>
              <tbody>
                {lignes.map((l) => (
                  <tr key={l.sourceId}>
                    <td>
                      <input
                        type="checkbox"
                        aria-label={`Sélectionner ${l.beneficiaire.prenom} ${l.beneficiaire.nom}`}
                        checked={coches.has(l.sourceId) && payable(l)}
                        disabled={!payable(l) || !!envoi}
                        onChange={() => {
                          const suite = new Set(coches);
                          if (!suite.delete(l.sourceId)) suite.add(l.sourceId);
                          setCoches(suite);
                        }}
                      />
                    </td>
                    <td>
                      {l.beneficiaire.prenom} {l.beneficiaire.nom}
                      {l.beneficiaire.boutique && <div className="discret">{l.beneficiaire.boutique}</div>}
                    </td>
                    <td>{refCourte(l.commandeId)}</td>
                    <td>{dateHeure(l.date)}</td>
                    <td>
                      {l.telephone ?? <span className="discret">Pas de numéro Mobile Money</span>}{' '}
                      {l.telephone && (
                        <select
                          aria-label="Opérateur"
                          value={moyen(l) ?? ''}
                          disabled={l.type === 'REMBOURSEMENT' || !!envoi}
                          onChange={(e) =>
                            setOperateurs({ ...operateurs, [l.sourceId]: e.target.value as MoyenPaiementAdmin })
                          }
                        >
                          <option value="" disabled>
                            Opérateur…
                          </option>
                          {Object.entries(OPERATEURS).map(([cle, nom]) => (
                            <option key={cle} value={cle}>
                              {nom}
                            </option>
                          ))}
                        </select>
                      )}
                    </td>
                    <td className="droite">
                      <strong>{prix(l.montant)}</strong>
                    </td>
                    <td>
                      <button type="button" className="lien" disabled={!!envoi} onClick={() => void payeALaMain(l)}>
                        Déjà payé à la main…
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          <div className="attribution">
            <button
              type="button"
              className="principal"
              disabled={choisies.length === 0 || !!envoi}
              onClick={() => void envoyer()}
            >
              {envoi ?? `Verser ${prix(total)} (${choisies.length})`}
            </button>
          </div>
        </>
      )}
    </>
  );
}

function Geles({ lignes }: { lignes: VersementsAFaire['geles'] }) {
  if (lignes.length === 0) return <div className="carte vide">Aucune vente gelée.</div>;
  return (
    <div className="liste">
      {lignes.map((l) => (
        <article key={l.sourceId} className="carte ligne">
          <header>
            <h3>{refCourte(l.commandeId)}</h3>
            <span>{l.beneficiaire.boutique ?? `${l.beneficiaire.prenom} ${l.beneficiaire.nom}`}</span>
            <span className="espace" />
            <strong>{prix(l.montant)}</strong>
          </header>
          <p>{l.motif}</p>
        </article>
      ))}
    </div>
  );
}

function Historique({ surChangement }: { surChangement: () => Promise<void> }) {
  const [page, setPage] = useState(1);
  const [avis, setAvis] = useState<Avis>(null);
  const [envoi, setEnvoi] = useState(false);
  const { donnees, erreur, recharger } = useDonnees<PageAdmin<VersementAdmin>>(`/admin/versements?page=${page}`);

  async function agir(chemin: string, corps?: unknown) {
    setEnvoi(true);
    try {
      const r = await appeler<ResultatVersement>(chemin, { methode: 'POST', corps });
      setAvis({ ok: r.statut !== 'EN_ATTENTE', texte: `${STATUTS[r.statut]}. ${r.note ?? ''}` });
    } catch (e) {
      setAvis({ ok: false, texte: messageErreur(e) });
    }
    await Promise.all([recharger(), surChangement()]);
    setEnvoi(false);
  }

  function cloturer(v: VersementAdmin, effectue: boolean) {
    const note = demanderTexte(
      effectue
        ? 'Tu as vu dans SasPay que cet argent est bien parti ? Écris la référence :'
        : 'Tu as vérifié dans SasPay que cet argent n’est PAS parti ? Il pourra être versé de nouveau. Explique :',
    );
    if (note) void agir(`/admin/versements/${v.id}/cloturer`, { effectue, note });
  }

  return (
    <>
      <Message avis={avis} />
      <Etat erreur={erreur} charge={!!donnees} vide={donnees?.donnees.length === 0 && 'Aucun versement.'} />
      <div className="liste">
        {donnees?.donnees.map((v) => (
          <article key={v.id} className="carte ligne">
            <header>
              <h3>
                {v.beneficiaire.prenom} {v.beneficiaire.nom}
              </h3>
              <span className={`pastille ${CLASSES[v.statut]}`}>{STATUTS[v.statut]}</span>
              <span className="discret">
                {v.type.toLowerCase()} · {v.manuel ? 'payé à la main' : `${OPERATEURS[v.moyenPaiement]} ${v.telephone}`} ·{' '}
                {dateHeure(v.dateCreation)} · par {v.administrateur.prenom} {v.administrateur.nom}
              </span>
              <span className="espace" />
              <strong>{prix(v.montant)}</strong>
            </header>
            {(v.note || v.referenceFournisseur) && (
              <p className="discret">{[v.note, v.referenceFournisseur].filter(Boolean).join(' · ')}</p>
            )}
            {(v.statut === 'EN_ATTENTE' || v.statut === 'ENVOYE') && (
              <div className="attribution">
                {v.relancable && (
                  <button type="button" disabled={envoi} onClick={() => void agir(`/admin/versements/${v.id}/relancer`)}>
                    Relancer
                  </button>
                )}
                <button type="button" disabled={envoi} onClick={() => cloturer(v, true)}>
                  L’argent est parti…
                </button>
                <button type="button" disabled={envoi} onClick={() => cloturer(v, false)}>
                  L’argent n’est pas parti…
                </button>
              </div>
            )}
          </article>
        ))}
      </div>
      {donnees && <Pages pagination={donnees.pagination} surPage={setPage} />}
    </>
  );
}
