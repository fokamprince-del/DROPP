'use client';

import type { PageAdmin, StatutCompteAdmin, UtilisateurAdmin } from '@dropp/contrats';
import { useState } from 'react';

import { appeler } from '@/lib/api';
import { Cadre } from '@/lib/cadre';
import {
  type Avis,
  demanderTexte,
  Etat,
  jour,
  Message,
  messageErreur,
  Onglets,
  Pages,
  useDonnees,
} from '@/lib/outils';
import { aLeRole, type ProfilAdmin } from '@/lib/session';

const STATUTS: Record<StatutCompteAdmin | 'TOUS', string> = {
  TOUS: 'Tous',
  ACTIF: 'Actifs',
  EN_ATTENTE_VERIFICATION: 'Non vérifiés',
  SUSPENDU_TEMP: 'Suspendus',
  SUSPENDU_DEF: 'Bannis',
  SUPPRIME: 'Supprimés',
};

export default function PageUtilisateurs() {
  return (
    <Cadre titre="Utilisateurs" roles={['SUPER_ADMIN', 'MODERATEUR']}>
      {(profil) => <Utilisateurs profil={profil} />}
    </Cadre>
  );
}

function Utilisateurs({ profil }: { profil: ProfilAdmin }) {
  const superAdmin = aLeRole(profil, 'SUPER_ADMIN');
  const [statut, setStatut] = useState<StatutCompteAdmin | 'TOUS'>('TOUS');
  const [saisie, setSaisie] = useState('');
  const [recherche, setRecherche] = useState('');
  const [page, setPage] = useState(1);
  const [avis, setAvis] = useState<Avis>(null);
  const [envoi, setEnvoi] = useState(false);
  const requete = new URLSearchParams({ page: String(page) });
  if (statut !== 'TOUS') requete.set('statut', statut);
  if (recherche) requete.set('recherche', recherche);
  const { donnees, erreur, recharger } = useDonnees<PageAdmin<UtilisateurAdmin>>(`/admin/utilisateurs?${requete}`);

  async function agir(chemin: string, corps: unknown, reussite: string) {
    setEnvoi(true);
    setAvis(null);
    try {
      await appeler(chemin, { methode: 'POST', corps });
      setAvis({ ok: true, texte: reussite });
      await recharger();
    } catch (e) {
      setAvis({ ok: false, texte: messageErreur(e) });
    } finally {
      setEnvoi(false);
    }
  }

  function changerStatut(u: UtilisateurAdmin, nouveauStatut: StatutCompteAdmin, verbe: string) {
    const raison = demanderTexte(`${verbe} ${u.prenom} ${u.nom} : pour quelle raison ?`);
    if (raison) void agir(`/admin/utilisateurs/${u.id}/statut`, { nouveauStatut, raison }, 'Compte mis à jour.');
  }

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
          placeholder="Nom, téléphone ou email"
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
      <Message avis={avis} />
      <Etat erreur={erreur} charge={!!donnees} vide={donnees?.donnees.length === 0 && 'Aucun compte.'} />
      {donnees && donnees.donnees.length > 0 && (
        <div className="carte defile">
          <table>
            <thead>
              <tr>
                <th>Nom</th>
                <th>Contact</th>
                <th>Inscrit le</th>
                <th>Profil</th>
                <th>Statut</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {donnees.donnees.map((u) => (
                <tr key={u.id}>
                  <td>
                    {u.prenom} {u.nom}
                  </td>
                  <td>
                    {u.telephone}
                    {u.email && <div className="discret">{u.email}</div>}
                  </td>
                  <td>{jour(u.dateInscription)}</td>
                  <td>{[u.vendeur && 'Vendeur', ...u.roles].filter(Boolean).join(', ') || 'Client'}</td>
                  <td>{STATUTS[u.statutCompte]}</td>
                  <td className="actions">
                    {u.id !== profil.id && u.statutCompte === 'ACTIF' && (
                      <>
                        <button
                          type="button"
                          disabled={envoi}
                          onClick={() => changerStatut(u, 'SUSPENDU_TEMP', 'Suspendre')}
                        >
                          Suspendre
                        </button>
                        {superAdmin && u.telephone && (
                          <button
                            type="button"
                            disabled={envoi}
                            onClick={() => {
                              if (window.confirm(`Donner l’espace livreur à ${u.prenom} ${u.nom} ?`)) {
                                void agir('/admin/livreurs', { telephone: u.telephone }, 'Livreur ajouté.');
                              }
                            }}
                          >
                            Rendre livreur
                          </button>
                        )}
                      </>
                    )}
                    {u.statutCompte === 'SUSPENDU_TEMP' && (
                      <button type="button" disabled={envoi} onClick={() => changerStatut(u, 'ACTIF', 'Réactiver')}>
                        Réactiver
                      </button>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
      {donnees && <Pages pagination={donnees.pagination} surPage={setPage} />}
    </div>
  );
}
