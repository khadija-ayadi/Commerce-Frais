class DemandeInfo {
  final int id;
  final int produitId;
  final String produitNom;
  final String employeNom;
  final String employeEmail;
  final int quantite;
  final String statut;
  final String date;
  final String? modePaiement;
  final String? fournisseurNom;
  final String? fournisseurTel;

  DemandeInfo({
    required this.id,
    required this.produitId,
    required this.produitNom,
    required this.employeNom,
    required this.employeEmail,
    required this.quantite,
    required this.statut,
    required this.date,
    this.modePaiement,
    this.fournisseurNom,
    this.fournisseurTel,
  });

  factory DemandeInfo.fromJson(Map<String, dynamic> json) {
    final produit = json["produit"] as Map<String, dynamic>?;
    final user = json["utilisateur"] as Map<String, dynamic>?;
    return DemandeInfo(
      id: (json["id"] as num).toInt(),
      produitId: (produit?["id"] as num?)?.toInt() ?? 0,
      produitNom: (produit?["nom"] as String?) ?? "",
      employeNom: (user?["nom"] as String?) ?? "",
      employeEmail: (user?["email"] as String?) ?? "",
      quantite: (json["quantite"] as num?)?.toInt() ?? 0,
      statut: (json["statut"] as String?) ?? "demandee",
      date: (json["dateDemande"] as String?) ?? "",
      modePaiement: json["modePaiement"] as String?,
      fournisseurNom: json["fournisseurNom"] as String?,
      fournisseurTel: json["fournisseurTel"] as String?,
    );
  }
}