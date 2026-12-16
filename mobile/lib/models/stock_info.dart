class StockInfo {
  final int quantite;
  final int seuilAlerte;

  StockInfo({required this.quantite, required this.seuilAlerte});

  factory StockInfo.fromJson(Map<String, dynamic> json) {
    return StockInfo(
      quantite: json["quantite"] as int? ?? 0,
      seuilAlerte: json["seuilAlerte"] as int? ?? 0,
    );
  }
}