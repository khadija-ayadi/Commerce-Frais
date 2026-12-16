import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "../api_client.dart";
import "../models/produit.dart";
import "../models/stock_info.dart";
import "../utils/context_ext.dart";
import "../utils/validators.dart";

class ProductFormScreen extends StatefulWidget {
  /// null = add a product, otherwise edit it.
  final Produit? produit;
  final StockInfo? stock;
  final List<String> existingNames;
  final List<String> categories;

  const ProductFormScreen({
    super.key,
    this.produit,
    this.stock,
    this.existingNames = const [],
    this.categories = const [],
  });

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _catCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _thrCtrl;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.produit != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.produit?.nom ?? "");
    _catCtrl = TextEditingController(text: widget.produit?.categorieNom ?? "");
    _qtyCtrl = TextEditingController(text: "${widget.stock?.quantite ?? 0}");
    _thrCtrl = TextEditingController(text: "${widget.stock?.seuilAlerte ?? 10}");
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _catCtrl.dispose();
    _qtyCtrl.dispose();
    _thrCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    final t = context.t;
    final base = Validators.required(context)(v);
    if (base != null) return base;
    final n = v!.trim().toLowerCase();
    final own = widget.produit?.nom.toLowerCase();
    final clash = widget.existingNames
        .map((e) => e.toLowerCase())
        .where((e) => e != own)
        .contains(n);
    return clash ? t.productExists : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final body = {
      "nom": _nameCtrl.text.trim(),
      "categorieNom": _catCtrl.text.trim(),
      "quantite": int.parse(_qtyCtrl.text.trim()),
      "seuilAlerte": int.parse(_thrCtrl.text.trim()),
    };

    try {
      final path = _isEdit ? "catalogue/${widget.produit!.id}" : "catalogue";
      await ApiClient.post(path, body);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = context.t.saveError;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cs = context.cs;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? t.editProduct : t.addProduct)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: t.productName,
                        prefixIcon: const Icon(Icons.inventory_2_outlined),
                        border: const OutlineInputBorder(),
                      ),
                      validator: _validateName,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _catCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: t.categoryLabel,
                        prefixIcon: const Icon(Icons.category_outlined),
                        border: const OutlineInputBorder(),
                      ),
                      validator: Validators.required(context),
                    ),
                    if (widget.categories.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final c in widget.categories)
                            ActionChip(
                              label: Text(c),
                              onPressed: () => setState(() => _catCtrl.text = c),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _qtyCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: t.quantityInStore,
                        prefixIcon: const Icon(Icons.numbers),
                        border: const OutlineInputBorder(),
                      ),
                      validator: Validators.nonNegativeInt(context),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _thrCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: t.alertThreshold,
                        prefixIcon: const Icon(Icons.warning_amber_rounded),
                        border: const OutlineInputBorder(),
                      ),
                      validator: Validators.nonNegativeInt(context),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(_error!, style: TextStyle(color: cs.error)),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _saving
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: cs.onPrimary,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(t.save),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}