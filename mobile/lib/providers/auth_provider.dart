import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/foundation.dart";
import "../api_client.dart";
import "../models/app_notification.dart";
import "../services/notification_service.dart";

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? user;
  int? backendUserId;
  bool loading = false;
  String? error;
  bool _registering = false;

  String? _role;
  String? get role => _role;
  bool get isAdmin => _role == "admin";

  AuthProvider() {
    user = _auth.currentUser;
    _auth.authStateChanges().listen((u) {
      user = u;
      if (u == null) {
        backendUserId = null;
        _role = null;
      } else if (!_registering) {
        _syncBackend(u.email ?? "", u.displayName ?? "");
      }
      notifyListeners();
    });
  }

  Future<void> _syncBackend(String email, String nom) async {
    if (email.isEmpty) return;
    try {
      final res = await ApiClient.post("utilisateurs/sync", {
        "email": email,
        "nom": nom,
      });
      backendUserId = (res["id"] as num?)?.toInt();
      _role = res["role"] as String?;
      notifyListeners();
    } catch (_) {
      // Backend indisponible : retrySync() ou prochaine connexion.
    }
  }

  Future<bool> signIn(String email, String password) {
    return _run(() async {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    });
  }

  Future<bool> register(String nom, String email, String password) {
    return _run(() async {
      _registering = true;
      try {
        final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        await cred.user?.updateDisplayName(nom.trim());
        await _saveProfile(cred.user!, nom.trim());
        await _syncBackend(email.trim(), nom.trim());
        await NotificationService.instance.send(
          to: [NotificationService.toAdmins],
          type: NotifType.newEmployee,
          data: {"name": nom.trim()},
          screen: "dashboard",
        );
      } finally {
        _registering = false;
      }
    });
  }

  Future<bool> signInWithGoogle() {
    return _run(() async {
      final provider = GoogleAuthProvider();
      final UserCredential cred;
      if (kIsWeb) {
        cred = await _auth.signInWithPopup(provider);
      } else {
        cred = await _auth.signInWithProvider(provider);
      }
      final u = cred.user;
      if (u != null) {
        if (u != null) {
          await _saveProfile(u, u.displayName ?? "");
          if (cred.additionalUserInfo?.isNewUser == true) {
            await NotificationService.instance.send(
              to: [NotificationService.toAdmins],
              type: NotifType.newEmployee,
              data: {"name": u.displayName ?? u.email ?? ""},
              screen: "dashboard",
            );
          }
        }
      }
    });
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> _saveProfile(User u, String nom) {
    return _db.collection("users").doc(u.uid).set({
      "nom": nom,
      "email": u.email,
      "createdAt": FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> retrySync() async {
    final u = user;
    if (u != null) {
      await _syncBackend(u.email ?? "", u.displayName ?? "");
    }
  }

  Future<bool> _run(Future<void> Function() action) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      loading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
        String _message(String code) => code;
    } catch (e) {
        error = "unknown";
    }
    loading = false;
    notifyListeners();
    return false;
  }

  String _message(String code) {
    switch (code) {
      case "invalid-email":
        return "Adresse email invalide.";
      case "user-not-found":
      case "wrong-password":
      case "invalid-credential":
        return "Email ou mot de passe incorrect.";
      case "email-already-in-use":
        return "Cet email est deja utilise.";
      case "weak-password":
        return "Mot de passe trop faible (6 caracteres minimum).";
      case "network-request-failed":
        return "Probleme de connexion reseau.";
      case "popup-closed-by-user":
      case "canceled":
        return "Connexion annulee.";
      default:
        return "Erreur d'authentification ($code).";
    }
  }
}