// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Commerce Frais';

  @override
  String get loginSubtitle => 'سجّل الدخول للمتابعة';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get noAccount => 'ليس لديك حساب؟ أنشئ حسابًا';

  @override
  String get genericError => 'خطأ';

  @override
  String get emailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get emailInvalid => 'البريد الإلكتروني غير صالح';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String passwordTooShort(int min) {
    return 'الحد الأدنى $min أحرف';
  }

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get numberInvalid => 'رقم غير صالح';

  @override
  String get numberMustBePositive => 'يجب أن تكون القيمة أكبر من 0';

  @override
  String get navCatalogue => 'الكتالوج';

  @override
  String get navOrders => 'الطلبات';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get drawerMyOrders => 'طلباتي';

  @override
  String get drawerSettings => 'الإعدادات';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get guest => 'زائر';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get noNotifications => 'لا توجد إشعارات حاليًا.';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get defaultUserName => 'مستخدم';

  @override
  String get name => 'الاسم';

  @override
  String get serverAccount => 'حساب الخادم';

  @override
  String syncedWithId(int id) {
    return 'متزامن (المعرّف $id)';
  }

  @override
  String get notSynced => 'غير متزامن';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get appearance => 'المظهر';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get passwordsDontMatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get signUp => 'تسجيل';

  @override
  String get nameRequired => 'الاسم مطلوب';

  @override
  String get loadProductsError => 'تعذّر تحميل المنتجات.';

  @override
  String get noProducts => 'لا توجد منتجات حاليًا.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String pricePerUnit(String price, String unit) {
    return '$price د.ت / $unit';
  }

  @override
  String currencyAmount(String amount) {
    return '$amount د.ت';
  }

  @override
  String get orderTitle => 'الطلب';

  @override
  String get orderPlaced => 'تم تقديم الطلب!';

  @override
  String get backToCatalogue => 'العودة إلى الكتالوج';

  @override
  String get quantity => 'الكمية';

  @override
  String get total => 'المجموع';

  @override
  String get confirmOrder => 'تأكيد الطلب';

  @override
  String get orderError => 'حدث خطأ أثناء الطلب. حاول مرة أخرى.';

  @override
  String insufficientStock(num qty) {
    return 'المخزون غير كافٍ. الحد الأقصى المتاح: $qty';
  }

  @override
  String get accountNotSynced =>
      'الحساب غير متزامن مع الخادم. أعد تسجيل الدخول.';

  @override
  String get trendUp => 'في ارتفاع';

  @override
  String get trendDown => 'في انخفاض';

  @override
  String get trendStable => 'مستقر';

  @override
  String salesTrend(String trend) {
    return 'اتجاه المبيعات: $trend';
  }

  @override
  String lowStock(num qty) {
    return 'مخزون منخفض: متبقٍ $qty';
  }

  @override
  String stockAvailable(num qty) {
    return 'المخزون المتوفر: $qty';
  }

  @override
  String get notifOrderConfirmedTitle => 'تم تأكيد الطلب';

  @override
  String notifOrderConfirmedBody(String product, num qty) {
    return '$product × $qty - الحالة: قيد التنفيذ';
  }

  @override
  String productQty(String product, num qty) {
    return '$product × $qty';
  }

  @override
  String get tabAll => 'الكل';

  @override
  String get tabInProgress => 'قيد التنفيذ';

  @override
  String get tabDelivered => 'تم التسليم';

  @override
  String get tabCancelled => 'ملغاة';

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusDelivered => 'تم التسليم';

  @override
  String get statusCancelled => 'ملغاة';

  @override
  String get orderAction => 'اطلب';

  @override
  String get howManyToOrder => 'كم تريد أن تطلب؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get role => 'الدور';

  @override
  String get roleAdmin => 'مسؤول';

  @override
  String get roleEmployee => 'موظف';

  @override
  String get confirm => 'تأكيد';

  @override
  String get navDashboard => 'لوحة التحكم';

  @override
  String get navStock => 'المخزون';

  @override
  String get addProduct => 'إضافة منتج';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String get productName => 'اسم المنتج';

  @override
  String get categoryLabel => 'الفئة';

  @override
  String get quantityInStore => 'الكمية في المتجر';

  @override
  String get alertThreshold => 'حد التنبيه';

  @override
  String get save => 'حفظ';

  @override
  String get productSaved => 'تم حفظ المنتج.';

  @override
  String get productExists => 'هذا المنتج موجود بالفعل.';

  @override
  String get saveError => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get numberMustBeNonNegative => 'لا يمكن أن تكون القيمة سالبة';

  @override
  String get statEmployees => 'الموظفون';

  @override
  String get dashboardTitle => 'لوحة التحكم';

  @override
  String get myRequests => 'طلبات التزويد';

  @override
  String requestNumber(int id) {
    return 'طلب التزويد رقم $id';
  }

  @override
  String get tabPending => 'قيد الانتظار';

  @override
  String get tabApproved => 'تمت الموافقة';

  @override
  String get tabReceived => 'تم الاستلام';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusApproved => 'تمت الموافقة';

  @override
  String get statusReceived => 'تم الاستلام';

  @override
  String get statusRejected => 'مرفوض';

  @override
  String get noRequestsInCategory => 'لا توجد طلبات في هذه الفئة.';

  @override
  String get loadRequestsError => 'تعذّر تحميل الطلبات.';

  @override
  String requestQuantity(num qty) {
    return 'الكمية المطلوبة: $qty';
  }

  @override
  String get notifRestockTitle => 'تم إرسال الطلب';

  @override
  String notifRestockBody(String product, num qty) {
    return '$product × $qty - بانتظار الموافقة';
  }

  @override
  String get statProducts => 'المنتجات';

  @override
  String get deleteProduct => 'حذف';

  @override
  String get accountInfo => 'معلومات الحساب';

  @override
  String get navRequests => 'الطلبات';

  @override
  String get adminRequestsTitle => 'طلبات التزويد';

  @override
  String get approveAction => 'قبول';

  @override
  String get rejectAction => 'رفض';

  @override
  String get payAction => 'دفع';

  @override
  String get receiveAction => 'تأكيد الاستلام';

  @override
  String requestsCount(int count) {
    return '$count طلب';
  }

  @override
  String paidWith(String method) {
    return 'تم الدفع: $method';
  }

  @override
  String get payCard => 'بطاقة';

  @override
  String get payCash => 'نقدًا';

  @override
  String get paymentTitle => 'الدفع';

  @override
  String get paymentAmount => 'المبلغ (د.ت)';

  @override
  String get cardNumber => 'رقم البطاقة';

  @override
  String get cardExpiry => 'تاريخ الانتهاء (شهر/سنة)';

  @override
  String get cardCvc => 'رمز الأمان';

  @override
  String get testModeNote =>
      'وضع تجريبي: لا يتم أي دفع حقيقي. بطاقة تجريبية: 4242 4242 4242 4242.';

  @override
  String get confirmPayment => 'تأكيد الدفع';

  @override
  String get paymentSuccess => 'تم تسجيل الدفع.';

  @override
  String get cardInvalid => 'رقم البطاقة غير صالح';

  @override
  String get expiryInvalid => 'تاريخ غير صالح أو منتهي';

  @override
  String get cvcInvalid => 'رمز الأمان غير صالح';

  @override
  String get amountInvalid => 'المبلغ غير صالح';

  @override
  String get stockUpdated => 'تم تحديث المخزون.';

  @override
  String get actionError => 'تعذّر تنفيذ الإجراء. حاول مرة أخرى.';

  @override
  String get preferences => 'التفضيلات';

  @override
  String get notifNewRequestTitle => 'طلب جديد';

  @override
  String notifNewRequestBody(String employee, num qty, String product) {
    return '$employee يطلب $qty × $product';
  }

  @override
  String get notifStockOutTitle => 'نفاد المخزون';

  @override
  String notifStockOutBody(String product) {
    return '$product: المخزون 0';
  }

  @override
  String get notifStockLowTitle => 'مخزون منخفض';

  @override
  String notifStockLowBody(String product, num qty) {
    return '$product: متبقٍ $qty';
  }

  @override
  String get notifNewEmployeeTitle => 'موظف جديد';

  @override
  String notifNewEmployeeBody(String name) {
    return '$name أنشأ حسابًا للتو';
  }

  @override
  String get notifApprovedTitle => 'تمت الموافقة على الطلب';

  @override
  String notifApprovedBody(String product, num qty) {
    return 'تمت الموافقة على طلبك لـ $product ($qty)';
  }

  @override
  String get notifRejectedTitle => 'تم رفض الطلب';

  @override
  String notifRejectedBody(String product, num qty) {
    return 'تم رفض طلبك لـ $product ($qty)';
  }

  @override
  String get notifReceivedTitle => 'تأكيد الاستلام';

  @override
  String notifReceivedBody(String product) {
    return '$product: تم تأكيد الاستلام وتحديث المخزون';
  }

  @override
  String get logoutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get logoutConfirmBody =>
      'ستحتاج إلى تسجيل الدخول مرة أخرى لاستخدام التطبيق.';

  @override
  String get deleteConfirmTitle => 'حذف هذا المنتج؟';

  @override
  String deleteConfirmBody(String name) {
    return 'سيتم حذف $name نهائيًا.';
  }

  @override
  String get productDeleted => 'تم حذف المنتج.';

  @override
  String get deleteError => 'تعذّر الحذف. قد يكون المنتج مستخدمًا في طلبات.';

  @override
  String get statLowStock => 'مخزون منخفض';

  @override
  String get statOutOfStock => 'نفد المخزون';

  @override
  String get supplierName => 'اسم المورد';

  @override
  String get supplierPhone => 'هاتف المورد';

  @override
  String get supplierNameInvalid => 'اسم المورد مطلوب';

  @override
  String get supplierPhoneInvalid => 'رقم غير صالح (8 أرقام على الأقل)';

  @override
  String supplierInfo(String name, String phone) {
    return 'المورد: $name ($phone)';
  }

  @override
  String get toRestock => 'للتزويد';

  @override
  String get allStocked => 'جميع مستويات المخزون كافية.';

  @override
  String get stockNotSet => 'المخزون غير محدد';

  @override
  String get outOfStock => 'نفد المخزون';

  @override
  String get productDetails => 'تفاصيل المنتج';

  @override
  String get adjustStock => 'تحديث المخزون';

  @override
  String get saveStock => 'حفظ المخزون';

  @override
  String get requestSent => 'تم إرسال الطلب!';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get resetTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get resetInstructions =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابطًا لاختيار كلمة مرور جديدة.';

  @override
  String get sendResetLink => 'إرسال الرابط';

  @override
  String get resetSent => 'إذا كان هناك حساب لهذا البريد، فقد تم إرسال رابط.';

  @override
  String get authInvalidEmail => 'عنوان البريد الإلكتروني غير صالح.';

  @override
  String get authWrongCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authEmailInUse => 'هذا البريد الإلكتروني مستخدم بالفعل.';

  @override
  String get authWeakPassword => 'كلمة المرور ضعيفة (6 أحرف على الأقل).';

  @override
  String get authNetwork => 'مشكلة في الاتصال بالشبكة.';

  @override
  String get authCancelled => 'تم إلغاء تسجيل الدخول.';

  @override
  String get authTooMany => 'محاولات كثيرة. حاول لاحقًا.';

  @override
  String get authUnknown => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get loadOrdersError => 'تعذّر تحميل الطلبات.';

  @override
  String get syncingAccount => 'جارٍ مزامنة الحساب مع الخادم...';

  @override
  String get noOrdersInCategory => 'لا توجد طلبات في هذه الفئة.';

  @override
  String orderNumber(int id) {
    return 'الطلب رقم $id';
  }
}
