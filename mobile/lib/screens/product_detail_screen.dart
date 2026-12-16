import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:provider/provider.dart";
import "../api_client.dart";
import "../models/app_notification.dart";
import "../models/produit.dart";
import "../models/stock_info.dart";
import "../providers/auth_provider.dart";
import "../services/notification_service.dart";
import "../state/nav_state.dart";
import "../utils/context_ext.dart";
import "../widgets/order_dialog.dart";
import "../widgets/success_dialog.dart";

class ProductDetailScreen extends StatefulWidget {
  final Produit produit;
  final StockInfo? stock;

  const ProductDetailScreen({super.key, required this.produit, required this.stock});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final TextEditingController _qtyCtrl;
  late final int _savedQty;
  late final int _threshold;
  late final Future<String?> _trend;
  bool _saving = false;
  String? _error;

  int get _qty => int.tryParse(_qtyCtrl.text.trim()) ?? 0;
  bool get _changed => _qtyCtrl.text.trim().isNotEmpty && _qty != _savedQty;

  @override
  void initState() {
    super.initState();
    _savedQty = widget.stock?.quantite ?? 0;
    _threshold = widget.stock?.seuilAlerte ?? 10;
    _qtyCtrl = TextEditingController(text: "$_savedQty")
      ..addListener(() => setState(() {}));
    _trend = _loadTrend();
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  Future<String?> _loadTrend() async {
    try {
      final pred = await ApiClient.predict(widget.produit.id);
      return pred["tendance"] as String?;
    } catch (_) {
      return null; // ML service unavailable: nothing is shown
    }
  }

  void _change(int delta) {
    final next = (_qty + delta).clamp(0, 1000000);
    _qtyCtrl.text = "$next";
  }

  Future<void> _save() async {
    final t = context.t;
    final messenger = ScaffoldMessenger.of(context);
    final newQty = _qty;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ApiClient.post("catalogue/${widget.produit.id}/stock", {"quantite": newQty});

      if (newQty <= _threshold && _savedQty > _threshold) {
        await NotificationService.instance.send(
          to: [NotificationService.toAdmins],
          type: NotifType.stockAlert,
          data: {"product": widget.produit.nom, "qty": newQty},
          screen: "dashboard",
        );
      }
      NavState.stockRefresh.value++;

      messenger.showSnackBar(SnackBar(content: Text(t.stockUpdated)));
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : t.actionError;
        _saving = false;
      });
    }
  }

  Future<void> _order() async {
    final sent = await showOrderDialog(context, widget.produit, widget.stock);
    if (sent == true && mounted) {
      await showSuccessDialog(context, context.t.requestSent);
    }
  }

  Widget _trendBadge(String trend) {
    final t = context.t;
    final cs = context.cs;
    final styles = <String, (IconData, Color, String)>{
      "hausse": (Icons.trending_up, cs.primary, t.trendUp),
      "baisse": (Icons.trending_down, cs.error, t.trendDown),
      "stable": (Icons.trending_flat, cs.onSurface, t.trendStable),
    };
    final s = styles[trend] ?? styles["stable"]!;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (context, v, child) => Opacity(opacity: v, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: s.$2.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(s.$1, size: 18, color: s.$2),
            const SizedBox(width: 8),
            Text(
              t.salesTrend(s.$3),
              style: TextStyle(fontSize: 13, color: s.$2, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cs = context.cs;
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    final hasStock = widget.stock != null;
    final isOut = hasStock && _savedQty <= 0;
    final isLow = hasStock && _savedQty <= _threshold;
    final color = (isOut || isLow || !hasStock) ? cs.error : cs.primary;
    final status = !hasStock
        ? t.stockNotSet
        : (isOut ? t.outOfStock : (isLow ? t.lowStock(_savedQty) : t.stockAvailable(_savedQty)));

    return Scaffold(
      appBar: AppBar(title: Text(t.productDetails)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Hero(
              tag: "stock-${widget.produit.id}",
              child: Material(
                type: MaterialType.transparency,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 120,
                  height: 120,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    hasStock ? "$_savedQty" : "-",
                    style: TextStyle(fontSize: 44, fontWeight: FontWeight.w700, color: color),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.produit.nom,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          if (widget.produit.categorieNom != null)
            Text(
              widget.produit.categorieNom!,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.muted),
            ),
          const SizedBox(height: 8),
          Text(
            status,
            textAlign: TextAlign.center,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          FutureBuilder<String?>(
            future: _trend,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              final trend = snap.data;
              if (trend == null) return const SizedBox.shrink();
              return Center(child: _trendBadge(trend));
            },
          ),
          const SizedBox(height: 28),
          Text(t.adjustStock, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: _saving ? null : () => _change(-1),
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(7),
                  ],
                  decoration: InputDecoration(
                    labelText: t.quantityInStore,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton.filledTonal(
                onPressed: _saving ? null : () => _change(1),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "${t.alertThreshold} : $_threshold",
            style: TextStyle(fontSize: 12, color: context.muted),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: cs.error)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: (_changed && !_saving) ? _save : null,
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            child: _saving
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: cs.onPrimary, strokeWidth: 2),
                  )
                : Text(t.saveStock),
          ),
          if (!isAdmin) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _order,
              icon: const Icon(Icons.local_shipping_outlined),
              label: Text(t.orderAction),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ],
        ],
      ),
    );
  }
}