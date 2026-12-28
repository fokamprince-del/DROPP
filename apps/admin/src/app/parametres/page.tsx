'use client';

import type { ParametreAdmin } from '@dropp/contrats';
import { useState } from 'react';

import { appeler } from '@/lib/api';
import { Cadre } from '@/lib/cadre';
import { type Avis, Etat, Message, messageErreur, useDonnees } from '@/lib/outils';
import { aLeRole } from '@/lib/session';

export default function PageParametres() {
  return (
    <Cadre titre="Paramètres">
      {(profil) => <Parametres modifiable={aLeRole(profil, 'SUPER_ADMIN', 'GESTIONNAIRE_FINANCIER')} />}
    </Cadre>
  );
}

function Parametres({ modifiable }: { modifiable: boolean }) {
  const { donnees, erreur, recharger } = useDonnees<ParametreAdmin[]>('/admin/parametres');
  return (
    <div className="contenu">
      <p className="discret">Une modification s’applique aux prochaines commandes, pas à celles déjà passées.</p>
      <Etat erreur={erreur} charge={!!donnees} />
      <div className="liste">
        {donnees?.map((p) => (
          <Parametre key={`${p.cle}:${p.valeur}`} parametre={p} modifiable={modifiable} surChangement={recharger} />
        ))}
      </div>
    </div>
  );
}

/** Un taux se lit et se saisit en pourcentage ; l'API garde une fraction. */
function Parametre({
  parametre: p,
  modifiable,
  surChangement,
}: {
  parametre: ParametreAdmin;
  modifiable: boolean;
  surChangement: () => Promise<void>;
}) {
  const taux = p.type === 'taux';
  const affiche = (v: number) => (taux ? Number((v * 100).toFixed(2)) : v);
  const [saisie, setSaisie] = useState(String(affiche(p.valeur)));
  const [envoi, setEnvoi] = useState(false);
  const [avis, setAvis] = useState<Avis>(null);
  const nombre = Number(saisie);
  const valeur = taux ? Number((nombre / 100).toFixed(4)) : nombre;
  const valide = saisie.trim() !== '' && Number.isFinite(valeur) && valeur >= p.min && valeur <= p.max;

  async function enregistrer(e: React.FormEvent) {
    e.preventDefault();
    if (!window.confirm(`Passer de ${affiche(p.valeur)} à ${affiche(valeur)}${taux ? ' %' : ''} ?`)) return;
    setEnvoi(true);
    try {
      await appeler(`/admin/parametres/${encodeURIComponent(p.cle)}`, { methode: 'PUT', corps: { valeur } });
      await surChangement();
    } catch (err) {
      setAvis({ ok: false, texte: messageErreur(err) });
      setEnvoi(false);
    }
  }

  return (
    <form className="carte ligne" onSubmit={enregistrer}>
      <label htmlFor={p.cle}>{p.description}</label>
      <div className="barre">
        <input
          id={p.cle}
          type="number"
          step={taux ? 0.01 : 1}
          min={affiche(p.min)}
          max={affiche(p.max)}
          value={saisie}
          disabled={!modifiable || envoi}
          onChange={(e) => setSaisie(e.target.value)}
        />
        {taux && <span>%</span>}
        <button type="submit" disabled={!modifiable || envoi || !valide || valeur === p.valeur}>
          Enregistrer
        </button>
        <span className="discret">
          Par défaut : {affiche(p.valeurParDefaut)}
          {taux && ' %'} · de {affiche(p.min)} à {affiche(p.max)}
        </span>
      </div>
      <Message avis={avis} />
    </form>
  );
}
