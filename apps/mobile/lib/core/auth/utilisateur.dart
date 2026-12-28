/// Utilisateur connecté, tel que renvoyé par `GET /auth/me`.
class Utilisateur {
  const Utilisateur({
    required this.id,
    required this.prenom,
    required this.nom,
    required this.email,
    required this.emailVerifie,
    required this.telephone,
    required this.telephoneVerifie,
    required this.statutCompte,
    required this.estClient,
    required this.estVendeur,
    required this.statutVendeur,
    this.estLivreur = false,
    this.statutLivreur,
  });

  final String id;
  final String prenom;
  final String nom;
  final String? email;
  final bool emailVerifie;
  final String? telephone;
  final bool telephoneVerifie;

  /// `ACTIF`, `EN_ATTENTE_VERIFICATION`…
  final String statutCompte;
  final bool estClient;
  final bool estVendeur;
  final String? statutVendeur;

  /// Profil livreur, créé par l'équipe DROPP (`ACTIF` ou `SUSPENDU`).
  final bool estLivreur;
  final String? statutLivreur;

  static const statutVendeurActif = 'ACTIF';

  String get nomComplet => '$prenom $nom'.trim();

  /// Vendeur dont le KYC est validé : seul celui-là accède à l'espace vendeur.
  bool get estVendeurActif => estVendeur && statutVendeur == statutVendeurActif;

  /// Seul un livreur actif accède à l'espace livreur.
  bool get estLivreurActif => estLivreur && statutLivreur == 'ACTIF';

  factory Utilisateur.fromJson(Map<String, dynamic> json) => Utilisateur(
    id: json['id'] as String,
    prenom: json['prenom'] as String? ?? '',
    nom: json['nom'] as String? ?? '',
    email: json['email'] as String?,
    emailVerifie: json['emailVerifie'] as bool? ?? false,
    telephone: json['telephone'] as String?,
    telephoneVerifie: json['telephoneVerifie'] as bool? ?? false,
    statutCompte: json['statutCompte'] as String,
    estClient: json['estClient'] as bool? ?? false,
    estVendeur: json['estVendeur'] as bool? ?? false,
    statutVendeur: json['statutVendeur'] as String?,
    estLivreur: json['estLivreur'] as bool? ?? false,
    statutLivreur: json['statutLivreur'] as String?,
  );
}
