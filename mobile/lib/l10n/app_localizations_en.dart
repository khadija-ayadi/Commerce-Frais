// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Commerce Frais';

  @override
  String get loginSubtitle => 'Sign in to continue';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get noAccount => 'No account? Create one';

  @override
  String get genericError => 'Error';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get emailInvalid => 'Invalid email';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String passwordTooShort(int min) {
    return 'At least $min characters';
  }

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get numberInvalid => 'Invalid number';

  @override
  String get numberMustBePositive => 'The value must be greater than 0';

  @override
  String get navCatalogue => 'Catalogue';

  @override
  String get navOrders => 'Requests';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profile';

  @override
  String get drawerMyOrders => 'My requests';

  @override
  String get drawerSettings => 'Settings';

  @override
  String get logout => 'Log out';

  @override
  String get guest => 'Guest';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noNotifications => 'No notifications yet.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get defaultUserName => 'User';

  @override
  String get name => 'Name';

  @override
  String get serverAccount => 'Server account';

  @override
  String syncedWithId(int id) {
    return 'Synced (id $id)';
  }

  @override
  String get notSynced => 'Not synced';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get appearance => 'Appearance';

  @override
  String get createAccount => 'Create an account';

  @override
  String get fullName => 'Full name';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsDontMatch => 'Passwords do not match.';

  @override
  String get signUp => 'Sign up';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get loadProductsError => 'Unable to load products.';

  @override
  String get noProducts => 'No products yet.';

  @override
  String get retry => 'Retry';

  @override
  String pricePerUnit(String price, String unit) {
    return '$price DT / $unit';
  }

  @override
  String currencyAmount(String amount) {
    return '$amount DT';
  }

  @override
  String get orderTitle => 'Order';

  @override
  String get orderPlaced => 'Order placed!';

  @override
  String get backToCatalogue => 'Back to catalogue';

  @override
  String get quantity => 'Quantity';

  @override
  String get total => 'Total';

  @override
  String get confirmOrder => 'Confirm order';

  @override
  String get orderError => 'Error while placing the order. Try again.';

  @override
  String insufficientStock(num qty) {
    return 'Insufficient stock. Maximum available: $qty';
  }

  @override
  String get accountNotSynced =>
      'Account not synced with the server. Please log in again.';

  @override
  String get trendUp => 'Rising';

  @override
  String get trendDown => 'Falling';

  @override
  String get trendStable => 'Stable';

  @override
  String salesTrend(String trend) {
    return 'Sales trend: $trend';
  }

  @override
  String lowStock(num qty) {
    return 'Low stock: $qty left';
  }

  @override
  String stockAvailable(num qty) {
    return 'Stock available: $qty';
  }

  @override
  String get notifOrderConfirmedTitle => 'Order confirmed';

  @override
  String notifOrderConfirmedBody(String product, num qty) {
    return '$product x $qty - status: in progress';
  }

  @override
  String productQty(String product, num qty) {
    return '$product x $qty';
  }

  @override
  String get tabAll => 'All';

  @override
  String get tabInProgress => 'In progress';

  @override
  String get tabDelivered => 'Delivered';

  @override
  String get tabCancelled => 'Cancelled';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get orderAction => 'Order';

  @override
  String get howManyToOrder => 'How many do you want to order?';

  @override
  String get cancel => 'Cancel';

  @override
  String get role => 'Role';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleEmployee => 'Employee';

  @override
  String get confirm => 'Confirm';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navStock => 'Stock';

  @override
  String get addProduct => 'Add a product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get productName => 'Product name';

  @override
  String get categoryLabel => 'Category';

  @override
  String get quantityInStore => 'Quantity in store';

  @override
  String get alertThreshold => 'Alert threshold';

  @override
  String get save => 'Save';

  @override
  String get productSaved => 'Product saved.';

  @override
  String get productExists => 'This product already exists.';

  @override
  String get saveError => 'Unable to save. Try again.';

  @override
  String get numberMustBeNonNegative => 'The value cannot be negative';

  @override
  String get statEmployees => 'Employees';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get myRequests => 'My requests';

  @override
  String requestNumber(int id) {
    return 'Request #$id';
  }

  @override
  String get tabPending => 'Pending';

  @override
  String get tabApproved => 'Approved';

  @override
  String get tabReceived => 'Received';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusReceived => 'Received';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get noRequestsInCategory => 'No requests in this category.';

  @override
  String get loadRequestsError => 'Unable to load requests.';

  @override
  String requestQuantity(num qty) {
    return 'Requested quantity: $qty';
  }

  @override
  String get notifRestockTitle => 'Request sent';

  @override
  String notifRestockBody(String product, num qty) {
    return '$product x $qty - waiting for approval';
  }

  @override
  String get statProducts => 'Products';

  @override
  String get deleteProduct => 'Delete';

  @override
  String get accountInfo => 'Account information';

  @override
  String get navRequests => 'Requests';

  @override
  String get adminRequestsTitle => 'Restock requests';

  @override
  String get approveAction => 'Approve';

  @override
  String get rejectAction => 'Reject';

  @override
  String get payAction => 'Pay';

  @override
  String get receiveAction => 'Mark as received';

  @override
  String requestsCount(int count) {
    return '$count request(s)';
  }

  @override
  String paidWith(String method) {
    return 'Paid: $method';
  }

  @override
  String get payCard => 'Card';

  @override
  String get payCash => 'Cash';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get paymentAmount => 'Amount (TND)';

  @override
  String get cardNumber => 'Card number';

  @override
  String get cardExpiry => 'Expiry (MM/YY)';

  @override
  String get cardCvc => 'CVC';

  @override
  String get testModeNote =>
      'Test mode: no real payment is made. Test card: 4242 4242 4242 4242.';

  @override
  String get confirmPayment => 'Confirm payment';

  @override
  String get paymentSuccess => 'Payment recorded.';

  @override
  String get cardInvalid => 'Invalid card number';

  @override
  String get expiryInvalid => 'Invalid or expired date';

  @override
  String get cvcInvalid => 'Invalid CVC';

  @override
  String get amountInvalid => 'Invalid amount';

  @override
  String get stockUpdated => 'Stock updated.';

  @override
  String get actionError => 'Action failed. Try again.';

  @override
  String get preferences => 'Preferences';

  @override
  String get notifNewRequestTitle => 'New request';

  @override
  String notifNewRequestBody(String employee, num qty, String product) {
    return '$employee requests $qty x $product';
  }

  @override
  String get notifStockOutTitle => 'Out of stock';

  @override
  String notifStockOutBody(String product) {
    return '$product: stock at 0';
  }

  @override
  String get notifStockLowTitle => 'Low stock';

  @override
  String notifStockLowBody(String product, num qty) {
    return '$product: $qty left';
  }

  @override
  String get notifNewEmployeeTitle => 'New employee';

  @override
  String notifNewEmployeeBody(String name) {
    return '$name has just created an account';
  }

  @override
  String get notifApprovedTitle => 'Request approved';

  @override
  String notifApprovedBody(String product, num qty) {
    return 'Your request for $product ($qty) was approved';
  }

  @override
  String get notifRejectedTitle => 'Request rejected';

  @override
  String notifRejectedBody(String product, num qty) {
    return 'Your request for $product ($qty) was rejected';
  }

  @override
  String get notifReceivedTitle => 'Delivery confirmed';

  @override
  String notifReceivedBody(String product) {
    return '$product: delivery confirmed, stock updated';
  }

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get logoutConfirmBody =>
      'You will need to sign in again to use the app.';

  @override
  String get deleteConfirmTitle => 'Delete this product?';

  @override
  String deleteConfirmBody(String name) {
    return '$name will be permanently deleted.';
  }

  @override
  String get productDeleted => 'Product deleted.';

  @override
  String get deleteError =>
      'Unable to delete. The product may be used in orders.';

  @override
  String get statLowStock => 'Low stock';

  @override
  String get statOutOfStock => 'Out of stock';

  @override
  String get supplierName => 'Supplier name';

  @override
  String get supplierPhone => 'Supplier phone';

  @override
  String get supplierNameInvalid => 'Supplier name is required';

  @override
  String get supplierPhoneInvalid => 'Invalid number (at least 8 digits)';

  @override
  String supplierInfo(String name, String phone) {
    return 'Supplier: $name ($phone)';
  }

  @override
  String get toRestock => 'To restock';

  @override
  String get allStocked => 'All stock levels are fine.';

  @override
  String get stockNotSet => 'Stock not set';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get productDetails => 'Product details';

  @override
  String get adjustStock => 'Update stock';

  @override
  String get saveStock => 'Save stock';

  @override
  String get requestSent => 'Request sent!';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetTitle => 'Reset password';

  @override
  String get resetInstructions =>
      'Enter your email and we\'ll send you a link to choose a new password.';

  @override
  String get sendResetLink => 'Send link';

  @override
  String get resetSent =>
      'If an account exists for this email, a link has just been sent.';

  @override
  String get authInvalidEmail => 'Invalid email address.';

  @override
  String get authWrongCredentials => 'Incorrect email or password.';

  @override
  String get authEmailInUse => 'This email is already in use.';

  @override
  String get authWeakPassword => 'Password too weak (6 characters minimum).';

  @override
  String get authNetwork => 'Network connection problem.';

  @override
  String get authCancelled => 'Sign-in cancelled.';

  @override
  String get authTooMany => 'Too many attempts. Try again later.';

  @override
  String get authUnknown => 'Something went wrong. Try again.';

  @override
  String get loadOrdersError => 'Unable to load orders.';

  @override
  String get syncingAccount => 'Syncing your account with the server...';

  @override
  String get noOrdersInCategory => 'No orders in this category.';

  @override
  String orderNumber(int id) {
    return 'Order #$id';
  }
}
