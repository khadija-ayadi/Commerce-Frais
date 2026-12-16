import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "../providers/auth_provider.dart";
import "../state/nav_state.dart";
import "../services/notification_service.dart";
import "../utils/context_ext.dart";
import "../utils/notif_text.dart";

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    return Scaffold(
      appBar: AppBar(
        leading: const MenuButton(),
        title: Text(context.t.notificationsTitle),
      ),
      body: ValueListenableBuilder(
        valueListenable: NotificationService.instance.notifications,
        builder: (context, notifs, _) {
          if (notifs.isEmpty) {
            return Center(child: Text(context.t.noNotifications));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notifs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final n = notifs[index];
              final tappable = n.screen != null;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: tappable
                    ? () => NavState.openScreen(n.screen, isAdmin: isAdmin)
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.cs.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: context.cs.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: context.cs.secondary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.title(context.t),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              n.body(context.t),
                              style: TextStyle(color: context.muted),
                            ),
                          ],
                        ),
                      ),
                      if (tappable)
                        Icon(Icons.chevron_right, color: context.muted),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}