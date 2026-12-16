import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "../api_client.dart";
import "../models/demande_info.dart";
import "../state/nav_state.dart";
import "../providers/auth_provider.dart";
import "../utils/context_ext.dart";

class MesCommandesScreen extends StatefulWidget {
  const MesCommandesScreen({super.key});

  @override
  State<MesCommandesScreen> createState() => _MesCommandesScreenState();
}

class _MesCommandesScreenState extends State<MesCommandesScreen> {
  List<DemandeInfo> demandes = [];
  bool loading = false;
  bool hasError = false;
  int? _loadedFor;

  @override
  void initState() {
    super.initState();
    NavState.ordersRefresh.addListener(_onRefreshSignal);
  }

  @override
  void dispose() {
    NavState.ordersRefresh.removeListener(_onRefreshSignal);
    super.dispose();
  }

  void _onRefreshSignal() {
    if (!mounted) return;
    final id = context.read<AuthProvider>().backendUserId;
    if (id != null) _charger(id);
  }

  Future<void> _charger(int userId) async {
    setState(() {
      loading = true;
      hasError = false;
    });
    try {
      final data = await ApiClient.getList("demandes/utilisateur/$userId");
      if (!mounted) return;
      setState(() {
        demandes = data
            .map((e) => DemandeInfo.fromJson(e as Map<String, dynamic>))
            .toList();
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        hasError = true;
        loading = false;
      });
    }
  }

  String _statutLabel(String statut) {
    final t = context.t;
    switch (statut) {
      case "demandee":
        return t.statusPending;
      case "validee":
        return t.statusApproved;
      case "recue":
        return t.statusReceived;
      case "rejetee":
        return t.statusRejected;
      default:
        return statut;
    }
  }

  Color _statutColor(String statut) {
    final cs = context.cs;
    switch (statut) {
      case "validee":
      case "recue":
        return cs.primary;
      case "rejetee":
        return cs.error;
      default:
        return cs.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final userId = context.watch<AuthProvider>().backendUserId;
    if (userId != null && userId != _loadedFor) {
      _loadedFor = userId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _charger(userId);
      });
    }

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          leading: const MenuButton(),
          title: Text(t.myRequests),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: context.cs.secondary,
            tabs: [
              Tab(text: t.tabAll),
              Tab(text: t.tabPending),
              Tab(text: t.tabApproved),
              Tab(text: t.tabReceived),
            ],
          ),
        ),
        body: userId == null
            ? _buildNoSync(context)
            : TabBarView(
                children: [
                  _buildTab(userId, null),
                  _buildTab(userId, "demandee"),
                  _buildTab(userId, "validee"),
                  _buildTab(userId, "recue"),
                ],
              ),
      ),
    );
  }

  Widget _buildNoSync(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.t.syncingAccount),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: context.read<AuthProvider>().retrySync,
            child: Text(context.t.retry),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(int userId, String? statut) {
    final items = statut == null
        ? demandes
        : demandes.where((d) => d.statut == statut).toList();

    return RefreshIndicator(
      onRefresh: () => _charger(userId),
      child: _buildList(items),
    );
  }

  Widget _buildList(List<DemandeInfo> items) {
    final t = context.t;
    final cs = context.cs;

    if (loading && demandes.isEmpty) {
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
          Center(child: Text(t.loadRequestsError, style: TextStyle(color: cs.error))),
        ],
      );
    }
    if (items.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 200),
          Center(child: Text(t.noRequestsInCategory)),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final d = items[index];
        final color = _statutColor(d.statut);
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cs.outline.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t.requestNumber(d.id),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _statutLabel(d.statut),
                      style: TextStyle(
                        fontSize: 12,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(d.date, style: TextStyle(color: context.muted, fontSize: 12)),
              const SizedBox(height: 8),
              Text(
                d.produitNom,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              Text(
                t.requestQuantity(d.quantite),
                style: TextStyle(fontSize: 13, color: context.muted),
              ),
            ],
          ),
        );
      },
    );
  }
}