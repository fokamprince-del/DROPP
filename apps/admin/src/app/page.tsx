'use client';

import type { StatsAdmin, VersementsAFaire } from '@dropp/contrats';
import Link from 'next/link';

import { Cadre } from '@/lib/cadre';
import { Etat, prix, useDonnees } from '@/lib/outils';
import { aLeRole, type ProfilAdmin } from '@/lib/session';

export default function Accueil() {
  return <Cadre titre="Tableau de bord">{(profil) => <Tableau profil={profil} />}</Cadre>;
}

function Tableau({ profil }: { profil: ProfilAdmin }) {
  const finance = aLeRole(profil, 'SUPER_ADMIN', 'GESTIONNAIRE_FINANCIER');
  const moderation = aLeRole(profil, 'SUPER_ADMIN', 'MODERATEUR');
  const { donnees: s, erreur } = useDonnees<StatsAdmin>('/admin/stats');
  const { donnees: v } = useDonnees<VersementsAFaire>(finance ? '/admin/versements/a-faire' : null);
  if (!s) return <Etat erreur={erreur} charge={false} />;
  const aPayer = v ? [...v.vendeurs, ...v.livreurs, ...v.remboursements] : [];
  return (
    <div className="contenu">
      <h2>À traiter</h2>
      <div className="tuiles">
        {moderation && (
          <>
            <Tuile href="/kyc/" titre="Dossiers KYC" valeur={s.moderation.dossiersKycEnAttente} />
            <Tuile href="/moderation/" titre="Signalements" valeur={s.moderation.signalementsOuverts} />
          </>
        )}
        {finance && v && (
          <>
            <Tuile
              href="/versements/"
              titre="Versements à faire"
              valeur={aPayer.length}
              detail={prix(aPayer.reduce((t, l) => t + l.montant, 0))}
            />
            <Tuile href="/versements/" titre="Ventes gelées (litige)" valeur={v.geles.length} />
          </>
        )}
      </div>
      <h2>Activité</h2>
      <div className="tuiles">
        <Tuile titre="Commandes ce mois" valeur={s.commandes.ceMois} detail={`${s.commandes.total} au total`} />
        <Tuile
          titre="Nouveaux inscrits ce mois"
          valeur={s.utilisateurs.nouveauxCeMois}
          detail={`${s.utilisateurs.total} comptes`}
        />
        <Tuile titre="Vendeurs actifs" valeur={s.vendeurs.actifs} detail={`${s.vendeurs.total} au total`} />
        <Tuile titre="Produits en ligne" valeur={s.produits.publies} detail={`${s.produits.total} au total`} />
      </div>
    </div>
  );
}

function Tuile({ titre, valeur, detail, href }: { titre: string; valeur: number; detail?: string; href?: string }) {
  const corps = (
    <>
      <span className="discret">{titre}</span>
      <strong>{valeur.toLocaleString('fr-FR')}</strong>
      {detail && <span className="discret">{detail}</span>}
    </>
  );
  return href ? (
    <Link className="carte tuile" href={href}>
      {corps}
    </Link>
  ) : (
    <div className="carte tuile">{corps}</div>
  );
}
