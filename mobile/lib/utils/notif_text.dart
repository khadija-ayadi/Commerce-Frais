import "../l10n/app_localizations.dart";
import "../models/app_notification.dart";

extension NotifText on AppNotification {
  num get _qty => (data["qty"] ?? 0) as num;
  String get _product => (data["product"] ?? "") as String;

  String title(AppLocalizations t) {
    switch (type) {
      case NotifType.orderConfirmed:
        return t.notifOrderConfirmedTitle;
      case NotifType.restockRequested:
        return t.notifRestockTitle;
      case NotifType.newRequest:
        return t.notifNewRequestTitle;
      case NotifType.stockAlert:
        return _qty <= 0 ? t.notifStockOutTitle : t.notifStockLowTitle;
      case NotifType.newEmployee:
        return t.notifNewEmployeeTitle;
      case NotifType.requestApproved:
        return t.notifApprovedTitle;
      case NotifType.requestRejected:
        return t.notifRejectedTitle;
      case NotifType.requestReceived:
        return t.notifReceivedTitle;
      case NotifType.custom:
        return titre ?? "";
    }
  }

  String body(AppLocalizations t) {
    switch (type) {
      case NotifType.orderConfirmed:
        return t.notifOrderConfirmedBody(_product, _qty);
      case NotifType.restockRequested:
        return t.notifRestockBody(_product, _qty);
      case NotifType.newRequest:
        return t.notifNewRequestBody((data["employee"] ?? "") as String, _qty, _product);
      case NotifType.stockAlert:
        return _qty <= 0
            ? t.notifStockOutBody(_product)
            : t.notifStockLowBody(_product, _qty);
      case NotifType.newEmployee:
        return t.notifNewEmployeeBody((data["name"] ?? "") as String);
      case NotifType.requestApproved:
        return t.notifApprovedBody(_product, _qty);
      case NotifType.requestRejected:
        return t.notifRejectedBody(_product, _qty);
      case NotifType.requestReceived:
        return t.notifReceivedBody(_product);
      case NotifType.custom:
        return message ?? "";
    }
  }
}