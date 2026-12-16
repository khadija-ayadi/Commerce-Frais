import "package:flutter/material.dart";
import "package:firebase_core/firebase_core.dart";
import "package:provider/provider.dart";
import "firebase_options.dart"; // CHECK: remove if you don't have this file
import "l10n/app_localizations.dart";
import "app_theme.dart";
import "providers/auth_provider.dart";
import "providers/theme_provider.dart";
import "providers/locale_provider.dart";
import "routes.dart";
import "screens/login_screen.dart";
import "screens/home_shell.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // CHECK: if you have no firebase_options.dart, use: await Firebase.initializeApp();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final themeProvider = ThemeProvider();
  final localeProvider = LocaleProvider();
  await Future.wait([themeProvider.load(), localeProvider.load()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: localeProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().mode;
    final locale = context.watch<LocaleProvider>().locale;

    return MaterialApp(
      title: "Commerce Frais",
      debugShowCheckedModeBanner: false,
      theme: AppThemes.light(),
      darkTheme: AppThemes.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // CHECK: use whatever your AppRoutes defines (routes: or onGenerateRoute:)
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return user == null ? const LoginScreen() : const HomeShell();
  }
}