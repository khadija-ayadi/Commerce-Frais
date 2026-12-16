// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Commerce Frais';

  @override
  String get loginSubtitle => 'Connecte-toi pour continuer';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mot de passe';

  @override
  String get signIn => 'Se connecter';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get noAccount => 'Pas de compte ? Créer un compte';

  @override
  String get genericError => 'Erreur';

  @override
  String get emailRequired => 'Email obligatoire';

  @override
  String get emailInvalid => 'Email invalide';

  @override
  String get passwordRequired => 'Mot de passe obligatoire';

  @override
  String passwordTooShort(int min) {
    return 'Minimum $min caractères';
  }

  @override
  String get fieldRequired => 'Champ obligatoire';

  @override
  String get numberInvalid => 'Nombre invalide';

  @override
  String get numberMustBePositive => 'La valeur doit être supérieure à 0';

  @override
  String get navCatalogue => 'Catalogue';

  @override
  String get navOrders => 'Demandes';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profil';

  @override
  String get drawerMyOrders => 'Mes demandes';

  @override
  String get drawerSettings => 'Paramètres';

  @override
  String get logout => 'Déconnexion';

  @override
  String get guest => 'Invité';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noNotifications => 'Aucune notification pour le moment.';

  @override
  String get profileTitle => 'Profil';

  @override
  String get defaultUserName => 'Utilisateur';

  @override
  String get name => 'Nom';

  @override
  String get serverAccount => 'Compte serveur';

  @override
  String syncedWithId(int id) {
    return 'Synchronisé (id $id)';
  }

  @override
  String get notSynced => 'Non synchronisé';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get language => 'Langue';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get appearance => 'Apparence';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get fullName => 'Nom complet';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get passwordsDontMatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get nameRequired => 'Le nom est obligatoire';

  @override
  String get loadProductsError => 'Impossible de charger les produits.';

  @override
  String get noProducts => 'Aucun produit pour le moment.';

  @override
  String get retry => 'Réessayer';

  @override
  String pricePerUnit(String price, String unit) {
    return '$price DT / $unit';
  }

  @override
  String currencyAmount(String amount) {
    return '$amount DT';
  }

  @override
  String get orderTitle => 'Commande';

  @override
  String get orderPlaced => 'Commande passée !';

  @override
  String get backToCatalogue => 'Retour au catalogue';

  @override
  String get quantity => 'Quantité';

  @override
  String get total => 'Total';

  @override
  String get confirmOrder => 'Valider la commande';

  @override
  String get orderError => 'Erreur lors de la commande. Réessaie.';

  @override
  String insufficientStock(num qty) {
    return 'Stock insuffisant. Maximum disponible : $qty';
  }

  @override
  String get accountNotSynced =>
      'Compte non synchronisé avec le serveur. Reconnecte-toi.';

  @override
  String get trendUp => 'En hausse';

  @override
  String get trendDown => 'En baisse';

  @override
  String get trendStable => 'Stable';

  @override
  String salesTrend(String trend) {
    return 'Tendance des ventes : $trend';
  }

  @override
  String lowStock(num qty) {
    return 'Stock faible : $qty restant(s)';
  }

  @override
  String stockAvailable(num qty) {
    return 'Stock disponible : $qty';
  }

  @override
  String get notifOrderConfirmedTitle => 'Commande confirmée';

  @override
  String notifOrderConfirmedBody(String product, num qty) {
    return '$product x $qty - statut : en cours';
  }

  @override
  String productQty(String product, num qty) {
    return '$product x $qty';
  }

  @override
  String get tabAll => 'Toutes';

  @override
  String get tabInProgress => 'En cours';

  @override
  String get tabDelivered => 'Livrées';

  @override
  String get tabCancelled => 'Annulées';

  @override
  String get statusInProgress => 'En cours';

  @override
  String get statusDelivered => 'Livrée';

  @override
  String get statusCancelled => 'Annulée';

  @override
  String get orderAction => 'Commander';

  @override
  String get howManyToOrder => 'Combien voulez-vous commander ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get role => 'Rôle';

  @override
  String get roleAdmin => 'Administrateur';

  @override
  String get roleEmployee => 'Employé';

  @override
  String get confirm => 'Confirmer';

  @override
  String get navDashboard => 'Tableau de bord';

  @override
  String get navStock => 'Stock';

  @override
  String get addProduct => 'Ajouter un produit';

  @override
  String get editProduct => 'Modifier le produit';

  @override
  String get productName => 'Nom du produit';

  @override
  String get categoryLabel => 'Catégorie';

  @override
  String get quantityInStore => 'Quantité en magasin';

  @override
  String get alertThreshold => 'Seuil d\'alerte';

  @override
  String get save => 'Enregistrer';

  @override
  String get productSaved => 'Produit enregistré.';

  @override
  String get productExists => 'Ce produit existe déjà.';

  @override
  String get saveError => 'Impossible d\'enregistrer. Réessaie.';

  @override
  String get numberMustBeNonNegative => 'La valeur ne peut pas être négative';

  @override
  String get statEmployees => 'Employés';

  @override
  String get dashboardTitle => 'Tableau de bord';

  @override
  String get myRequests => 'Mes demandes';

  @override
  String requestNumber(int id) {
    return 'Demande #$id';
  }

  @override
  String get tabPending => 'En attente';

  @override
  String get tabApproved => 'Validées';

  @override
  String get tabReceived => 'Reçues';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusApproved => 'Validée';

  @override
  String get statusReceived => 'Reçue';

  @override
  String get statusRejected => 'Rejetée';

  @override
  String get noRequestsInCategory => 'Aucune demande dans cette catégorie.';

  @override
  String get loadRequestsError => 'Impossible de charger les demandes.';

  @override
  String requestQuantity(num qty) {
    return 'Quantité demandée : $qty';
  }

  @override
  String get notifRestockTitle => 'Demande envoyée';

  @override
  String notifRestockBody(String product, num qty) {
    return '$product x $qty - en attente de validation';
  }

  @override
  String get statProducts => 'Produits';

  @override
  String get deleteProduct => 'Supprimer';

  @override
  String get accountInfo => 'Informations du compte';

  @override
  String get navRequests => 'Demandes';

  @override
  String get adminRequestsTitle => 'Demandes de réapprovisionnement';

  @override
  String get approveAction => 'Valider';

  @override
  String get rejectAction => 'Rejeter';

  @override
  String get payAction => 'Payer';

  @override
  String get receiveAction => 'Marquer reçue';

  @override
  String requestsCount(int count) {
    return '$count demande(s)';
  }

  @override
  String paidWith(String method) {
    return 'Payé : $method';
  }

  @override
  String get payCard => 'Carte';

  @override
  String get payCash => 'Espèces';

  @override
  String get paymentTitle => 'Paiement';

  @override
  String get paymentAmount => 'Montant (TND)';

  @override
  String get cardNumber => 'Numéro de carte';

  @override
  String get cardExpiry => 'Expiration (MM/AA)';

  @override
  String get cardCvc => 'CVC';

  @override
  String get testModeNote =>
      'Mode test : aucun vrai paiement n\'est effectué. Carte de test : 4242 4242 4242 4242.';

  @override
  String get confirmPayment => 'Confirmer le paiement';

  @override
  String get paymentSuccess => 'Paiement enregistré.';

  @override
  String get cardInvalid => 'Numéro de carte invalide';

  @override
  String get expiryInvalid => 'Date invalide ou expirée';

  @override
  String get cvcInvalid => 'CVC invalide';

  @override
  String get amountInvalid => 'Montant invalide';

  @override
  String get stockUpdated => 'Stock mis à jour.';

  @override
  String get actionError => 'Action impossible. Réessaie.';

  @override
  String get preferences => 'Préférences';

  @override
  String get notifNewRequestTitle => 'Nouvelle demande';

  @override
  String notifNewRequestBody(String employee, num qty, String product) {
    return '$employee demande $qty x $product';
  }

  @override
  String get notifStockOutTitle => 'Rupture de stock';

  @override
  String notifStockOutBody(String product) {
    return '$product : stock à 0';
  }

  @override
  String get notifStockLowTitle => 'Stock faible';

  @override
  String notifStockLowBody(String product, num qty) {
    return '$product : $qty restant(s)';
  }

  @override
  String get notifNewEmployeeTitle => 'Nouvel employé';

  @override
  String notifNewEmployeeBody(String name) {
    return '$name vient de créer un compte';
  }

  @override
  String get notifApprovedTitle => 'Demande validée';

  @override
  String notifApprovedBody(String product, num qty) {
    return 'Ta demande de $product ($qty) est validée';
  }

  @override
  String get notifRejectedTitle => 'Demande rejetée';

  @override
  String notifRejectedBody(String product, num qty) {
    return 'Ta demande de $product ($qty) est rejetée';
  }

  @override
  String get notifReceivedTitle => 'Réception confirmée';

  @override
  String notifReceivedBody(String product) {
    return '$product : réception confirmée, stock mis à jour';
  }

  @override
  String get logoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logoutConfirmBody =>
      'Tu devras te reconnecter pour accéder à l\'application.';

  @override
  String get deleteConfirmTitle => 'Supprimer ce produit ?';

  @override
  String deleteConfirmBody(String name) {
    return '$name sera supprimé définitivement.';
  }

  @override
  String get productDeleted => 'Produit supprimé.';

  @override
  String get deleteError =>
      'Suppression impossible. Le produit est peut-être utilisé dans des commandes.';

  @override
  String get statLowStock => 'Stock faible';

  @override
  String get statOutOfStock => 'Ruptures';

  @override
  String get supplierName => 'Nom du fournisseur';

  @override
  String get supplierPhone => 'Téléphone du fournisseur';

  @override
  String get supplierNameInvalid => 'Nom du fournisseur obligatoire';

  @override
  String get supplierPhoneInvalid => 'Numéro invalide (8 chiffres minimum)';

  @override
  String supplierInfo(String name, String phone) {
    return 'Fournisseur : $name ($phone)';
  }

  @override
  String get toRestock => 'À réapprovisionner';

  @override
  String get allStocked => 'Tout le stock est suffisant.';

  @override
  String get stockNotSet => 'Stock non défini';

  @override
  String get outOfStock => 'Rupture de stock';

  @override
  String get productDetails => 'Détails du produit';

  @override
  String get adjustStock => 'Mettre à jour le stock';

  @override
  String get saveStock => 'Enregistrer le stock';

  @override
  String get requestSent => 'Demande envoyée !';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get resetTitle => 'Réinitialiser le mot de passe';

  @override
  String get resetInstructions =>
      'Entre ton email, nous t\'enverrons un lien pour choisir un nouveau mot de passe.';

  @override
  String get sendResetLink => 'Envoyer le lien';

  @override
  String get resetSent =>
      'Si un compte existe pour cet email, un lien vient d\'être envoyé.';

  @override
  String get authInvalidEmail => 'Adresse email invalide.';

  @override
  String get authWrongCredentials => 'Email ou mot de passe incorrect.';

  @override
  String get authEmailInUse => 'Cet email est déjà utilisé.';

  @override
  String get authWeakPassword =>
      'Mot de passe trop faible (6 caractères minimum).';

  @override
  String get authNetwork => 'Problème de connexion réseau.';

  @override
  String get authCancelled => 'Connexion annulée.';

  @override
  String get authTooMany => 'Trop de tentatives. Réessaie plus tard.';

  @override
  String get authUnknown => 'Une erreur est survenue. Réessaie.';

  @override
  String get loadOrdersError => 'Impossible de charger les commandes.';

  @override
  String get syncingAccount => 'Synchronisation du compte avec le serveur...';

  @override
  String get noOrdersInCategory => 'Aucune commande dans cette catégorie.';

  @override
  String orderNumber(int id) {
    return 'Commande #$id';
  }
}
