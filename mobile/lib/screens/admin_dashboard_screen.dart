import "package:flutter/material.dart";
import "../api_client.dart";
import "../models/produit.dart";
import "../models/stock_info.dart";
import "../state/nav_state.dart";
import "../utils/context_ext.dart";
// Make sure to import your previsions screen if you want the quick action button to link there
import 'previsions_screen.dart'; 

class _Entry {
  final Produit produit;
  final StockInfo? stock;
  _Entry(this.produit, this.stock);

  bool get noStock => stock == null;
  bool get isOut => stock != null && stock!.quantite <= 0;
  bool get isLow =>
      stock != null && stock!.quantite > 0 && stock!.quantite <= stock!.seuilAlerte;
  bool get needsRestock => noStock || isOut || isLow;

  int get urgency => stock?.quantite ?? -1;
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  List<_Entry> entries = [];
  int? employeeCount;
  bool loading = true;
  bool hasError = false;
  
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    // Initialize controller and animation properly inside initState
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController, 
      curve: Curves.easeOutCubic,
    );

    NavState.stockRefresh.addListener(_onStockRefresh);
    _load();
  }

  @override
  void dispose() {
    NavState.stockRefresh.removeListener(_onStockRefresh);
    _animController.dispose();
    super.dispose();
  }

  void _onStockRefresh() {
    if (mounted) _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiClient.getList("produits");
      final produits = data
          .map((e) => Produit.fromJson(e as Map<String, dynamic>))
          .toList();

      final map = <int, StockInfo>{};
      try {
        final stockData = await ApiClient.getList("stocks");
        for (final s in stockData) {
          final m = s as Map<String, dynamic>;
          final p = m["produit"] as Map<String, dynamic>?;
          if (p != null && p["id"] != null) {
            map[(p["id"] as num).toInt()] = StockInfo.fromJson(m);
          }
        }
      } catch (_) {}

      int? employees;
      try {
        final users = await ApiClient.getList("utilisateurs");
        employees = users
            .where((u) => (u as Map<String, dynamic>)["role"] == "employee")
            .length;
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        entries = produits.map((p) => _Entry(p, map[p.id])).toList();
        employeeCount = employees;
        loading = false;
        hasError = false;
      });
      _animController.forward(from: 0);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        hasError = true;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const MenuButton(),
        title: Text(context.t.dashboardTitle),
        elevation: 0,
      ),
      body: RefreshIndicator(onRefresh: _load, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    final t = context.t;

    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (hasError) {
      return ListView(
        children: [
          const SizedBox(height: 200),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(t.loadProductsError, style: TextStyle(color: context.cs.error)),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    setState(() => loading = true);
                    _load();
                  },
                  child: Text(t.retry),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final lowCount = entries.where((e) => e.isLow).length;
    final outCount = entries.where((e) => e.isOut).length;
    final toRestock = entries.where((e) => e.needsRestock).toList()
      ..sort((a, b) => a.urgency.compareTo(b.urgency));

    return FadeTransition(
      opacity: _fadeAnim,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- AI FORECASTING BANNER (PRO FEATURE) ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade800, Colors.teal.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.insights, color: Colors.white, size: 36),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'TimeGPT Prévisions Actives',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Anticipez la demande de Ramadan avec l\'IA.',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // --- STAT CARDS GRID ---
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.inventory_2_outlined,
                  label: t.statProducts,
                  value: "${entries.length}",
                  color: context.cs.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.groups_outlined,
                  label: t.statEmployees,
                  value: employeeCount == null ? "-" : "$employeeCount",
                  color: context.cs.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.warning_amber_rounded,
                  label: t.statLowStock,
                  value: "$lowCount",
                  color: Colors.orange.shade800,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.remove_shopping_cart_outlined,
                  label: t.statOutOfStock,
                  value: "$outCount",
                  color: context.cs.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // --- SECTION TITLE ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, // <--- Corrected here
            children: [
              Text(
                t.toRestock,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (toRestock.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${toRestock.length} à traiter',
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          if (toRestock.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36),
              decoration: BoxDecoration(
                color: context.cs.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.cs.outline.withValues(alpha: 0.2)),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.check_circle_outline, color: Colors.green, size: 48),
                    const SizedBox(height: 8),
                    Text(t.allStocked,
                        style: TextStyle(
                            color: context.muted, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            )
          else
            for (final e in toRestock) ...[
              _RestockRow(entry: e),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _StatCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered
                  ? widget.color.withValues(alpha: 0.6)
                  : cs.outline.withValues(alpha: 0.2),
              width: _isHovered ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _isHovered ? 0.12 : 0.04),
                blurRadius: _isHovered ? 12 : 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(widget.icon, color: widget.color, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                widget.value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: widget.color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.label,
                style: TextStyle(fontSize: 12, color: context.muted),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestockRow extends StatelessWidget {
  final _Entry entry;

  const _RestockRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cs = context.cs;
    final color = (entry.isOut || entry.noStock) ? cs.error : Colors.orange.shade800;

    final String status;
    if (entry.noStock) {
      status = t.stockNotSet;
    } else if (entry.isOut) {
      status = t.outOfStock;
    } else {
      status = t.lowStock(entry.stock!.quantite);
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              entry.noStock ? "-" : "${entry.stock!.quantite}",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.produit.nom,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(status, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.muted),
        ],
      ),
    );
  }
}