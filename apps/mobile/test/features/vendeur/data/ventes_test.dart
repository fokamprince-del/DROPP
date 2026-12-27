import 'package:dropp/features/commandes/data/commandes.dart';
import 'package:dropp/features/vendeur/data/ventes_vendeur.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('une vente lit client, quartier, créneau et montants', () {
    final v = Vente.fromJson({
      'id': 's1',
      'commandeId': 'c1',
      'statut': 'NOUVELLE',
      'sousTotal': '10000',
      'montantCommission': 800,
      'montantNetVendeur': 9200,
      'dateCreation': '2026-12-27T10:00:00.000Z',
      'dateLimiteConfirmation': '2026-12-28T10:00:00.000Z',
      'client': {'prenom': 'Awa', 'nom': null, 'pseudo': 'awa237'},
      'quartier': 'Akwa',
      'creneauLivraison': 'SOIR',
      'lignes': [
        {
          'id': 'l1',
          'nomProduitSnapshot': 'Robe',
          'quantite': 2,
          'prixUnitaire': 5000,
        },
      ],
    });
    expect(v.aConfirmer, isTrue);
    expect(v.clientNom, 'Awa');
    expect(v.quartier, 'Akwa');
    expect(v.creneau, Creneau.soir);
    expect(v.nombreArticles, 2);
    expect(v.montantNetVendeur, 9200);
    expect(v.dateLimiteConfirmation, isNotNull);
  });

  test('Mon argent : totaux et mouvements', () {
    final a = ArgentVendeur.fromJson({
      'enSequestre': 9200,
      'libere': 0,
      'rembourse': 0,
      'commissionTotale': 800,
      'mouvements': [
        {
          'commandeId': 'c1',
          'statut': 'BLOQUE',
          'montantNet': 9200,
          'commission': 800,
          'date': '2026-12-27T10:00:00.000Z',
          'dateLiberation': '2026-12-29T10:00:00.000Z',
        },
      ],
    });
    expect(a.enSequestre, 9200);
    expect(a.mouvements.single.dateLiberation, isNotNull);
  });
}
