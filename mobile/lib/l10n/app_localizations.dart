import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commerce Frais'**
  String get appTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connecte-toi pour continuer'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signIn;

  /// No description provided for @continueWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get continueWithGoogle;

  /// No description provided for @noAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas de compte ? Créer un compte'**
  String get noAccount;

  /// No description provided for @genericError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur'**
  String get genericError;

  /// No description provided for @emailRequired.
  ///
  /// In fr, this message translates to:
  /// **'Email obligatoire'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Email invalide'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe obligatoire'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Minimum {min} caractères'**
  String passwordTooShort(int min);

  /// No description provided for @fieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get fieldRequired;

  /// No description provided for @numberInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Nombre invalide'**
  String get numberInvalid;

  /// No description provided for @numberMustBePositive.
  ///
  /// In fr, this message translates to:
  /// **'La valeur doit être supérieure à 0'**
  String get numberMustBePositive;

  /// No description provided for @navCatalogue.
  ///
  /// In fr, this message translates to:
  /// **'Catalogue'**
  String get navCatalogue;

  /// No description provided for @navOrders.
  ///
  /// In fr, this message translates to:
  /// **'Demandes'**
  String get navOrders;

  /// No description provided for @navNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @drawerMyOrders.
  ///
  /// In fr, this message translates to:
  /// **'Mes demandes'**
  String get drawerMyOrders;

  /// No description provided for @drawerSettings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get drawerSettings;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get logout;

  /// No description provided for @guest.
  ///
  /// In fr, this message translates to:
  /// **'Invité'**
  String get guest;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @noNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification pour le moment.'**
  String get noNotifications;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @defaultUserName.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur'**
  String get defaultUserName;

  /// No description provided for @name.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get name;

  /// No description provided for @serverAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte serveur'**
  String get serverAccount;

  /// No description provided for @syncedWithId.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisé (id {id})'**
  String syncedWithId(int id);

  /// No description provided for @notSynced.
  ///
  /// In fr, this message translates to:
  /// **'Non synchronisé'**
  String get notSynced;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @darkMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode sombre'**
  String get darkMode;

  /// No description provided for @appearance.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get appearance;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// No description provided for @fullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fullName;

  /// No description provided for @confirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get passwordsDontMatch;

  /// No description provided for @signUp.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get signUp;

  /// No description provided for @nameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est obligatoire'**
  String get nameRequired;

  /// No description provided for @loadProductsError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les produits.'**
  String get loadProductsError;

  /// No description provided for @noProducts.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit pour le moment.'**
  String get noProducts;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @pricePerUnit.
  ///
  /// In fr, this message translates to:
  /// **'{price} DT / {unit}'**
  String pricePerUnit(String price, String unit);

  /// No description provided for @currencyAmount.
  ///
  /// In fr, this message translates to:
  /// **'{amount} DT'**
  String currencyAmount(String amount);

  /// No description provided for @orderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get orderTitle;

  /// No description provided for @orderPlaced.
  ///
  /// In fr, this message translates to:
  /// **'Commande passée !'**
  String get orderPlaced;

  /// No description provided for @backToCatalogue.
  ///
  /// In fr, this message translates to:
  /// **'Retour au catalogue'**
  String get backToCatalogue;

  /// No description provided for @quantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get quantity;

  /// No description provided for @total.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @confirmOrder.
  ///
  /// In fr, this message translates to:
  /// **'Valider la commande'**
  String get confirmOrder;

  /// No description provided for @orderError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la commande. Réessaie.'**
  String get orderError;

  /// No description provided for @insufficientStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock insuffisant. Maximum disponible : {qty}'**
  String insufficientStock(num qty);

  /// No description provided for @accountNotSynced.
  ///
  /// In fr, this message translates to:
  /// **'Compte non synchronisé avec le serveur. Reconnecte-toi.'**
  String get accountNotSynced;

  /// No description provided for @trendUp.
  ///
  /// In fr, this message translates to:
  /// **'En hausse'**
  String get trendUp;

  /// No description provided for @trendDown.
  ///
  /// In fr, this message translates to:
  /// **'En baisse'**
  String get trendDown;

  /// No description provided for @trendStable.
  ///
  /// In fr, this message translates to:
  /// **'Stable'**
  String get trendStable;

  /// No description provided for @salesTrend.
  ///
  /// In fr, this message translates to:
  /// **'Tendance des ventes : {trend}'**
  String salesTrend(String trend);

  /// No description provided for @lowStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock faible : {qty} restant(s)'**
  String lowStock(num qty);

  /// No description provided for @stockAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Stock disponible : {qty}'**
  String stockAvailable(num qty);

  /// No description provided for @notifOrderConfirmedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande confirmée'**
  String get notifOrderConfirmedTitle;

  /// No description provided for @notifOrderConfirmedBody.
  ///
  /// In fr, this message translates to:
  /// **'{product} x {qty} - statut : en cours'**
  String notifOrderConfirmedBody(String product, num qty);

  /// No description provided for @productQty.
  ///
  /// In fr, this message translates to:
  /// **'{product} x {qty}'**
  String productQty(String product, num qty);

  /// No description provided for @tabAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get tabAll;

  /// No description provided for @tabInProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get tabInProgress;

  /// No description provided for @tabDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Livrées'**
  String get tabDelivered;

  /// No description provided for @tabCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulées'**
  String get tabCancelled;

  /// No description provided for @statusInProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get statusInProgress;

  /// No description provided for @statusDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Livrée'**
  String get statusDelivered;

  /// No description provided for @statusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get statusCancelled;

  /// No description provided for @orderAction.
  ///
  /// In fr, this message translates to:
  /// **'Commander'**
  String get orderAction;

  /// No description provided for @howManyToOrder.
  ///
  /// In fr, this message translates to:
  /// **'Combien voulez-vous commander ?'**
  String get howManyToOrder;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @role.
  ///
  /// In fr, this message translates to:
  /// **'Rôle'**
  String get role;

  /// No description provided for @roleAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Administrateur'**
  String get roleAdmin;

  /// No description provided for @roleEmployee.
  ///
  /// In fr, this message translates to:
  /// **'Employé'**
  String get roleEmployee;

  /// No description provided for @confirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirm;

  /// No description provided for @navDashboard.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord'**
  String get navDashboard;

  /// No description provided for @navStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock'**
  String get navStock;

  /// No description provided for @addProduct.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un produit'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le produit'**
  String get editProduct;

  /// No description provided for @productName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du produit'**
  String get productName;

  /// No description provided for @categoryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get categoryLabel;

  /// No description provided for @quantityInStore.
  ///
  /// In fr, this message translates to:
  /// **'Quantité en magasin'**
  String get quantityInStore;

  /// No description provided for @alertThreshold.
  ///
  /// In fr, this message translates to:
  /// **'Seuil d\'alerte'**
  String get alertThreshold;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @productSaved.
  ///
  /// In fr, this message translates to:
  /// **'Produit enregistré.'**
  String get productSaved;

  /// No description provided for @productExists.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit existe déjà.'**
  String get productExists;

  /// No description provided for @saveError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer. Réessaie.'**
  String get saveError;

  /// No description provided for @numberMustBeNonNegative.
  ///
  /// In fr, this message translates to:
  /// **'La valeur ne peut pas être négative'**
  String get numberMustBeNonNegative;

  /// No description provided for @statEmployees.
  ///
  /// In fr, this message translates to:
  /// **'Employés'**
  String get statEmployees;

  /// No description provided for @dashboardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord'**
  String get dashboardTitle;

  /// No description provided for @myRequests.
  ///
  /// In fr, this message translates to:
  /// **'Mes demandes'**
  String get myRequests;

  /// No description provided for @requestNumber.
  ///
  /// In fr, this message translates to:
  /// **'Demande #{id}'**
  String requestNumber(int id);

  /// No description provided for @tabPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get tabPending;

  /// No description provided for @tabApproved.
  ///
  /// In fr, this message translates to:
  /// **'Validées'**
  String get tabApproved;

  /// No description provided for @tabReceived.
  ///
  /// In fr, this message translates to:
  /// **'Reçues'**
  String get tabReceived;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In fr, this message translates to:
  /// **'Validée'**
  String get statusApproved;

  /// No description provided for @statusReceived.
  ///
  /// In fr, this message translates to:
  /// **'Reçue'**
  String get statusReceived;

  /// No description provided for @statusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Rejetée'**
  String get statusRejected;

  /// No description provided for @noRequestsInCategory.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande dans cette catégorie.'**
  String get noRequestsInCategory;

  /// No description provided for @loadRequestsError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les demandes.'**
  String get loadRequestsError;

  /// No description provided for @requestQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité demandée : {qty}'**
  String requestQuantity(num qty);

  /// No description provided for @notifRestockTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée'**
  String get notifRestockTitle;

  /// No description provided for @notifRestockBody.
  ///
  /// In fr, this message translates to:
  /// **'{product} x {qty} - en attente de validation'**
  String notifRestockBody(String product, num qty);

  /// No description provided for @statProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get statProducts;

  /// No description provided for @deleteProduct.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get deleteProduct;

  /// No description provided for @accountInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations du compte'**
  String get accountInfo;

  /// No description provided for @navRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes'**
  String get navRequests;

  /// No description provided for @adminRequestsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demandes de réapprovisionnement'**
  String get adminRequestsTitle;

  /// No description provided for @approveAction.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get approveAction;

  /// No description provided for @rejectAction.
  ///
  /// In fr, this message translates to:
  /// **'Rejeter'**
  String get rejectAction;

  /// No description provided for @payAction.
  ///
  /// In fr, this message translates to:
  /// **'Payer'**
  String get payAction;

  /// No description provided for @receiveAction.
  ///
  /// In fr, this message translates to:
  /// **'Marquer reçue'**
  String get receiveAction;

  /// No description provided for @requestsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} demande(s)'**
  String requestsCount(int count);

  /// No description provided for @paidWith.
  ///
  /// In fr, this message translates to:
  /// **'Payé : {method}'**
  String paidWith(String method);

  /// No description provided for @payCard.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get payCard;

  /// No description provided for @payCash.
  ///
  /// In fr, this message translates to:
  /// **'Espèces'**
  String get payCash;

  /// No description provided for @paymentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get paymentTitle;

  /// No description provided for @paymentAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant (TND)'**
  String get paymentAmount;

  /// No description provided for @cardNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de carte'**
  String get cardNumber;

  /// No description provided for @cardExpiry.
  ///
  /// In fr, this message translates to:
  /// **'Expiration (MM/AA)'**
  String get cardExpiry;

  /// No description provided for @cardCvc.
  ///
  /// In fr, this message translates to:
  /// **'CVC'**
  String get cardCvc;

  /// No description provided for @testModeNote.
  ///
  /// In fr, this message translates to:
  /// **'Mode test : aucun vrai paiement n\'est effectué. Carte de test : 4242 4242 4242 4242.'**
  String get testModeNote;

  /// No description provided for @confirmPayment.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le paiement'**
  String get confirmPayment;

  /// No description provided for @paymentSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Paiement enregistré.'**
  String get paymentSuccess;

  /// No description provided for @cardInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de carte invalide'**
  String get cardInvalid;

  /// No description provided for @expiryInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Date invalide ou expirée'**
  String get expiryInvalid;

  /// No description provided for @cvcInvalid.
  ///
  /// In fr, this message translates to:
  /// **'CVC invalide'**
  String get cvcInvalid;

  /// No description provided for @amountInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Montant invalide'**
  String get amountInvalid;

  /// No description provided for @stockUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Stock mis à jour.'**
  String get stockUpdated;

  /// No description provided for @actionError.
  ///
  /// In fr, this message translates to:
  /// **'Action impossible. Réessaie.'**
  String get actionError;

  /// No description provided for @preferences.
  ///
  /// In fr, this message translates to:
  /// **'Préférences'**
  String get preferences;

  /// No description provided for @notifNewRequestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle demande'**
  String get notifNewRequestTitle;

  /// No description provided for @notifNewRequestBody.
  ///
  /// In fr, this message translates to:
  /// **'{employee} demande {qty} x {product}'**
  String notifNewRequestBody(String employee, num qty, String product);

  /// No description provided for @notifStockOutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rupture de stock'**
  String get notifStockOutTitle;

  /// No description provided for @notifStockOutBody.
  ///
  /// In fr, this message translates to:
  /// **'{product} : stock à 0'**
  String notifStockOutBody(String product);

  /// No description provided for @notifStockLowTitle.
  ///
  /// In fr, this message translates to:
  /// **'Stock faible'**
  String get notifStockLowTitle;

  /// No description provided for @notifStockLowBody.
  ///
  /// In fr, this message translates to:
  /// **'{product} : {qty} restant(s)'**
  String notifStockLowBody(String product, num qty);

  /// No description provided for @notifNewEmployeeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel employé'**
  String get notifNewEmployeeTitle;

  /// No description provided for @notifNewEmployeeBody.
  ///
  /// In fr, this message translates to:
  /// **'{name} vient de créer un compte'**
  String notifNewEmployeeBody(String name);

  /// No description provided for @notifApprovedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande validée'**
  String get notifApprovedTitle;

  /// No description provided for @notifApprovedBody.
  ///
  /// In fr, this message translates to:
  /// **'Ta demande de {product} ({qty}) est validée'**
  String notifApprovedBody(String product, num qty);

  /// No description provided for @notifRejectedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande rejetée'**
  String get notifRejectedTitle;

  /// No description provided for @notifRejectedBody.
  ///
  /// In fr, this message translates to:
  /// **'Ta demande de {product} ({qty}) est rejetée'**
  String notifRejectedBody(String product, num qty);

  /// No description provided for @notifReceivedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réception confirmée'**
  String get notifReceivedTitle;

  /// No description provided for @notifReceivedBody.
  ///
  /// In fr, this message translates to:
  /// **'{product} : réception confirmée, stock mis à jour'**
  String notifReceivedBody(String product);

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Tu devras te reconnecter pour accéder à l\'application.'**
  String get logoutConfirmBody;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce produit ?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'{name} sera supprimé définitivement.'**
  String deleteConfirmBody(String name);

  /// No description provided for @productDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Produit supprimé.'**
  String get productDeleted;

  /// No description provided for @deleteError.
  ///
  /// In fr, this message translates to:
  /// **'Suppression impossible. Le produit est peut-être utilisé dans des commandes.'**
  String get deleteError;

  /// No description provided for @statLowStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock faible'**
  String get statLowStock;

  /// No description provided for @statOutOfStock.
  ///
  /// In fr, this message translates to:
  /// **'Ruptures'**
  String get statOutOfStock;

  /// No description provided for @supplierName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du fournisseur'**
  String get supplierName;

  /// No description provided for @supplierPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone du fournisseur'**
  String get supplierPhone;

  /// No description provided for @supplierNameInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Nom du fournisseur obligatoire'**
  String get supplierNameInvalid;

  /// No description provided for @supplierPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Numéro invalide (8 chiffres minimum)'**
  String get supplierPhoneInvalid;

  /// No description provided for @supplierInfo.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur : {name} ({phone})'**
  String supplierInfo(String name, String phone);

  /// No description provided for @toRestock.
  ///
  /// In fr, this message translates to:
  /// **'À réapprovisionner'**
  String get toRestock;

  /// No description provided for @allStocked.
  ///
  /// In fr, this message translates to:
  /// **'Tout le stock est suffisant.'**
  String get allStocked;

  /// No description provided for @stockNotSet.
  ///
  /// In fr, this message translates to:
  /// **'Stock non défini'**
  String get stockNotSet;

  /// No description provided for @outOfStock.
  ///
  /// In fr, this message translates to:
  /// **'Rupture de stock'**
  String get outOfStock;

  /// No description provided for @productDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails du produit'**
  String get productDetails;

  /// No description provided for @adjustStock.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour le stock'**
  String get adjustStock;

  /// No description provided for @saveStock.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le stock'**
  String get saveStock;

  /// No description provided for @requestSent.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée !'**
  String get requestSent;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// No description provided for @resetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser le mot de passe'**
  String get resetTitle;

  /// No description provided for @resetInstructions.
  ///
  /// In fr, this message translates to:
  /// **'Entre ton email, nous t\'enverrons un lien pour choisir un nouveau mot de passe.'**
  String get resetInstructions;

  /// No description provided for @sendResetLink.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get sendResetLink;

  /// No description provided for @resetSent.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe pour cet email, un lien vient d\'être envoyé.'**
  String get resetSent;

  /// No description provided for @authInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email invalide.'**
  String get authInvalidEmail;

  /// No description provided for @authWrongCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Email ou mot de passe incorrect.'**
  String get authWrongCredentials;

  /// No description provided for @authEmailInUse.
  ///
  /// In fr, this message translates to:
  /// **'Cet email est déjà utilisé.'**
  String get authEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop faible (6 caractères minimum).'**
  String get authWeakPassword;

  /// No description provided for @authNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Problème de connexion réseau.'**
  String get authNetwork;

  /// No description provided for @authCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Connexion annulée.'**
  String get authCancelled;

  /// No description provided for @authTooMany.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessaie plus tard.'**
  String get authTooMany;

  /// No description provided for @authUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessaie.'**
  String get authUnknown;

  /// No description provided for @loadOrdersError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les commandes.'**
  String get loadOrdersError;

  /// No description provided for @syncingAccount.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation du compte avec le serveur...'**
  String get syncingAccount;

  /// No description provided for @noOrdersInCategory.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande dans cette catégorie.'**
  String get noOrdersInCategory;

  /// No description provided for @orderNumber.
  ///
  /// In fr, this message translates to:
  /// **'Commande #{id}'**
  String orderNumber(int id);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
