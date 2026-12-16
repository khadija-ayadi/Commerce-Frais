import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "../utils/context_ext.dart";

class PaymentResult {
  final String mode; // "carte" or "cash"
  final double amount;
  final String? last4;
  final String supplierName;
  final String supplierPhone;

  const PaymentResult({
    required this.mode,
    required this.amount,
    this.last4,
    required this.supplierName,
    required this.supplierPhone,
  });
}

/// Returns the payment details, or null if cancelled.
/// TEST MODE: nothing is charged and the full card number is never kept.
Future<PaymentResult?> showPaymentDialog(
  BuildContext context, {
  required String produitNom,
  required int quantite,
}) {
  return showDialog<PaymentResult>(
    context: context,
    builder: (_) => _PaymentDialog(produitNom: produitNom, quantite: quantite),
  );
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r"\D"), "");
    if (digits.length > 4) digits = digits.substring(0, 4);
    final text =
        digits.length > 2 ? "${digits.substring(0, 2)}/${digits.substring(2)}" : digits;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _PaymentDialog extends StatefulWidget {
  final String produitNom;
  final int quantite;

  const _PaymentDialog({required this.produitNom, required this.quantite});

  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _supplierCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _cardCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvcCtrl = TextEditingController();
  String _mode = "carte";

  @override
  void dispose() {
    _supplierCtrl.dispose();
    _phoneCtrl.dispose();
    _amountCtrl.dispose();
    _cardCtrl.dispose();
    _expiryCtrl.dispose();
    _cvcCtrl.dispose();
    super.dispose();
  }

  bool _luhn(String number) {
    var sum = 0;
    var alt = false;
    for (var i = number.length - 1; i >= 0; i--) {
      var n = int.parse(number[i]);
      if (alt) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alt = !alt;
    }
    return sum % 10 == 0;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amountCtrl.text.trim().replaceAll(",", "."));
    final card = _cardCtrl.text.trim();
    Navigator.of(context).pop(
      PaymentResult(
        mode: _mode,
        amount: amount,
        last4: _mode == "carte" ? card.substring(card.length - 4) : null,
        supplierName: _supplierCtrl.text.trim(),
        supplierPhone: _phoneCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return AlertDialog(
      title: Text(t.paymentTitle),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.productQty(widget.produitNom, widget.quantite),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _supplierCtrl,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [LengthLimitingTextInputFormatter(60)],
                decoration: InputDecoration(
                  labelText: t.supplierName,
                  prefixIcon: const Icon(Icons.local_shipping_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v ?? "").trim().length < 2 ? t.supplierNameInvalid : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r"[0-9+ ]")),
                  LengthLimitingTextInputFormatter(20),
                ],
                decoration: InputDecoration(
                  labelText: t.supplierPhone,
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  final digits = (v ?? "").replaceAll(RegExp(r"\D"), "");
                  return (digits.length < 8 || digits.length > 15)
                      ? t.supplierPhoneInvalid
                      : null;
                },
              ),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: "carte",
                    icon: const Icon(Icons.credit_card),
                    label: Text(t.payCard),
                  ),
                  ButtonSegment(
                    value: "cash",
                    icon: const Icon(Icons.payments_outlined),
                    label: Text(t.payCash),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: t.paymentAmount,
                  prefixIcon: const Icon(Icons.attach_money),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  final n = double.tryParse((v ?? "").trim().replaceAll(",", "."));
                  return (n == null || n <= 0) ? t.amountInvalid : null;
                },
              ),
              if (_mode == "carte") ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cardCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  decoration: InputDecoration(
                    labelText: t.cardNumber,
                    prefixIcon: const Icon(Icons.credit_card),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final s = (v ?? "").trim();
                    return (s.length == 16 && _luhn(s)) ? null : t.cardInvalid;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _expiryCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [_ExpiryFormatter()],
                        decoration: InputDecoration(
                          labelText: t.cardExpiry,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final m = RegExp(r"^(0[1-9]|1[0-2])/(\d{2})$")
                              .firstMatch((v ?? "").trim());
                          if (m == null) return t.expiryInvalid;
                          final month = int.parse(m.group(1)!);
                          final year = 2000 + int.parse(m.group(2)!);
                          return DateTime(year, month + 1, 1).isAfter(DateTime.now())
                              ? null
                              : t.expiryInvalid;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _cvcCtrl,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        decoration: InputDecoration(
                          labelText: t.cardCvc,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            RegExp(r"^\d{3}$").hasMatch((v ?? "").trim())
                                ? null
                                : t.cvcInvalid,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  t.testModeNote,
                  style: TextStyle(fontSize: 12, color: context.muted),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(t.confirmPayment)),
      ],
    );
  }
}