import "package:flutter/material.dart";
import "package:flutter/foundation.dart";
import "../services/notification_service.dart";

class NavState {
  static final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  static final ValueNotifier<int> ordersRefresh = ValueNotifier<int>(0);
  static final ValueNotifier<int> stockRefresh = ValueNotifier<int>(0);
  static final ValueNotifier<int> tabIndex = ValueNotifier<int>(0);

  /// Index of the Notifications tab: employee 2, admin 3 (set by HomeShell).
  static int notificationsIndex = 2;

  static const _adminScreens = {"dashboard": 0, "demandes": 1, "stock": 2};
  static const _employeeScreens = {"catalogue": 0, "mes_demandes": 1};

  static void openDrawer() => scaffoldKey.currentState?.openDrawer();

  static void selectTab(int i) {
    if (i == 1) ordersRefresh.value++;
    if (i == notificationsIndex) NotificationService.instance.toutMarquerLu();
    tabIndex.value = i;
  }

  /// Opens the screen named in a notification.
  static void openScreen(String? screen, {required bool isAdmin}) {
    final i = (isAdmin ? _adminScreens : _employeeScreens)[screen];
    if (i != null) selectTab(i);
  }
}

class MenuButton extends StatelessWidget {
  const MenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.menu),
      tooltip: "Menu",
      onPressed: NavState.openDrawer,
    );
  }
}