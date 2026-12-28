'use client';

import type { LivreurAdmin, MissionAdmin, PageMissionsAdmin, StatutMission } from '@dropp/contrats';
import { useCallback, useEffect, useState } from 'react';

import { appeler } from '@/lib/api';
import { Cadre } from '@/lib/cadre';
import { aLeRole, type ProfilAdmin } from '@/lib/session';

const LIBELLES_STATUT: Record<StatutMission, string> = {
  A_ATTRIBUER: 'À attribuer',
  ATTRIBUEE: 'Attribuée',
  EN_COLLECTE: 'En collecte',
  AU_HUB: 'Au hub',
  EN_REMISE: 'En remise',
  LIVREE: 'Livrée',
  ANNULEE: 'Annulée',
};

const CLASSE_STATUT: Partial<Record<StatutMission, string>> = {
  A_ATTRIBUER: 'attente',
  LIVREE: 'succes',
  ANNULEE: 'erreur-p',
};

const CRENEAUX: Record<string, string> = {
  MATIN: 'Matin',
  APRES_MIDI: 'Après-midi',
  SOIR: 'Soir',
};

const ONGLETS: (StatutMission | 'TOUTES')[] = [
  'A_ATTRIBUER',
  'ATTRIBUEE',
  'EN_COLLECTE',
  'AU_HUB',
  'EN_REMISE',
  'LIVREE',
  'TOUTES',
];

const TERMINEES: StatutMission[] = ['LIVREE', 'ANNULEE'];
const RAFRAICHISSEMENT_MS = 60_000;
const LIMITE = 20;

