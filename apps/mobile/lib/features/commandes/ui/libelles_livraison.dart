import '../../../l10n/app_localizations.dart';
import '../data/commandes.dart';

String libelleStatutLivraison(AppLocalizations l10n, StatutLivraison s) =>
    switch (s) {
      StatutLivraison.aAttribuer => l10n.livraisonAAttribuer,
      StatutLivraison.attribuee => l10n.livraisonAttribuee,
      StatutLivraison.enCollecte => l10n.livraisonEnCollecte,
      StatutLivraison.auHub => l10n.livraisonAuHub,
      StatutLivraison.enRemise => l10n.livraisonEnRemise,
      StatutLivraison.livree => l10n.livraisonLivree,
      StatutLivraison.annulee => l10n.livraisonAnnulee,
    };

String libelleEtatArticle(AppLocalizations l10n, EtatArticle e) => switch (e) {
  EtatArticle.aCollecter => l10n.articleACollecter,
  EtatArticle.collecte => l10n.articleCollecte,
  EtatArticle.auHub => l10n.articleAuHub,
  EtatArticle.aRemettre => l10n.articleARemettre,
  EtatArticle.remis => l10n.articleRemis,
};

String libelleMotifProbleme(AppLocalizations l10n, MotifProbleme m) =>
    switch (m) {
      MotifProbleme.articleManquant => l10n.problemeArticleManquant,
      MotifProbleme.articleEndommage => l10n.problemeArticleEndommage,
      MotifProbleme.nonConforme => l10n.problemeNonConforme,
      MotifProbleme.nonRecu => l10n.problemeNonRecu,
      MotifProbleme.autre => l10n.problemeAutre,
    };
