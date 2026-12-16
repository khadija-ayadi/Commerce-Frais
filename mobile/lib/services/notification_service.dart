import "dart:async";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "../models/app_notification.dart";

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String toAdmins = "role:admin";
  static String toEmail(String email) => "email:${email.trim().toLowerCase()}";

  final ValueNotifier<List<AppNotification>> notifications =
      ValueNotifier<List<AppNotification>>([]);

  final List<AppNotification> _local = [];
  List<AppNotification> _remote = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  String? _uid;

  int get nonLues => notifications.value.where((n) => !n.lue).length;

  /// Listens to the notifications addressed to this user (and to admins, if admin).
  void start({required String uid, required String email, required bool isAdmin}) {
    _sub?.cancel();
    _remote = [];
    _uid = uid;
    final targets = [toEmail(email), if (isAdmin) toAdmins];
    _sub = FirebaseFirestore.instance
        .collection("notifications")
        .where("to", arrayContainsAny: targets)
        .snapshots()
        .listen((snap) {
      _remote = snap.docs.map((d) => _fromDoc(d, uid)).toList();
      _merge();
    }, onError: (_) {});
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _remote = [];
    _local.clear();
    _uid = null;
    scheduleMicrotask(_merge);
  }

  AppNotification _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d, String uid) {
    final m = d.data();
    final ts = m["createdAt"];
    final readBy = List<String>.from((m["readBy"] as List?) ?? const []);
    return AppNotification(
      id: d.id,
      type: NotifType.values.firstWhere(
        (t) => t.name == m["type"],
        orElse: () => NotifType.custom,
      ),
      data: Map<String, dynamic>.from((m["data"] as Map?) ?? const {}),
      screen: m["screen"] as String?,
      date: ts is Timestamp ? ts.toDate() : DateTime.now(),
      lue: readBy.contains(uid),
    );
  }

  void _merge() {
    final all = [..._local, ..._remote]..sort((a, b) => b.date.compareTo(a.date));
    notifications.value = all;
  }

  /// Local notification, only on this device (instant feedback).
  void notify(NotifType type, [Map<String, dynamic> data = const {}]) {
    _local.add(AppNotification(type: type, data: data, date: DateTime.now()));
    _merge();
  }

  /// Fixed text (not translated). Kept so older code still compiles.
  void ajouter(String titre, String message) {
    _local.add(AppNotification(
      type: NotifType.custom,
      titre: titre,
      message: message,
      date: DateTime.now(),
    ));
    _merge();
  }

  /// Shared notification, delivered to other users through Firestore.
  Future<void> send({
    required List<String> to,
    required NotifType type,
    Map<String, dynamic> data = const {},
    String? screen,
  }) async {
    try {
      await FirebaseFirestore.instance.collection("notifications").add({
        "to": to,
        "type": type.name,
        "data": data,
        "screen": screen,
        "readBy": <String>[],
        "createdAt": FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // not blocking: the main action already succeeded
    }
  }

  void toutMarquerLu() {
    for (final n in _local) {
      n.lue = true;
    }
    final uid = _uid;
    final unreadIds = <String>[];
    for (final n in _remote) {
      if (!n.lue && n.id != null) {
        n.lue = true;
        unreadIds.add(n.id!);
      }
    }
    _merge();
    if (uid == null) return;
    for (final id in unreadIds) {
      FirebaseFirestore.instance
          .collection("notifications")
          .doc(id)
          .update({"readBy": FieldValue.arrayUnion([uid])})
          .catchError((_) {});
    }
  }
}