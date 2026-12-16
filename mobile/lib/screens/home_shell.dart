import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:provider/provider.dart";
import "../state/nav_state.dart";
import "../providers/auth_provider.dart";
import "../routes.dart";
import "../services/notification_service.dart";
import "../theme.dart";
import "../utils/context_ext.dart";
import "admin_dashboard_screen.dart";
import "admin_demandes_screen.dart";
import "catalogue_screen.dart";
import "mes_commandes_screen.dart";
import "notifications_screen.dart";
import "profil_screen.dart";
import "settings_screen.dart";
import 'previsions_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final GlobalKey<NavigatorState> _catalogueNav = GlobalKey<NavigatorState>();
  String? _notifKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;
    if (user == null) return;
    final key = "${user.uid}|${auth.isAdmin}";
    if (key == _notifKey) return;
    _notifKey = key;
    NotificationService.instance.start(
      uid: user.uid,
      email: user.email ?? "",
      isAdmin: auth.isAdmin,
    );
  }

  @override
  void dispose() {
    NotificationService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    NavState.notificationsIndex = isAdmin ? 4 : 2;

    return ValueListenableBuilder<int>(
      valueListenable: NavState.tabIndex,
      builder: (context, index, _) {
        final t = context.t;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            if (index == 0) {
              if (!isAdmin) {
                final nav = _catalogueNav.currentState;
                if (nav != null && await nav.maybePop()) return;
              }
              SystemNavigator.pop();
            } else {
              NavState.selectTab(0);
            }
          },
          child: Scaffold(
            key: NavState.scaffoldKey,
            drawer: _AppDrawer(isAdmin: isAdmin),
            body: IndexedStack(
                  index: index,
                  children: [
                    if (isAdmin)
                      const AdminDashboardScreen()
                    else
                      Navigator(
                        key: _catalogueNav,
                        onGenerateRoute: AppRoutes.onGenerateCatalogueRoute,
                      ),
                    if (isAdmin)
                      const AdminDemandesScreen()
                    else
                      const MesCommandesScreen(),
                    if (isAdmin) const CatalogueScreen(),
                    if (isAdmin) PrevisionsScreen(), // <--- NEW ADMIN PREVISIONS TAB
                    const NotificationsScreen(),
                    const ProfilScreen(),
                  ],
                ),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: index,
              type: BottomNavigationBarType.fixed,
              onTap: NavState.selectTab,
              items: isAdmin
                  ? [
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.dashboard_outlined),
                        activeIcon: const Icon(Icons.dashboard),
                        label: t.navDashboard,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.assignment_outlined),
                        activeIcon: const Icon(Icons.assignment),
                        label: t.navRequests,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.inventory_2_outlined),
                        activeIcon: const Icon(Icons.inventory_2),
                        label: t.navStock,
                      ),
                      const BottomNavigationBarItem(
                      icon: Icon(Icons.analytics_outlined),
                      activeIcon: Icon(Icons.analytics),
                      label: 'Prévisions', 
                      ),
                      BottomNavigationBarItem(
                        icon: const _NotifIcon(),
                        label: t.navNotifications,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.person_outline),
                        activeIcon: const Icon(Icons.person),
                        label: t.navProfile,
                      ),
                    ]
                  : [
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.storefront_outlined),
                        activeIcon: const Icon(Icons.storefront),
                        label: t.navCatalogue,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.receipt_long_outlined),
                        activeIcon: const Icon(Icons.receipt_long),
                        label: t.navOrders,
                      ),
                      BottomNavigationBarItem(
                        icon: const _NotifIcon(),
                        label: t.navNotifications,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.person_outline),
                        activeIcon: const Icon(Icons.person),
                        label: t.navProfile,
                      ),
                    ],
            ),
          ),
        );
      },
    );
  }
}

class _NotifIcon extends StatelessWidget {
  const _NotifIcon();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: NotificationService.instance.notifications,
      builder: (context, notifs, _) {
        final count = notifs.where((n) => !n.lue).length;
        return Badge(
          label: Text("$count"),
          isLabelVisible: count > 0,
          backgroundColor: AppColors.mandarin,
          child: const Icon(Icons.notifications_outlined),
        );
      },
    );
  }
}

class _AppDrawer extends StatelessWidget {
  final bool isAdmin;

  const _AppDrawer({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final user = context.watch<AuthProvider>().user;
    final nom = (user?.displayName?.isNotEmpty ?? false)
        ? user!.displayName!
        : (user?.email ?? t.guest);

    Widget item(IconData icon, String label, int index) {
      return ListTile(
        leading: Icon(icon, color: context.cs.primary),
        title: Text(label),
        selected: NavState.tabIndex.value == index,
        onTap: () {
          Navigator.of(context).pop();
          NavState.selectTab(index);
        },
      );
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppColors.forest),
            accountName: Text(nom),
            accountEmail: Text(user?.email ?? ""),
            currentAccountPicture: CircleAvatar(
              backgroundColor: AppColors.mandarin,
              child: Text(
                nom.isNotEmpty ? nom[0].toUpperCase() : "?",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (isAdmin) ...[
            item(Icons.dashboard_outlined, t.navDashboard, 0),
            item(Icons.assignment_outlined, t.navRequests, 1),
            item(Icons.inventory_2_outlined, t.navStock, 2),
            item(Icons.analytics_outlined, 'Prévisions & Ramadan', 3),
            item(Icons.notifications_outlined, t.navNotifications, 4),
            item(Icons.person_outline, t.navProfile, 5),
          ] else ...[
            item(Icons.storefront_outlined, t.navCatalogue, 0),
            item(Icons.receipt_long_outlined, t.drawerMyOrders, 1),
            item(Icons.notifications_outlined, t.navNotifications, 2),
            item(Icons.person_outline, t.navProfile, 3),
          ],
          const Divider(),
          ListTile(
            leading: Icon(Icons.settings_outlined, color: context.cs.primary),
            title: Text(t.drawerSettings),
            onTap: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
          ListTile(
            leading: Icon(Icons.logout, color: context.cs.primary),
            title: Text(t.logout),
            onTap: () {
              Navigator.of(context).pop();
              NavState.tabIndex.value = 0;
              context.read<AuthProvider>().signOut();
            },
          ),
        ],
      ),
    );
  }
}