import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "../api_client.dart";
import "../l10n/app_localizations.dart";
import "../models/app_notification.dart";
import "../models/demande_info.dart";
import "../models/prevision.dart"; // Make sure Prevision model is imported
import "../providers/auth_provider.dart";
import "../services/notification_service.dart";
import "../state/nav_state.dart";
import "../utils/context_ext.dart";
import "../widgets/payment_dialog.dart";

class _Group {
  final int produitId;
  final String nom;
  final List<DemandeInfo> items;

  _Group(this.produitId, this.nom, this.items);

  int get total => items.fold(0, (s, d) => s + d.quantite);
  int get unpaidTotal => items
      .where((d) => d.modePaiement == null)
      .fold(0, (s, d) => s + d.quantite);
  bool get allPaid => items.every((d) => d.modePaiement != null);
  String? get mode =>
      items.map((d) => d.modePaiement).whereType<String>().firstOrNull;
  String? get fournisseurNom =>
      items.map((d) => d.fournisseurNom).whereType<String>().firstOrNull;
  String? get fournisseurTel =>
      items.map((d) => d.fournisseurTel).whereType<String>().firstOrNull;
}

class AdminDemandesScreen extends StatefulWidget {
  const AdminDemandesScreen({super.key});

  @override
  State<AdminDemandesScreen> createState() => _AdminDemandesScreenState();
}

class _AdminDemandesScreenState extends State<AdminDemandesScreen> {
  List<DemandeInfo> demandes = [];
  Map<int, Prevision> _previsionsMap = {}; // Map to hold TimeGPT predictions by produitId
  bool loading = true;
  bool hasError = false;
  final Set<int> _busy = {};

  @override
  void initState() {
    super.initState();
    NavState.ordersRefresh.addListener(_onRefreshSignal);
    _load();
  }

  @override
  void dispose() {
    NavState.ordersRefresh.removeListener(_onRefreshSignal);
    super.dispose();
  }

  void _onRefreshSignal() {
    if (mounted) _load();
  }

