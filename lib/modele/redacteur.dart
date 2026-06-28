
class Redacteur {
  int? id; // clé primaire (auto-incrémentée en base)
  String nom;
  String prenom;
  String email;

  // Constructeur avec id
  Redacteur({
    this.id,
    required this.nom,
    required this.prenom,
    required this.email,
  });

  // Constructeur sans id (utile pour insertion)
  Redacteur.withoutId({
    required this.nom,
    required this.prenom,
    required this.email,
  });

  // Alias français pour compatibilité avec l'interface
  Redacteur.sansId({
    required String nom,
    required String prenom,
    required String email,
  }) : this.withoutId(nom: nom, prenom: prenom, email: email);

  // Conversion de l'objet en Map (pour base de données)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
    };
  }

  // Optionnel : créer un objet depuis une Map (utile pour lecture DB)
  factory Redacteur.fromMap(Map<String, dynamic> map) {
    return Redacteur(
      id: map['id'],
      nom: map['nom'],
      prenom: map['prenom'],
      email: map['email'],
    );
  }
}