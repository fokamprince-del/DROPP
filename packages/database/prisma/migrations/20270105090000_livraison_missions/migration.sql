-- Livraison V1 : livreurs, hub, missions, étiquettes QR par article, scans,
-- code de remise. Les livreurs sont créés par l'équipe (admin).

-- CreateEnum
CREATE TYPE "StatutLivreur" AS ENUM ('ACTIF', 'SUSPENDU');
CREATE TYPE "StatutMission" AS ENUM ('A_ATTRIBUER', 'ATTRIBUEE', 'EN_COLLECTE', 'AU_HUB', 'EN_REMISE', 'LIVREE', 'ANNULEE');
CREATE TYPE "StatutEtiquette" AS ENUM ('A_COLLECTER', 'COLLECTE', 'AU_HUB', 'A_REMETTRE', 'REMIS');
CREATE TYPE "EtapeScan" AS ENUM ('COLLECTE', 'HUB', 'REMISE');

-- CreateTable
CREATE TABLE "livreurs" (
    "id" UUID NOT NULL,
    "statut" "StatutLivreur" NOT NULL DEFAULT 'ACTIF',
    "numero_mobile_money" TEXT,
    "operateur_mobile_money" "OperateurMobileMoney",
    "date_creation" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "livreurs_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "hubs" (
    "id" UUID NOT NULL,
    "nom" TEXT NOT NULL,
    "ville" TEXT NOT NULL DEFAULT 'Douala',
    "adresse" TEXT NOT NULL,
    "actif" BOOLEAN NOT NULL DEFAULT true,
    "date_creation" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "hubs_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "missions" (
    "id" UUID NOT NULL,
    "commande_id" UUID NOT NULL,
    "hub_id" UUID NOT NULL,
    "livreur_id" UUID,
    "statut" "StatutMission" NOT NULL DEFAULT 'A_ATTRIBUER',
    "code_remise" CHAR(4) NOT NULL,
    "tentatives_code" INTEGER NOT NULL DEFAULT 0,
    "montant_livreur" DECIMAL(12,2),
    "date_creation" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "date_attribution" TIMESTAMPTZ(3),
    "date_livraison" TIMESTAMPTZ(3),
    "date_versement" TIMESTAMPTZ(3),

    CONSTRAINT "missions_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "etiquettes_colis" (
    "id" UUID NOT NULL,
    "mission_id" UUID NOT NULL,
    "sous_commande_id" UUID NOT NULL,
    "ligne_id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "statut" "StatutEtiquette" NOT NULL DEFAULT 'A_COLLECTER',
    "date_collecte" TIMESTAMPTZ(3),
    "date_hub" TIMESTAMPTZ(3),
    "date_remise" TIMESTAMPTZ(3),

    CONSTRAINT "etiquettes_colis_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "scans_colis" (
    "id" UUID NOT NULL,
    "etiquette_id" UUID NOT NULL,
    "livreur_id" UUID NOT NULL,
    "etape" "EtapeScan" NOT NULL,
    "date" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "scans_colis_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "livreurs_statut_idx" ON "livreurs"("statut");
CREATE UNIQUE INDEX "hubs_nom_key" ON "hubs"("nom");
CREATE UNIQUE INDEX "missions_commande_id_key" ON "missions"("commande_id");
CREATE INDEX "missions_livreur_id_statut_idx" ON "missions"("livreur_id", "statut");
CREATE INDEX "missions_statut_idx" ON "missions"("statut");
CREATE UNIQUE INDEX "etiquettes_colis_ligne_id_key" ON "etiquettes_colis"("ligne_id");
CREATE UNIQUE INDEX "etiquettes_colis_code_key" ON "etiquettes_colis"("code");
CREATE INDEX "etiquettes_colis_mission_id_idx" ON "etiquettes_colis"("mission_id");
CREATE INDEX "etiquettes_colis_sous_commande_id_idx" ON "etiquettes_colis"("sous_commande_id");
CREATE INDEX "scans_colis_etiquette_id_idx" ON "scans_colis"("etiquette_id");
CREATE INDEX "scans_colis_livreur_id_date_idx" ON "scans_colis"("livreur_id", "date");

-- AddForeignKey
ALTER TABLE "livreurs" ADD CONSTRAINT "livreurs_id_fkey" FOREIGN KEY ("id") REFERENCES "utilisateurs"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "missions" ADD CONSTRAINT "missions_commande_id_fkey" FOREIGN KEY ("commande_id") REFERENCES "commandes"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "missions" ADD CONSTRAINT "missions_hub_id_fkey" FOREIGN KEY ("hub_id") REFERENCES "hubs"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "missions" ADD CONSTRAINT "missions_livreur_id_fkey" FOREIGN KEY ("livreur_id") REFERENCES "livreurs"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "etiquettes_colis" ADD CONSTRAINT "etiquettes_colis_mission_id_fkey" FOREIGN KEY ("mission_id") REFERENCES "missions"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "etiquettes_colis" ADD CONSTRAINT "etiquettes_colis_sous_commande_id_fkey" FOREIGN KEY ("sous_commande_id") REFERENCES "sous_commandes"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "etiquettes_colis" ADD CONSTRAINT "etiquettes_colis_ligne_id_fkey" FOREIGN KEY ("ligne_id") REFERENCES "lignes_sous_commandes"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "scans_colis" ADD CONSTRAINT "scans_colis_etiquette_id_fkey" FOREIGN KEY ("etiquette_id") REFERENCES "etiquettes_colis"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "scans_colis" ADD CONSTRAINT "scans_colis_livreur_id_fkey" FOREIGN KEY ("livreur_id") REFERENCES "livreurs"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "missions"
  ADD CONSTRAINT chk_mission_code_remise CHECK (code_remise ~ '^[0-9]{4}$'),
  ADD CONSTRAINT chk_mission_tentatives CHECK (tentatives_code >= 0),
  ADD CONSTRAINT chk_mission_montant_livreur CHECK (montant_livreur IS NULL OR montant_livreur >= 0);

-- Hub unique de la V1.
INSERT INTO "hubs" ("id", "nom", "adresse") VALUES
  (gen_random_uuid(), 'Hub Akwa', 'Akwa, Douala');
