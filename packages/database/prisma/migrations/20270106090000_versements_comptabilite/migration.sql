-- Versements déclenchés par l'équipe (vendeurs, livreurs, remboursements),
-- plan comptable, livreur en service, produit lié à une story.

-- CreateEnum
CREATE TYPE "TypeVersement" AS ENUM ('VENDEUR', 'LIVREUR', 'REMBOURSEMENT');
CREATE TYPE "StatutVersement" AS ENUM ('EN_ATTENTE', 'ENVOYE', 'EFFECTUE', 'ECHOUE');

-- AlterTable
ALTER TABLE "livreurs" ADD COLUMN "en_service" BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE "stories" ADD COLUMN "produit_id" UUID;

-- CreateTable
CREATE TABLE "versements" (
    "id" UUID NOT NULL,
    "type" "TypeVersement" NOT NULL,
    "statut" "StatutVersement" NOT NULL DEFAULT 'EN_ATTENTE',
    "beneficiaire_id" UUID NOT NULL,
    "montant" DECIMAL(12,2) NOT NULL,
    "devise" TEXT NOT NULL DEFAULT 'XAF',
    "moyen_paiement" "MoyenPaiement" NOT NULL,
    "telephone" TEXT NOT NULL,
    "manuel" BOOLEAN NOT NULL DEFAULT false,
    "fournisseur" "FournisseurPaiement",
    "reference_fournisseur" TEXT,
    "note" TEXT,
    "administrateur_id" UUID NOT NULL,
    "sequestre_id" UUID,
    "mission_id" UUID,
    "remboursement_id" UUID,
    "date_creation" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "date_execution" TIMESTAMPTZ(3),

    CONSTRAINT "versements_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "stories_produit_id_idx" ON "stories"("produit_id");
CREATE UNIQUE INDEX "versements_fournisseur_reference_fournisseur_key" ON "versements"("fournisseur", "reference_fournisseur");
CREATE INDEX "versements_statut_idx" ON "versements"("statut");
CREATE INDEX "versements_beneficiaire_id_idx" ON "versements"("beneficiaire_id");
CREATE INDEX "versements_sequestre_id_idx" ON "versements"("sequestre_id");
CREATE INDEX "versements_mission_id_idx" ON "versements"("mission_id");
CREATE INDEX "versements_remboursement_id_idx" ON "versements"("remboursement_id");
CREATE INDEX "versements_date_creation_idx" ON "versements"("date_creation");

-- AddForeignKey
ALTER TABLE "stories" ADD CONSTRAINT "stories_produit_id_fkey" FOREIGN KEY ("produit_id") REFERENCES "produits"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "versements" ADD CONSTRAINT "versements_beneficiaire_id_fkey" FOREIGN KEY ("beneficiaire_id") REFERENCES "utilisateurs"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "versements" ADD CONSTRAINT "versements_administrateur_id_fkey" FOREIGN KEY ("administrateur_id") REFERENCES "utilisateurs"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "versements" ADD CONSTRAINT "versements_sequestre_id_fkey" FOREIGN KEY ("sequestre_id") REFERENCES "sequestres"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "versements" ADD CONSTRAINT "versements_mission_id_fkey" FOREIGN KEY ("mission_id") REFERENCES "missions"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "versements" ADD CONSTRAINT "versements_remboursement_id_fkey" FOREIGN KEY ("remboursement_id") REFERENCES "remboursements"("id") ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "versements"
  ADD CONSTRAINT chk_versement_montant CHECK (montant > 0);

-- Double paiement impossible : une source n'a qu'un versement non échoué.
CREATE UNIQUE INDEX uq_versement_sequestre ON "versements"("sequestre_id") WHERE statut <> 'ECHOUE';
CREATE UNIQUE INDEX uq_versement_mission ON "versements"("mission_id") WHERE statut <> 'ECHOUE';
CREATE UNIQUE INDEX uq_versement_remboursement ON "versements"("remboursement_id") WHERE statut <> 'ECHOUE';

-- Plan comptable utilisé par l'API (modules/comptabilite).
INSERT INTO "comptes_comptables" ("id", "code", "libelle", "type") VALUES
  (gen_random_uuid(), 'TRESORERIE_AGREGATEUR', 'Compte marchand chez l''agrégateur', 'ACTIF'),
  (gen_random_uuid(), 'SEQUESTRE_VENDEURS', 'Ventes payées, pas encore libérées', 'PASSIF'),
  (gen_random_uuid(), 'COMMISSIONS_EN_ATTENTE', 'Commissions sur ventes non libérées', 'PASSIF'),
  (gen_random_uuid(), 'LIVRAISON_EN_ATTENTE', 'Frais de livraison des commandes non remises', 'PASSIF'),
  (gen_random_uuid(), 'DETTES_VENDEURS', 'Ventes libérées à verser', 'PASSIF'),
  (gen_random_uuid(), 'DETTES_LIVREURS', 'Gains livreurs à verser', 'PASSIF'),
  (gen_random_uuid(), 'REMBOURSEMENTS_CLIENTS', 'Remboursements à envoyer', 'PASSIF'),
  (gen_random_uuid(), 'PRODUIT_COMMISSIONS', 'Commissions acquises', 'PRODUIT'),
  (gen_random_uuid(), 'PRODUIT_LIVRAISON', 'Part DROPP des frais de livraison', 'PRODUIT')
ON CONFLICT ("code") DO NOTHING;
