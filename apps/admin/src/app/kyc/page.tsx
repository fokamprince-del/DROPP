'use client';

import type { DossierKycDetail, DossierKycResume, PageAdmin, StatutDossierKyc } from '@dropp/contrats';
import { useState } from 'react';

import { appeler } from '@/lib/api';
import { Cadre } from '@/lib/cadre';
import {
  type Avis,
  dateHeure,
  demanderTexte,
  Etat,
  jour,
  Message,
  messageErreur,
  Onglets,
  Pages,
  useDonnees,
} from '@/lib/outils';

const STATUTS: Record<StatutDossierKyc, string> = {
  EN_ATTENTE_REVUE_ADMIN: 'À décider',
  EN_COURS_VERIFICATION: 'Vérification en cours',
  EN_ATTENTE: 'Non soumis',
  VALIDE: 'Validés',
  REJETE: 'Rejetés',
};
const DOCUMENTS: Record<string, string> = {
  CNI_RECTO: 'CNI, recto',
  CNI_VERSO: 'CNI, verso',
  PHOTO_FACIALE: 'Selfie',
};

export default function PageKyc() {
  return (
    <Cadre titre="KYC vendeurs" roles={['SUPER_ADMIN', 'MODERATEUR']}>
      {() => <Kyc />}
    </Cadre>
  );
}

function Kyc() {
  const [statut, setStatut] = useState<StatutDossierKyc>('EN_ATTENTE_REVUE_ADMIN');
  const [page, setPage] = useState(1);
  const [ouvert, setOuvert] = useState<string | null>(null);
  const [avis, setAvis] = useState<Avis>(null);
  const { donnees, erreur, recharger } = useDonnees<PageAdmin<DossierKycResume>>(
    `/admin/kyc?statut=${statut}&page=${page}`,
  );
  return (
    <div className="contenu">
      <Onglets
        choix={STATUTS}
        valeur={statut}
        surChoix={(s) => {
          setStatut(s);
          setPage(1);
          setOuvert(null);
        }}
      />
      <Message avis={avis} />
      <Etat erreur={erreur} charge={!!donnees} vide={donnees?.donnees.length === 0 && 'Aucun dossier.'} />
      <div className="liste">
        {donnees?.donnees.map((d) => (
          <article key={d.id} className="carte ligne">
            <header>
              <h3>
                {d.vendeur.utilisateur.prenom} {d.vendeur.utilisateur.nom}
              </h3>
              <span className="discret">
                {d.vendeur.utilisateur.telephone} · soumis {dateHeure(d.dateSoumission)}
              </span>
              <span className="espace" />
              <button type="button" onClick={() => setOuvert(ouvert === d.id ? null : d.id)}>
                {ouvert === d.id ? 'Fermer' : 'Ouvrir'}
              </button>
            </header>
            {ouvert === d.id && (
              <Dossier
                id={d.id}
                surDecision={(a) => {
                  setAvis(a);
                  setOuvert(null);
                  void recharger();
                }}
              />
            )}
          </article>
        ))}
      </div>
      {donnees && <Pages pagination={donnees.pagination} surPage={setPage} />}
    </div>
  );
}

function Dossier({ id, surDecision }: { id: string; surDecision: (a: Avis) => void }) {
  const { donnees: d, erreur } = useDonnees<DossierKycDetail>(`/admin/kyc/${id}`);
  const [envoi, setEnvoi] = useState(false);
  const [avis, setAvis] = useState<Avis>(null);
  if (!d) return <Etat erreur={erreur} charge={false} />;

  async function decider(decision: 'VALIDE' | 'REJETE') {
    let motifRejet: string | undefined;
    if (decision === 'REJETE') {
      const motif = demanderTexte('Motif du rejet (affiché au vendeur) :', 5);
      if (!motif) return;
      motifRejet = motif;
    } else if (!window.confirm('Valider cette identité ? Le vendeur pourra vendre.')) {
      return;
    }
    setEnvoi(true);
    try {
      const r = await appeler<{ message: string }>(`/admin/kyc/${id}/decision`, {
        methode: 'POST',
        corps: { decision, motifRejet },
      });
      surDecision({ ok: true, texte: r.message });
    } catch (e) {
      setAvis({ ok: false, texte: messageErreur(e) });
      setEnvoi(false);
    }
  }

  const infos: [string, string | null][] = [
    ['Nom', d.nomLegal],
    ['Prénom', d.prenomLegal],
    ['Numéro CNI', d.numeroCni],
    ['Naissance', `${jour(d.dateNaissance)}${d.lieuNaissance ? ` à ${d.lieuNaissance}` : ''}`],
    ['Délivrée le', jour(d.dateEtablissement)],
    ['Expire le', jour(d.dateExpiration)],
    ['Ressemblance du visage', d.scoreFaceMatch === null ? '—' : `${Math.round(Number(d.scoreFaceMatch))} / 100`],
  ];
  return (
    <>
      <div className="photos">
        {d.documents.map((doc) => (
          <a key={doc.id} href={doc.urlConsultation} target="_blank" rel="noreferrer">
            {/* URL signée valable 5 minutes : pas d'optimisation ni de cache. */}
            <img
              src={doc.urlConsultation}
              alt={DOCUMENTS[doc.typeDocument] ?? doc.typeDocument}
              referrerPolicy="no-referrer"
            />
            <span className="discret">{DOCUMENTS[doc.typeDocument] ?? doc.typeDocument}</span>
          </a>
        ))}
      </div>
      <dl className="infos">
        {infos.map(([cle, valeur]) => (
          <div key={cle}>
            <dt>{cle}</dt>
            <dd>{valeur || '—'}</dd>
          </div>
        ))}
      </dl>
      {d.revues.map((r) => (
        <p key={r.dateRevue} className="discret">
          {dateHeure(r.dateRevue)} · {r.administrateur.prenom} {r.administrateur.nom} : {r.statut.toLowerCase()}
          {r.commentaire && ` (${r.commentaire})`}
        </p>
      ))}
      <Message avis={avis} />
      {d.statut === 'EN_ATTENTE_REVUE_ADMIN' && (
        <div className="attribution">
          <button type="button" className="principal" disabled={envoi} onClick={() => void decider('VALIDE')}>
            Valider
          </button>
          <button type="button" className="danger" disabled={envoi} onClick={() => void decider('REJETE')}>
            Rejeter…
          </button>
        </div>
      )}
    </>
  );
}
