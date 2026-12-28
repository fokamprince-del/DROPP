-- Paiement (SasPay + simulateur) et livraison V1 : zones, frais, créneau,
-- confirmation / refus du vendeur.

-- AlterEnum
ALTER TYPE "FournisseurPaiement" ADD VALUE 'SASPAY';
ALTER TYPE "FournisseurPaiement" ADD VALUE 'SIMULATEUR';

-- CreateTable
CREATE TABLE "zones_livraison" (
    "id" UUID NOT NULL,
    "nom" TEXT NOT NULL,
    "ville" TEXT NOT NULL DEFAULT 'Douala',
    "supplement" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "actif" BOOLEAN NOT NULL DEFAULT true,
    "ordre" INTEGER NOT NULL DEFAULT 0,
    "date_creation" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "zones_livraison_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "zones_livraison_ville_nom_key" ON "zones_livraison"("ville", "nom");
CREATE INDEX "zones_livraison_actif_idx" ON "zones_livraison"("actif");

-- AlterTable
ALTER TABLE "commandes" ADD COLUMN     "frais_livraison" DECIMAL(12,2) NOT NULL DEFAULT 0,
ADD COLUMN     "zone_livraison_id" UUID,
ADD COLUMN     "creneau_livraison" TEXT;

ALTER TABLE "sous_commandes" ADD COLUMN     "frais_livraison" DECIMAL(12,2) NOT NULL DEFAULT 0,
ADD COLUMN     "date_limite_confirmation" TIMESTAMPTZ(3),
ADD COLUMN     "date_confirmation" TIMESTAMPTZ(3),
ADD COLUMN     "motif_refus" TEXT;

ALTER TABLE "paiements" ADD COLUMN     "telephone" TEXT;

ALTER TABLE "tentatives_paiements" ADD COLUMN     "url_paiement" TEXT;

-- AddForeignKey
ALTER TABLE "commandes" ADD CONSTRAINT "commandes_zone_livraison_id_fkey" FOREIGN KEY ("zone_livraison_id") REFERENCES "zones_livraison"("id") ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "zones_livraison"
  ADD CONSTRAINT chk_zone_supplement CHECK (supplement >= 0);
ALTER TABLE "sous_commandes"
  ADD CONSTRAINT chk_sous_commande_frais CHECK (frais_livraison >= 0);

-- Zones de Douala (V1, hub à Akwa). Suppléments modifiables depuis l'admin.
INSERT INTO "zones_livraison" ("id", "nom", "supplement", "ordre") VALUES
  (gen_random_uuid(), 'Akwa', 0, 1),
  (gen_random_uuid(), 'Bonanjo', 0, 2),
  (gen_random_uuid(), 'Bali', 0, 3),
  (gen_random_uuid(), 'Bonapriso', 0, 4),
  (gen_random_uuid(), 'Deido', 0, 5),
  (gen_random_uuid(), 'New Bell', 0, 6),
  (gen_random_uuid(), 'Bepanda', 500, 7),
  (gen_random_uuid(), 'Ndokotti', 500, 8),
  (gen_random_uuid(), 'Bonamoussadi', 500, 9),
  (gen_random_uuid(), 'Makepe', 500, 10),
  (gen_random_uuid(), 'Kotto', 500, 11),
  (gen_random_uuid(), 'Logbaba', 500, 12),
  (gen_random_uuid(), 'Bonabéri', 1000, 13),
  (gen_random_uuid(), 'PK8 – PK14', 1000, 14),
  (gen_random_uuid(), 'Japoma', 1000, 15),
  (gen_random_uuid(), 'Yassa', 1000, 16);