const formatPrix = new Intl.NumberFormat('fr-FR', { maximumFractionDigits: 0 });
const prix = (montant: number) => `${formatPrix.format(montant)} FCFA`;
const date = (iso: string) =>
  new Date(iso).toLocaleString('fr-FR', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' });

export default function PageMissions() {
  return (
    <Cadre titre="Missions de livraison" roles={['SUPER_ADMIN', 'GESTIONNAIRE_FINANCIER']}>
      {(profil) => <Missions profil={profil} />}
    </Cadre>
  );
}

function Missions({ profil }: { profil: ProfilAdmin }) {
  const peutAttribuer = aLeRole(profil, 'SUPER_ADMIN');
  const [onglet, setOnglet] = useState<StatutMission | 'TOUTES'>('A_ATTRIBUER');
  const [page, setPage] = useState(1);
  const [missions, setMissions] = useState<PageMissionsAdmin | null>(null);
  const [livreurs, setLivreurs] = useState<LivreurAdmin[]>([]);
  const [erreur, setErreur] = useState<string | null>(null);
  const [majLe, setMajLe] = useState<Date | null>(null);

  const charger = useCallback(async () => {
    const filtre = onglet === 'TOUTES' ? '' : `&statut=${onglet}`;
    try {
      const [m, l] = await Promise.all([
        appeler<PageMissionsAdmin>(`/admin/missions?page=${page}&limite=${LIMITE}${filtre}`),
        appeler<LivreurAdmin[]>('/admin/livreurs'),
      ]);
      setMissions(m);
      setLivreurs(l);
      setErreur(null);
      setMajLe(new Date());
    } catch (e) {
      setErreur(e instanceof Error ? e.message : 'Chargement impossible.');
    }
  }, [onglet, page]);

  useEffect(() => {
    void charger();
    const minuteur = setInterval(() => void charger(), RAFRAICHISSEMENT_MS);
    return () => clearInterval(minuteur);
  }, [charger]);

  const actifs = livreurs
    .filter((l) => l.statut === 'ACTIF')
    .sort((a, b) => Number(b.enService) - Number(a.enService) || a.missionsEnCours - b.missionsEnCours);

  return (
    <div className="page">
      <section>
        <div className="barre">
          {ONGLETS.map((o) => (
            <button
              key={o}
              type="button"
              className="onglet"
              aria-pressed={onglet === o}
              onClick={() => {
                setOnglet(o);
                setPage(1);
                setMissions(null);
              }}
            >
              {o === 'TOUTES' ? 'Toutes' : LIBELLES_STATUT[o]}
            </button>
          ))}
          <span className="espace" />
          {majLe && <span className="discret">Mis à jour à {majLe.toLocaleTimeString('fr-FR')}</span>}
          <button type="button" onClick={() => void charger()}>
            Actualiser
          </button>
        </div>

        {erreur && (
          <p className="erreur" role="alert">
            {erreur}
          </p>
        )}

        {!missions ? (
          !erreur && <p className="chargement">Chargement…</p>
        ) : missions.donnees.length === 0 ? (
          <div className="carte vide">
            {onglet === 'A_ATTRIBUER' ? 'Aucune mission en attente de livreur.' : 'Aucune mission.'}
          </div>
        ) : (
          <>
            <div className="liste">
              {missions.donnees.map((m) => (
                <CarteMission
                  key={m.id}
                  mission={m}
                  livreurs={actifs}
                  peutAttribuer={peutAttribuer}
                  apresAttribution={charger}
                />
              ))}
            </div>
            {missions.pagination.pages > 1 && (
              <div className="pagination">
                <button type="button" disabled={page <= 1} onClick={() => setPage(page - 1)}>
                  Précédent
                </button>
                <span className="discret">
                  Page {missions.pagination.page} / {missions.pagination.pages} · {missions.pagination.total} missions
                </span>
                <button
                  type="button"
                  disabled={page >= missions.pagination.pages}
                  onClick={() => setPage(page + 1)}
                >
                  Suivant
                </button>
              </div>
            )}
          </>
        )}
      </section>

      <Livreurs livreurs={livreurs} peutCreer={peutAttribuer} apresCreation={charger} />
    </div>
  );
}

function CarteMission({
  mission,
  livreurs,
  peutAttribuer,
  apresAttribution,
}: {
  mission: MissionAdmin;
  livreurs: LivreurAdmin[];
  peutAttribuer: boolean;
  apresAttribution: () => Promise<void>;
}) {
  const [choix, setChoix] = useState('');
  const [envoi, setEnvoi] = useState(false);
  const [message, setMessage] = useState<{ ok: boolean; texte: string } | null>(null);

  const { commande } = mission;
  const adresse = commande.adresseLivraison;
  const terminee = TERMINEES.includes(mission.statut);
  const colis = mission.arrets.reduce((n, a) => n + a.colis, 0);
  const livreurActuel = mission.livreur
    ? `${mission.livreur.utilisateur.prenom} ${mission.livreur.utilisateur.nom}`
    : null;

  async function attribuer() {
    const livreur = livreurs.find((l) => l.id === choix);
    if (!livreur) return;
    if (
      livreurActuel &&
      !window.confirm(`Retirer la mission à ${livreurActuel} et la confier à ${livreur.prenom} ${livreur.nom} ?`)
    ) {
      return;
    }
    setEnvoi(true);
    setMessage(null);
    try {
      await appeler(`/admin/missions/${mission.id}/attribuer`, {
        methode: 'POST',
        corps: { livreurId: livreur.id },
      });
      setMessage({ ok: true, texte: `Attribuée à ${livreur.prenom} ${livreur.nom}.` });
      setChoix('');
      await apresAttribution();
    } catch (e) {
      setMessage({ ok: false, texte: e instanceof Error ? e.message : 'Attribution impossible.' });
    } finally {
      setEnvoi(false);
    }
  }

  return (
    <article className="carte mission">
      <header>
        <h3>#{mission.commandeId.slice(0, 8).toUpperCase()}</h3>
        <span className={`pastille ${CLASSE_STATUT[mission.statut] ?? ''}`}>{LIBELLES_STATUT[mission.statut]}</span>
        <span className="discret">
          Créée {date(mission.dateCreation)}
          {commande.creneauLivraison && ` · Créneau : ${CRENEAUX[commande.creneauLivraison] ?? commande.creneauLivraison}`}
        </span>
      </header>

      <div className="colonnes">
        <div className="bloc">
          <h4>
            Collecte · {mission.arrets.length} boutique{mission.arrets.length > 1 ? 's' : ''} · {colis} colis
          </h4>
          {mission.arrets.length === 0 ? (
            <span className="discret">Aucune vente confirmée.</span>
          ) : (
            <ul>
              {mission.arrets.map((a) => (
                <li key={a.sousCommandeId}>
                  <strong>{a.boutique}</strong>
                  {(a.quartier || a.ville) && ` — ${[a.quartier, a.ville].filter(Boolean).join(', ')}`}
                  {a.telephone && <span className="discret"> · {a.telephone}</span>}
                  <span className="discret"> · {a.colis} colis</span>
                </li>
              ))}
            </ul>
          )}
        </div>

        <div className="bloc">
          <h4>Remise</h4>
          <div>
            {commande.client.prenom} {commande.client.nom}
            {commande.client.telephone && <span className="discret"> · {commande.client.telephone}</span>}
          </div>
          {adresse ? (
            <div>
              {[adresse.lieu, adresse.quartier, adresse.ville].filter(Boolean).join(', ')}
              {adresse.indications && <div className="discret">{adresse.indications}</div>}
            </div>
          ) : (
            <span className="discret">Adresse non renseignée.</span>
          )}
        </div>

        <div className="bloc">
          <h4>Livreur</h4>
          <div>{livreurActuel ?? <span className="discret">Aucun</span>}</div>
          {mission.dateAttribution && <div className="discret">Attribuée {date(mission.dateAttribution)}</div>}
          {mission.dateLivraison && <div className="discret">Livrée {date(mission.dateLivraison)}</div>}
          {mission.montantLivreur !== null && <div className="discret">Gain : {prix(mission.montantLivreur)}</div>}
          {mission.tentativesCode > 0 && !terminee && (
            <div className="discret">Codes erronés : {mission.tentativesCode} / 5</div>
          )}
        </div>
      </div>

      {peutAttribuer && !terminee && (
        <div className="attribution">
          <select
            value={choix}
            onChange={(e) => setChoix(e.target.value)}
            aria-label="Livreur"
            disabled={envoi || livreurs.length === 0}
          >
            <option value="">{livreurs.length === 0 ? 'Aucun livreur actif' : 'Choisir un livreur…'}</option>
            {livreurs
              .filter((l) => l.id !== mission.livreur?.id)
              .map((l) => (
                <option key={l.id} value={l.id}>
                  {l.prenom} {l.nom} — {l.enService ? 'en service' : 'hors service'}, {l.missionsEnCours} en cours
                </option>
              ))}
          </select>
          <button type="button" className="principal" disabled={!choix || envoi} onClick={() => void attribuer()}>
            {envoi ? 'Envoi…' : livreurActuel ? 'Réattribuer' : 'Attribuer'}
          </button>
          {livreurActuel && (
            <span className="discret">Réattribuer remet à zéro les essais du code de remise.</span>
          )}
          {message && <span className={`message ${message.ok ? 'ok' : 'erreur'}`}>{message.texte}</span>}
        </div>
      )}
      {!peutAttribuer && !terminee && (
        <p className="discret">Seul un super administrateur peut attribuer une mission.</p>
      )}
    </article>
  );
}

function Livreurs({
  livreurs,
  peutCreer,
  apresCreation,
}: {
  livreurs: LivreurAdmin[];
  peutCreer: boolean;
  apresCreation: () => Promise<void>;
}) {
  const [telephone, setTelephone] = useState('');
  const [envoi, setEnvoi] = useState(false);
  const [message, setMessage] = useState<{ ok: boolean; texte: string } | null>(null);

  async function creer(e: React.FormEvent) {
    e.preventDefault();
    setEnvoi(true);
    setMessage(null);
    try {
      await appeler('/admin/livreurs', { methode: 'POST', corps: { telephone: telephone.trim() } });
      setMessage({ ok: true, texte: 'Livreur ajouté. Il verra son espace à la prochaine ouverture de l’app.' });
      setTelephone('');
      await apresCreation();
    } catch (err) {
      setMessage({ ok: false, texte: err instanceof Error ? err.message : 'Ajout impossible.' });
    } finally {
      setEnvoi(false);
    }
  }

  return (
    <aside className="carte livreurs">
      <h2>Livreurs</h2>
      {livreurs.length === 0 ? (
        <span className="discret">Aucun livreur pour l’instant.</span>
      ) : (
        <ul>
          {livreurs.map((l) => (
            <li key={l.id}>
              <span>
                {l.prenom} {l.nom}
                {l.telephone && <div className="discret">{l.telephone}</div>}
                <div className="discret">{l.enService ? 'En service' : 'Hors service'}</div>
              </span>
              {l.statut === 'ACTIF' ? (
                <span className="pastille">{l.missionsEnCours} en cours</span>
              ) : (
                <span className="pastille erreur-p">Suspendu</span>
              )}
            </li>
          ))}
        </ul>
      )}
      {peutCreer && (
        <form onSubmit={creer}>
          <label className="discret" htmlFor="tel-livreur">
            Ajouter un livreur (compte DROPP déjà inscrit)
          </label>
          <input
            id="tel-livreur"
            value={telephone}
            onChange={(e) => setTelephone(e.target.value)}
            placeholder="6XX XX XX XX"
            inputMode="tel"
            required
          />
          <button type="submit" disabled={envoi || !telephone.trim()}>
            {envoi ? 'Ajout…' : 'Ajouter'}
          </button>
          {message && <span className={`message ${message.ok ? 'ok' : 'erreur'}`}>{message.texte}</span>}
        </form>
      )}
    </aside>
  );
}
