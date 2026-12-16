enum NotifType {
  orderConfirmed,
  restockRequested,
  custom,
  newRequest,
  stockAlert,
  newEmployee,
  requestApproved,
  requestRejected,
  requestReceived,
}

class AppNotification {
  final String? id; 
  final NotifType type;
  final Map<String, dynamic> data;

  final String? titre;
  final String? message;

  
  final String? screen;

  final DateTime date;
  bool lue;

  AppNotification({
    this.id,
    required this.type,
    this.data = const {},
    this.titre,
    this.message,
    this.screen,
    required this.date,
    this.lue = false,
  });
}