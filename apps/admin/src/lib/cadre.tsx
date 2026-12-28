'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';

import { aLeRole, type ProfilAdmin, type RoleAdmin, useProfilRequis, useSession } from './session';

const MODERATION: RoleAdmin[] = ['SUPER_ADMIN', 'MODERATEUR'];
const FINANCE: RoleAdmin[] = ['SUPER_ADMIN', 'GESTIONNAIRE_FINANCIER'];
const TOUS: RoleAdmin[] = ['SUPER_ADMIN', 'MODERATEUR', 'GESTIONNAIRE_FINANCIER'];

/** Mêmes rôles que les routes de l'API : elle seule fait autorité. */
const MENU: { chemin: string; libelle: string; roles: RoleAdmin[] }[] = [
  { chemin: '/', libelle: 'Tableau de bord', roles: TOUS },
  { chemin: '/commandes/', libelle: 'Commandes', roles: FINANCE },
  { chemin: '/missions/', libelle: 'Missions', roles: FINANCE },
  { chemin: '/versements/', libelle: 'Versements', roles: FINANCE },
  { chemin: '/kyc/', libelle: 'KYC vendeurs', roles: MODERATION },
  { chemin: '/moderation/', libelle: 'Modération', roles: MODERATION },
  { chemin: '/utilisateurs/', libelle: 'Utilisateurs', roles: MODERATION },
  { chemin: '/parametres/', libelle: 'Paramètres', roles: TOUS },
];

/** En-tête, menu et contrôle d'accès communs à toutes les pages. */
export function Cadre({
  titre,
  roles = TOUS,
  children,
}: {
  titre: string;
  roles?: RoleAdmin[];
  children: (profil: ProfilAdmin) => React.ReactNode;
}) {
  const profil = useProfilRequis();
  const { seDeconnecter } = useSession();
  const chemin = usePathname();
  if (!profil) return <p className="chargement">Chargement…</p>;
  const normalise = chemin.endsWith('/') ? chemin : `${chemin}/`;
  return (
    <>
      <header className="entete">
        <strong>DROPP</strong>
        <h1>{titre}</h1>
        <span className="espace" />
        <span>
          {profil.prenom} {profil.nom}
        </span>
        <button type="button" onClick={() => void seDeconnecter()}>
          Se déconnecter
        </button>
      </header>
      <nav className="menu" aria-label="Pages">
        {MENU.filter((m) => aLeRole(profil, ...m.roles)).map((m) => (
          <Link key={m.chemin} href={m.chemin} aria-current={normalise === m.chemin ? 'page' : undefined}>
            {m.libelle}
          </Link>
        ))}
      </nav>
      <main>
        {aLeRole(profil, ...roles) ? (
          children(profil)
        ) : (
          <p className="chargement">Ton rôle ne donne pas accès à cette page.</p>
        )}
      </main>
    </>
  );
}
