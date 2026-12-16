class Produit {
  final int id;
  final String nom;
  final double prix;
  final String unite;
  final bool perissable;
  final String? categorieNom;

  Produit({
    required this.id,
    required this.nom,
    required this.prix,
    required this.unite,
    required this.perissable,
    this.categorieNom,
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    return Produit(
      id: json["id"] as int,
      nom: json["nom"] as String,
      prix: (json["prix"] as num).toDouble(),
      unite: json["unite"] as String,
      perissable: json["perissable"] as bool? ?? false,
      categorieNom: json["categorie"] != null
          ? json["categorie"]["nom"] as String?
          : null,
    );
  }
}
