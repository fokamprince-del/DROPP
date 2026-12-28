'use client';

import type { CommandeAdminDetail, CommandeAdminResume, PageAdmin, StatutCommandeAdmin } from '@dropp/contrats';
import { useState } from 'react';

import { Cadre } from '@/lib/cadre';
import { dateHeure, Etat, Onglets, Pages, prix, refCourte, useDonnees } from '@/lib/outils';

const STATUTS: Record<StatutCommandeAdmin | 'TOUTES', string> = {
  TOUTES: 'Toutes',
  EN_ATTENTE_PAIEMENT: 'En attente de paiement',
  NOUVELLE: 'À confirmer',
  EN_COURS: 'En préparation',
  EXPEDIEE: 'En livraison',
  LIVREE: 'Livrées',
  ANNULEE: 'Annulées',
  EN_LITIGE: 'En litige',
};
const ETAPES: Record<string, string> = { COLLECTE: 'Collecte', HUB: 'Hub', REMISE: 'Remise' };
const SEQUESTRE = { BLOQUE: 'Argent bloqué', LIBERE: 'Argent libéré', REMBOURSE: 'Client à rembourser ou remboursé' };

export default function PageCommandes() {
  return (
    <Cadre titre="Commandes" roles={['SUPER_ADMIN', 'GESTIONNAIRE_FINANCIER']}>
      {() => <Commandes />}
    </Cadre>
  );
}

function Commandes() {
  const [statut, setStatut] = useState<StatutCommandeAdmin | 'TOUTES'>('TOUTES');
  const [saisie, setSaisie] = useState('');
  const [recherche, setRecherche] = useState('');
  const [page, setPage] = useState(1);
  const [ouverte, setOuverte] = useState<string | null>(null);
  const requete = new URLSearchParams({ page: String(page) });
  if (statut !== 'TOUTES') requete.set('statut', statut);
  if (recherche) requete.set('recherche', recherche);
  const { donnees, erreur } = useDonnees<PageAdmin<CommandeAdminResume>>(`/admin/commandes?${requete}`);
  return (
    <div className="contenu">
      <form
        className="barre"
        onSubmit={(e) => {
          e.preventDefault();
          setRecherche(saisie.trim());
          setPage(1);
        }}
      >
        <input
          type="search"
          aria-label="Rechercher"
          placeholder="Client, téléphone ou boutique"
          value={saisie}
          onChange={(e) => setSaisie(e.target.value)}
        />
        <button type="submit">Rechercher</button>
      </form>
      <Onglets
        choix={STATUTS}
        valeur={statut}
        surChoix={(s) => {
          setStatut(s);
          setPage(1);
        }}
      />
      <Etat erreur={erreur} charge={!!donnees} vide={donnees?.donnees.length === 0 && 'Aucune commande.'} />
      <div className="liste">
        {donnees?.donnees.map((c) => (
          <article key={c.id} className="carte ligne">
            <header>
              <h3>{refCourte(c.id)}</h3>
              <span className="pastille">{STATUTS[c.statut]}</span>
              <span>
                {c.client.prenom} {c.client.nom}
              </span>
              <span className="discret">
                {c.boutiques.join(', ')} · {dateHeure(c.dateCreation)}
              </span>
              <span className="espace" />
              <strong>{prix(c.montantTotal)}</strong>
              <button type="button" onClick={() => setOuverte(ouverte === c.id ? null : c.id)}>
                {ouverte === c.id ? 'Fermer' : 'Détail'}
              </button>
            </header>
            {ouverte === c.id && <Detail id={c.id} />}
          </article>
        ))}
      </div>
      {donnees && <Pages pagination={donnees.pagination} surPage={setPage} />}
    </div>
  );
}

function Detail({ id }: { id: string }) {
  const { donnees: c, erreur } = useDonnees<CommandeAdminDetail>(`/admin/commandes/${id}`);
  if (!c) return <Etat erreur={erreur} charge={false} />;
  return (
    <>
      <div className="colonnes">
        <div className="bloc">
          <h4>Client</h4>
          {c.client.telephone}
          {c.adresse && (
            <div>
              {[c.adresse.lieu, c.adresse.quartier, c.adresse.ville].filter(Boolean).join(', ')}
              {c.adresse.indications && <div className="discret">{c.adresse.indications}</div>}
            </div>
          )}
        </div>
        <div className="bloc">
          <h4>Paiements</h4>
          {c.paiements.length === 0 && <span className="discret">Aucun</span>}
          {c.paiements.map((p) => (
            <div key={p.id}>
              {p.moyenPaiement === 'MOBILE_MONEY_ORANGE' ? 'Orange' : 'MTN'} {p.telephone} : {p.statut.toLowerCase()}
              <div className="discret">
                {dateHeure(p.dateCreation)}
                {p.referenceExterne && ` · ${p.referenceExterne}`}
              </div>
            </div>
          ))}
        </div>
        <div className="bloc">
          <h4>Livraison · {prix(c.fraisLivraison)}</h4>
          {c.mission ? (
            <>
              {c.mission.livreur
                ? `${c.mission.livreur.prenom} ${c.mission.livreur.nom} · ${c.mission.livreur.telephone ?? ''}`
                : 'Pas encore attribuée : voir la page Missions.'}
            </>
          ) : (
            <span className="discret">Pas encore de mission</span>
          )}
        </div>
      </div>
      {c.ventes.map((v) => (
        <section key={v.id} className="vente">
          <h4>
            {v.boutique} · {STATUTS[v.statut]}
          </h4>
          <p className="discret">
            Articles {prix(v.sousTotal)} · commission {prix(v.commission)} · net vendeur {prix(v.net)}
            {v.sequestre && ` · ${SEQUESTRE[v.sequestre.statut]}`}
            {v.sequestre?.statut === 'BLOQUE' &&
              v.sequestre.dateLiberationPrevue &&
              ` jusqu’au ${dateHeure(v.sequestre.dateLiberationPrevue)}`}
          </p>
          {v.motifRefus && <p className="erreur">Refusée : {v.motifRefus}</p>}
          {v.litiges.map((l) => (
            <p key={l.id} className="erreur">
              Litige {l.statut.toLowerCase()} ({dateHeure(l.dateCreation)}) : {l.motif}
            </p>
          ))}
          <ul>
            {v.articles.map((a) => (
              <li key={a.id}>
                {a.quantite} × {a.nom} ({prix(a.prixUnitaire)})
                {a.etiquette && (
                  <span className="discret">
                    {' '}
                    · {a.etiquette.code} ·{' '}
                    {a.etiquette.scans.length === 0
                      ? 'aucun scan'
                      : a.etiquette.scans
                          .map((s) => `${ETAPES[s.etape] ?? s.etape} ${dateHeure(s.date)} (${s.livreur})`)
                          .join(' → ')}
                  </span>
                )}
              </li>
            ))}
          </ul>
        </section>
      ))}
    </>
  );
}
