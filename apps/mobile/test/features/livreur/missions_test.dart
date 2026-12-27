import 'package:dropp/features/commandes/data/commandes.dart';
import 'package:dropp/features/livreur/data/missions.dart';
import 'package:dropp/features/livreur/ui/page_mission.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> colis(String code, String statut) => {
  'id': code,
  'code': code,
  'statut': statut,
  'nom': 'Robe',
  'quantite': 1,
  'varianteSnapshot': {
    'attributs': {'taille': 'M'},
  },
};

Map<String, dynamic> missionJson({
  String statut = 'ATTRIBUEE',
  List<String> etats = const ['A_COLLECTER', 'A_COLLECTER'],
  String statutVente2 = 'EN_COURS',
}) => {
  'id': 'm1',
  'statut': statut,
  'montantLivreur': 1500,
  'essaisCodeRestants': 5,
  'creneau': 'MATIN',
  'collectes': [
    {
      'sousCommandeId': 's1',
      'statutVente': 'EN_COURS',
      'boutique': {
        'nom': 'Awa Wax',
        'quartier': 'Akwa',
        'ville': 'Douala',
        'telephone': '+237690000001',
      },
      'colis': [colis('DRP-AAAAAA', etats[0])],
    },
    {
      'sousCommandeId': 's2',
      'statutVente': statutVente2,
      'boutique': {'nom': 'Kmer Shoes'},
      'colis': [if (statutVente2 != 'NOUVELLE') colis('DRP-BBBBBB', etats[1])],
    },
  ],
  'hub': {'nom': 'Hub Akwa', 'adresse': 'Akwa, Douala'},
  'remise': {
    'client': {'prenom': 'Paul', 'nom': 'Eto', 'telephone': '+237690000002'},
    'adresse': {
      'ville': 'Douala',
      'quartier': 'Bonapriso',
      'lieu': 'Carrefour Agip',
    },
  },
};

void main() {
  test('une mission se lit avec ses arrêts et ses colis', () {
    final m = Mission.fromJson(missionJson());
    expect(m.collectes, hasLength(2));
    expect(m.colis.first.variante, 'M');
    expect(m.clientNom, 'Paul Eto');
    expect(m.adresse?.quartier, 'Bonapriso');
    expect(m.creneau, Creneau.matin);
  });

  group('prochaine action', () {
    ActionMission action(List<String> etats, {String vente2 = 'EN_COURS'}) =>
        prochaineAction(
          Mission.fromJson(missionJson(etats: etats, statutVente2: vente2)),
        );

    test('collecter, puis déposer au hub, puis scanner chez le client', () {
      expect(action(['A_COLLECTER', 'COLLECTE']), ActionMission.collecter);
      expect(action(['COLLECTE', 'AU_HUB']), ActionMission.deposer);
      expect(action(['AU_HUB', 'A_REMETTRE']), ActionMission.scannerRemise);
      expect(action(['A_REMETTRE', 'A_REMETTRE']), ActionMission.code);
    });

    test('une boutique non confirmée bloque la remise', () {
      expect(
        action(['AU_HUB', 'AU_HUB'], vente2: 'NOUVELLE'),
        ActionMission.attendre,
      );
    });

    test('une mission livrée est finie', () {
      expect(
        prochaineAction(
          Mission.fromJson(
            missionJson(statut: 'LIVREE', etats: ['REMIS', 'REMIS']),
          ),
        ),
        ActionMission.fini,
      );
    });
  });

  test('un scan rejoué est signalé', () {
    final r = ResultatScan.fromJson({
      'deja': true,
      'etiquette': colis('DRP-AAAAAA', 'COLLECTE'),
      'mission': {'id': 'm1', 'statut': 'EN_COLLECTE'},
    });
    expect(r.deja, isTrue);
    expect(r.colis.etat, EtatArticle.collecte);
    expect(r.statutMission, StatutLivraison.enCollecte);
  });

  test('suivi client : code de remise, livreur, état des articles', () {
    final c = Commande.fromJson({
      'id': 'c1',
      'statut': 'EXPEDIEE',
      'montantTotal': 11000,
      'dateCreation': '2027-01-06T10:00:00.000Z',
      'livraison': {
        'statut': 'AU_HUB',
        'codeRemise': '4821',
        'livreur': {'prenom': 'Jean', 'telephone': '+237690000003'},
      },
      'sousCommandes': [
        {
          'id': 's1',
          'vendeurId': 'b1',
          'statut': 'EXPEDIEE',
          'montantTotal': 11000,
          'probleme': null,
          'lignes': [
            {
              'id': 'l1',
              'nomProduitSnapshot': 'Robe',
              'quantite': 1,
              'prixUnitaire': 10000,
              'etiquette': {'code': 'DRP-AAAAAA', 'statut': 'AU_HUB'},
            },
          ],
        },
      ],
    });
    expect(c.livraison?.codeRemise, '4821');
    expect(c.livraison?.livreurPrenom, 'Jean');
    final sc = c.sousCommandes.single;
    expect(sc.lignes.single.etiquette?.etat, EtatArticle.auHub);
    expect(sc.problemeSignalable, isTrue);
  });
}
