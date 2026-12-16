import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "../api_client.dart";
import "../models/produit.dart";
import "../models/stock_info.dart";
import "../providers/auth_provider.dart";
import "../state/nav_state.dart";
import "../utils/context_ext.dart";
import "../widgets/order_dialog.dart";
import "../widgets/success_dialog.dart";
import "product_detail_screen.dart";
import "product_form_screen.dart";

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  List<Produit> produits = [];
  Map<int, StockInfo> stocks = {};
  bool loading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    NavState.stockRefresh.addListener(_onStockRefresh);
    _load();
  }

  @override
  void dispose() {
    NavState.stockRefresh.removeListener(_onStockRefresh);
    super.dispose();
  }

  void _onStockRefresh() {
    if (mounted) _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiClient.getList("produits");
      final list = data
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
      } catch (_) {
        // stock unavailable: the list still shows the products
      }

      if (!mounted) return;
      setState(() {
        produits = list;
        stocks = map;
        loading = false;
        hasError = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        hasError = true;
        loading = false;
      });
    }
  }

  Future<void> _order(Produit p) async {
    final sent = await showOrderDialog(context, p, stocks[p.id]);
    if (sent == true && mounted) {
      await showSuccessDialog(context, context.t.requestSent);
    }
  }

  Future<void> _openDetail(Produit p) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(produit: p, stock: stocks[p.id]),
      ),
    );
    if (mounted) _load();
  }

  Future<void> _openForm({Produit? produit}) async {
    List<String> categories;
    try {
      final data = await ApiClient.getList("catalogue/categories");
      categories = data
          .map((e) => (e as Map<String, dynamic>)["nom"] as String)
          .toSet()
          .toList();
    } catch (_) {
      // fallback: categories of the existing products
      categories = produits
          .map((p) => p.categorieNom)
          .whereType<String>()
          .toSet()
          .toList();
    }
    if (!mounted) return;

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(
          produit: produit,
          stock: produit == null ? null : stocks[produit.id],
          existingNames: produits.map((p) => p.nom).toList(),
          categories: categories,
        ),
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t.productSaved)),
      );
      setState(() => loading = true);
      _load();
    }
  }

  Future<void> _delete(Produit p) async {
    final t = context.t;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.deleteConfirmTitle),
        content: Text(t.deleteConfirmBody(p.nom)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.cs.error,
              foregroundColor: ctx.cs.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.deleteProduct),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    try {
      await ApiClient.post("catalogue/${p.id}/delete", {});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.productDeleted)),
      );
      setState(() => loading = true);
      _load();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.deleteError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    return Scaffold(
      appBar: AppBar(
        leading: const MenuButton(),
        title: Text(context.t.appTitle),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: Text(context.t.addProduct),
            )
          : null,
      body: RefreshIndicator(onRefresh: _load, child: _buildBody(isAdmin)),
    );
  }

  Widget _buildBody(bool isAdmin) {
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
    if (produits.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 200),
          Center(child: Text(t.noProducts)),
        ],
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16, 16, 16, isAdmin ? 88 : 16),
      itemCount: produits.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final p = produits[index];
        return _ProduitRow(
          produit: p,
          stock: stocks[p.id],
          showOrder: !isAdmin,
          onTap: () => _openDetail(p),
          onOrder: () => _order(p),
          onEdit: isAdmin ? () => _openForm(produit: p) : null,
          onDelete: isAdmin ? () => _delete(p) : null,
        );
      },
    );
  }
}

class _ProduitRow extends StatelessWidget {
  final Produit produit;
  final StockInfo? stock;
  final bool showOrder;
  final VoidCallback onTap;
  final VoidCallback onOrder;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _ProduitRow({
    required this.produit,
    required this.stock,
    required this.showOrder,
    required this.onTap,
    required this.onOrder,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cs = context.cs;

    final qty = stock?.quantite;
    final isOut = qty != null && qty <= 0;
    final isLow = qty != null && stock != null && qty <= stock!.seuilAlerte;
    final badgeColor = (isOut || isLow) ? cs.error : cs.primary;

    String? status;
    if (qty != null) {
      status = isOut ? t.outOfStock : (isLow ? t.lowStock(qty) : t.stockAvailable(qty));
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outline.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Hero(
              tag: "stock-${produit.id}",
              child: Material(
                type: MaterialType.transparency,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    qty == null ? "-" : "$qty",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    produit.nom,
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (produit.categorieNom != null)
                    Text(
                      produit.categorieNom!,
                      style: TextStyle(fontSize: 12, color: context.muted),
                    ),
                  if (status != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        status,
                        style: TextStyle(fontSize: 12, color: badgeColor),
                      ),
                    ),
                ],
              ),
            ),
            if (showOrder) ...[
              const SizedBox(width: 8),
              FilledButton.tonal(onPressed: onOrder, child: Text(t.orderAction)),
            ],
            if (onEdit != null)
              IconButton(
                tooltip: t.editProduct,
                icon: const Icon(Icons.edit_outlined),
                onPressed: onEdit,
              ),
            if (onDelete != null)
              IconButton(
                tooltip: t.deleteProduct,
                icon: Icon(Icons.delete_outline, color: cs.error),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}