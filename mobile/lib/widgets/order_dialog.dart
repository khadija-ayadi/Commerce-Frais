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
import "../utils/validators.dart";

/// Returns true if the request was sent.
Future<bool?> showOrderDialog(
  BuildContext context,
  Produit produit,
  StockInfo? stock,
) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _OrderDialog(produit: produit, stock: stock),
  );
}

class _OrderDialog extends StatefulWidget {
  final Produit produit;
  final StockInfo? stock;

  const _OrderDialog({required this.produit, required this.stock});

  @override
  State<_OrderDialog> createState() => _OrderDialogState();
}

class _OrderDialogState extends State<_OrderDialog> {
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController(text: "1");
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  void _change(int delta) {
    final current = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    final next = (current + delta).clamp(1, 100000);
    _qtyCtrl.text = "$next";
  }

    Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final t = context.t;
    final auth = context.read<AuthProvider>();
    final userId = auth.backendUserId;
    if (userId == null) {
      setState(() => _error = t.accountNotSynced);
      return;
    }

    final qty = int.parse(_qtyCtrl.text.trim());
    final email = auth.user?.email ?? "";
    final displayName = auth.user?.displayName?.trim() ?? "";
    final employee = displayName.isNotEmpty
        ? displayName
        : (email.contains("@") ? email.split("@").first : email);
    final stock = widget.stock;

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      await ApiClient.post("demandes", {
        "utilisateurId": userId,
        "produitId": widget.produit.id,
        "quantite": qty,
      });

      final service = NotificationService.instance;
      service.notify(
        NotifType.restockRequested,
        {"product": widget.produit.nom, "qty": qty},
      );
      await service.send(
        to: [NotificationService.toAdmins],
        type: NotifType.newRequest,
        data: {"employee": employee, "qty": qty, "product": widget.produit.nom},
        screen: "demandes",
      );
      if (stock != null && stock.quantite <= stock.seuilAlerte) {
        await service.send(
          to: [NotificationService.toAdmins],
          type: NotifType.stockAlert,
          data: {"product": widget.produit.nom, "qty": stock.quantite},
          screen: "dashboard",
        );
      }
      NavState.ordersRefresh.value++;

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ApiException ? error.message : t.orderError;
        _sending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cs = context.cs;
    final stock = widget.stock;

    String? stockText;
    Color stockColor = cs.primary;
    if (stock != null) {
      if (stock.quantite <= 0) {
        stockText = t.outOfStock;
        stockColor = cs.error;
      } else if (stock.quantite <= stock.seuilAlerte) {
        stockText = t.lowStock(stock.quantite);
        stockColor = cs.error;
      } else {
        stockText = t.stockAvailable(stock.quantite);
      }
    }

    return AlertDialog(
      title: Text(widget.produit.nom),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (stockText != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: stockColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  stockText,
                  style: TextStyle(
                    fontSize: 13,
                    color: stockColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(t.howManyToOrder),
            const SizedBox(height: 12),
            TextFormField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: t.quantity,
                border: const OutlineInputBorder(),
                prefixIcon: IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: _sending ? null : () => _change(-1),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _sending ? null : () => _change(1),
                ),
              ),
              validator: Validators.positiveInt(context),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: cs.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(false),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: _sending ? null : _submit,
          child: _sending
              ? SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    color: cs.onPrimary,
                    strokeWidth: 2,
                  ),
                )
              : Text(t.confirm),
        ),
      ],
    );
  }
}