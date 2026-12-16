import 'package:flutter/material.dart';
import '../models/prevision.dart';
import '../api_client.dart';
import '../utils/context_ext.dart';

class PrevisionsScreen extends StatefulWidget {
  @override
  _PrevisionsScreenState createState() => _PrevisionsScreenState();
}

class _PrevisionsScreenState extends State<PrevisionsScreen> {
  late Future<List<Prevision>> _previsionsFuture;
  
  // Hardcoded target date for now to test the Ramadan spike
  final String targetDate = "2026-02-10";

  @override
  void initState() {
    super.initState();
    _previsionsFuture = ApiClient.getPrevisions(targetDate);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prévisions & Réapprovisionnement'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _previsionsFuture = ApiClient.getPrevisions(targetDate);
              });
            },
          )
        ],
      ),
      body: FutureBuilder<List<Prevision>>(
        future: _previsionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aucune prévision disponible.'));
          }

          final previsions = snapshot.data!;

          return ListView.builder(
            itemCount: previsions.length,
            padding: const EdgeInsets.all(8.0),
            itemBuilder: (context, index) {
              final prev = previsions[index];
              final isDark = Theme.of(context).brightness == Brightness.dark;
              
              // Dynamic theme-aware card colors
              final cardColor = prev.risque
                  ? (isDark ? Colors.red.shade900.withValues(alpha: 0.25) : Colors.red.shade50)
                  : context.cs.surface;

              final borderColor = prev.risque
                  ? Colors.red.withValues(alpha: isDark ? 0.4 : 0.3)
                  : context.cs.outline.withValues(alpha: 0.2);

              return Card(
                elevation: isDark ? 0 : 2,
                color: cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: borderColor, width: prev.risque ? 1.2 : 1.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      prev.nom,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: context.cs.onSurface,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          'Stock actuel: ${prev.stockActuel} (Alerte: ${prev.seuilAlerte})',
                          style: TextStyle(color: context.cs.onSurface.withValues(alpha: 0.7)),
                        ),
                        Text(
                          'Demande prévue: ${prev.demandePrevue.toStringAsFixed(1)}',
                          style: TextStyle(color: context.cs.onSurface.withValues(alpha: 0.7)),
                        ),
                        if (prev.evenement != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Événement: ${prev.evenement} (Dans ${prev.joursAvantEvenement} jours)',
                            style: TextStyle(
                              color: isDark ? Colors.blue.shade300 : Colors.blueAccent, 
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    trailing: SizedBox(
                      width: 95,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (prev.risque)
                            const Padding(
                              padding: EdgeInsets.only(right: 4.0),
                              child: Icon(Icons.warning_amber_rounded, color: Colors.red, size: 16),
                            ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '+ ${prev.quantiteSuggeree}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: prev.risque ? Colors.red.shade400 : Colors.green.shade400,
                                ),
                              ),
                              const Text(
                                'à commander', 
                                style: TextStyle(fontSize: 8, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}