class Prevision {
  final int produitId;
  final String nom;
  final int stockActuel;
  final int seuilAlerte;
  final double demandeHabituelle;
  final double demandePrevue;
  final String tendance;
  final bool risque;
  final int quantiteSuggeree;
  final String? evenement;
  final int? joursAvantEvenement;
  final String source;

  Prevision({
    required this.produitId,
    required this.nom,
    required this.stockActuel,
    required this.seuilAlerte,
    required this.demandeHabituelle,
    required this.demandePrevue,
    required this.tendance,
    required this.risque,
    required this.quantiteSuggeree,
    this.evenement,
    this.joursAvantEvenement,
    required this.source,
  });

  factory Prevision.fromJson(Map<String, dynamic> json) {
    return Prevision(
      produitId: json['produitId'],
      nom: json['nom'],
      stockActuel: json['stockActuel'],
      seuilAlerte: json['seuilAlerte'],
      // Use .toDouble() to handle integer values coming as doubles (like 291 vs 291.0)
      demandeHabituelle: (json['demandeHabituelle'] ?? 0).toDouble(),
      demandePrevue: (json['demandePrevue'] ?? 0).toDouble(),
      tendance: json['tendance'] ?? '',
      risque: json['risque'] ?? false,
      quantiteSuggeree: json['quantiteSuggeree'] ?? 0,
      evenement: json['evenement'],
      joursAvantEvenement: json['joursAvantEvenement'],
      source: json['source'] ?? 'local',
    );
  }
}