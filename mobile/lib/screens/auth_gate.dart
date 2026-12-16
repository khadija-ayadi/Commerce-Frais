import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "../providers/auth_provider.dart";
import "../utils/context_ext.dart";
import "home_shell.dart";
import "login_screen.dart";

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.user == null) return const LoginScreen();
    if (auth.backendUserId == null || auth.role == null) {
      return const _RoleLoading();
    }
    return const HomeShell();
  }
}

class _RoleLoading extends StatelessWidget {
  const _RoleLoading();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(t.syncingAccount),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: context.read<AuthProvider>().retrySync,
              child: Text(t.retry),
            ),
            TextButton(
              onPressed: context.read<AuthProvider>().signOut,
              child: Text(t.logout),
            ),
          ],
        ),
      ),
    );
  }
}