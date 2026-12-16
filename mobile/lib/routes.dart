import "package:flutter/material.dart";
import "screens/auth_gate.dart";
import "screens/catalogue_screen.dart";
import "screens/previsions_screen.dart";
import "screens/register_screen.dart";

class AppRoutes {
  static const root = "/";
  static const register = "/register";

  // Navigator principal de l'application
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case register:
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );
      case root:
      default:
        return MaterialPageRoute(
          builder: (_) => const AuthGate(),
          settings: settings,
        );
    }
  }

  // Navigator imbrique de l'onglet Catalogue
  static Route<dynamic> onGenerateCatalogueRoute(RouteSettings settings) {
    switch (settings.name) {
      case "/previsions":
        return MaterialPageRoute(
          builder: (_) => PrevisionsScreen(),
          settings: settings,
        );
      case "/":
      default:
        return MaterialPageRoute(
          builder: (_) => const CatalogueScreen(),
          settings: settings,
        );
    }
  }
}