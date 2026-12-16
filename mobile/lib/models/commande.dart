class LigneCommandeInfo {
  final String produitNom;
  final int quantite;
  final double prixUnitaire;

  LigneCommandeInfo({
    required this.produitNom,
    required this.quantite,
    required this.prixUnitaire,
  });

  factory LigneCommandeInfo.fromJson(Map<String, dynamic> json) {
    return LigneCommandeInfo(
      produitNom: json["produit"] != null
          ? (json["produit"]["nom"] as String? ?? "Produit")
          : "Produit",
      quantite: json["quantite"] as int? ?? 0,
      prixUnitaire: (json["prixUnitaire"] as num?)?.toDouble() ?? 0,
    );
  }
}

class CommandeInfo {
  final int id;
  final String date;
  final String statut;
  final int? utilisateurId;
  final List<LigneCommandeInfo> lignes;

  CommandeInfo({
    required this.id,
    required this.date,
    required this.statut,
    this.utilisateurId,
    required this.lignes,
  });

  double get total =>
      lignes.fold(0, (sum, l) => sum + l.quantite * l.prixUnitaire);

  factory CommandeInfo.fromJson(Map<String, dynamic> json) {
    final lignesJson = (json["lignes"] as List?) ?? [];
    return CommandeInfo(
      id: json["id"] as int,
      date: json["date"] as String? ?? "",
      statut: json["statut"] as String? ?? "en_cours",
      utilisateurId:
          json["utilisateur"] != null ? json["utilisateur"]["id"] as int? : null,
      lignes: lignesJson
          .map((l) => LigneCommandeInfo.fromJson(l as Map<String, dynamic>))
          .toList(),
    );
  }
}