  Future<void> _load() async {
    try {
      // Fetch demands and TimeGPT previsions concurrently for smart insights
      final results = await Future.wait([
        ApiClient.getList("demandes"),
        ApiClient.getList("previsions"), // Fetching TimeGPT forecasts
      ]);

      final data = results[0];
      final prevData = results[1];

      final fetchedDemandes = data
          .map((e) => DemandeInfo.fromJson(e as Map<String, dynamic>))
          .toList();

      final fetchedPrevisions = prevData
          .map((e) => Prevision.fromJson(e as Map<String, dynamic>))
          .toList();

      // Map previsions by product ID for instant O(1) lookup in cards
      final prevMap = {for (var p in fetchedPrevisions) p.produitId: p};

      if (!mounted) return;
      setState(() {
        demandes = fetchedDemandes;
        _previsionsMap = prevMap;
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

  List<_Group> _groups(String statut) {
    final map = <int, _Group>{};
    for (final d in demandes.where((d) => d.statut == statut)) {
      map.putIfAbsent(d.produitId, () => _Group(d.produitId, d.produitNom, [])).items.add(d);
    }
    return map.values.toList();
  }

  Future<void> _run(int produitId, Future<String?> Function() action) async {
    final t = context.t;
    setState(() => _busy.add(produitId));
    String? message;
    try {
      message = await action();
    } catch (e) {
      message = e is ApiException ? e.message : t.actionError;
    }
    if (!mounted) return;
    setState(() => _busy.remove(produitId));
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
    _load();
  }

  Future<void> _simple(_Group g, String path, {bool receive = false}) {
    final type = switch (path) {
      "valider" => NotifType.requestApproved,
      "rejeter" => NotifType.requestRejected,
      _ => NotifType.requestReceived,
    };
    final screen = receive ? "catalogue" : "mes_demandes";

    return _run(g.produitId, () async {
      await ApiClient.post("demandes/produit/${g.produitId}/$path", {});
      for (final d in g.items) {
        if (d.employeEmail.isEmpty) continue;
        await NotificationService.instance.send(
          to: [NotificationService.toEmail(d.employeEmail)],
          type: type,
          data: {"product": g.nom, "qty": d.quantite},
          screen: screen,
        );
      }
      if (receive) {
        NavState.stockRefresh.value++;
        return mounted ? context.t.stockUpdated : null;
      }
      return null;
    });
  }

  Future<void> _pay(_Group g) async {
    final result = await showPaymentDialog(
      context,
      produitNom: g.nom,
      quantite: g.unpaidTotal,
    );
    if (result == null || !mounted) return;
    final t = context.t;
    final user = context.read<AuthProvider>().user;

    await _run(g.produitId, () async {
      await ApiClient.post(
        "demandes/produit/${g.produitId}/payer",
        {
          "mode": result.mode,
          "fournisseurNom": result.supplierName,
          "fournisseurTel": result.supplierPhone,
        },
      );
      try {
        await FirebaseFirestore.instance.collection("transactions").add({
          "produitId": g.produitId,
          "produit": g.nom,
          "quantite": g.unpaidTotal,
          "montant": result.amount,
          "devise": "TND",
          "methode": result.mode,
          if (result.last4 != null) "carteFin": result.last4,
          "fournisseur": result.supplierName,
          "fournisseurTel": result.supplierPhone,
          "statut": "succes",
          "modeTx": "test",
          "adminUid": user?.uid,
          "adminEmail": user?.email,
          "createdAt": FieldValue.serverTimestamp(),
        });
      } catch (_) {
        return t.saveError;
      }
      return t.paymentSuccess;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          leading: const MenuButton(),
          title: Text(t.adminRequestsTitle),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: context.cs.secondary,
            tabs: [
              Tab(text: t.tabPending),
              Tab(text: t.tabApproved),
              Tab(text: t.tabReceived),
              Tab(text: t.statusRejected),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _tab("demandee"),
            _tab("validee"),
            _tab("recue"),
            _tab("rejetee"),
          ],
        ),
      ),
    );
  }

  Widget _tab(String statut) {
    return RefreshIndicator(onRefresh: _load, child: _list(statut));
  }

  Widget _list(String statut) {
    final t = context.t;

    if (loading) {
      return ListView(
        children: const [
          SizedBox(height: 200),
          Center(child: CircularProgressIndicator()),
        ],
      );
    }
    if (hasError) {
      return ListView(
        children: [
          const SizedBox(height: 200),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(t.loadRequestsError, style: TextStyle(color: context.cs.error)),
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

    final groups = _groups(statut);
    if (groups.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 200),
          Center(child: Text(t.noRequestsInCategory)),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: groups.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final g = groups[i];
        final prevision = _previsionsMap[g.produitId];
        return _GroupCard(
          group: g,
          statut: statut,
          prevision: prevision,
          busy: _busy.contains(g.produitId),
          onApprove: () => _simple(g, "valider"),
          onReject: () => _simple(g, "rejeter"),
          onPay: () => _pay(g),
          onReceive: () => _simple(g, "recevoir", receive: true),
        );
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  final _Group group;
  final String statut;
  final Prevision? prevision;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onPay;
  final VoidCallback onReceive;

  const _GroupCard({
    required this.group,
    required this.statut,
    this.prevision,
    required this.busy,
    required this.onApprove,
    required this.onReject,
    required this.onPay,
    required this.onReceive,
  });

  String _method(AppLocalizations t, String? m) =>
      m == "carte" ? t.payCard : t.payCash;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cs = context.cs;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget actions;
    switch (statut) {
      case "demandee":
        actions = Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton(
              onPressed: busy ? null : onReject,
              style: OutlinedButton.styleFrom(foregroundColor: cs.error),
              child: Text(t.rejectAction),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: busy ? null : onApprove,
              child: Text(t.approveAction),
            ),
          ],
        );
        break;
      case "validee":
        if (group.allPaid) {
          actions = Row(
            children: [
              Icon(Icons.check_circle_outline, size: 18, color: cs.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  t.paidWith(_method(t, group.mode)),
                  style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600),
                ),
              ),
              FilledButton.icon(
                onPressed: busy ? null : onReceive,
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(t.receiveAction),
              ),
            ],
          );
        } else {
          actions = Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.icon(
              onPressed: busy ? null : onPay,
              icon: const Icon(Icons.payments_outlined),
              label: Text(t.payAction),
            ),
          );
        }
        break;
      default:
        actions = const SizedBox.shrink();
    }

    final supplier = group.fournisseurNom;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (prevision?.risque == true)
              ? Colors.red.withValues(alpha: 0.4)
              : cs.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.nom,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      t.requestsCount(group.items.length),
                      style: TextStyle(fontSize: 12, color: context.muted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${group.total}",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                  ),
                ),
              ),
            ],
          ),
          
          // --- TIMEGPT AI FORECASTING INSIGHT BADGE ---
          if (prevision != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: prevision!.risque
                    ? (isDark ? Colors.red.shade900.withValues(alpha: 0.2) : Colors.red.shade50)
                    : (isDark ? Colors.teal.shade900.withValues(alpha: 0.2) : Colors.green.shade50),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: prevision!.risque ? Colors.red.shade300 : Colors.green.shade300,
                  width: 0.8,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    prevision!.risque ? Icons.warning_amber_rounded : Icons.insights,
                    size: 18,
                    color: prevision!.risque ? Colors.red : Colors.green.shade700,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      prevision!.evenement != null
                          ? "✨ IA TimeGPT: Pic prévu (${prevision!.evenement}) • Suggéré: +${prevision!.quantiteSuggeree}"
                          : "✨ IA TimeGPT: Demande estimée à ${prevision!.demandePrevue.toStringAsFixed(1)} (Suggéré: +${prevision!.quantiteSuggeree})",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: prevision!.risque ? Colors.red.shade700 : Colors.green.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),
          for (final d in group.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Icon(Icons.person_outline, size: 16, color: context.muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(d.employeNom, overflow: TextOverflow.ellipsis),
                  ),
                  Text(
                    "${d.quantite}",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          if (supplier != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.local_shipping_outlined, size: 16, color: context.muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    t.supplierInfo(supplier, group.fournisseurTel ?? "-"),
                    style: TextStyle(fontSize: 13, color: context.muted),
                  ),
                ),
              ],
            ),
          ],
          if (statut == "demandee" || statut == "validee") ...[
            const SizedBox(height: 12),
            actions,
          ],
          if (busy) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }
}