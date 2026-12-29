// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SaborHub';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get navLocations => 'Locations';

  @override
  String get navMenu => 'Menu';

  @override
  String get navCart => 'Cart';

  @override
  String get navOrders => 'My orders';

  @override
  String get navOrdersTab => 'Orders';

  @override
  String get navProfile => 'Profile';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get loadError => 'Couldn\'t load';

  @override
  String get viewMenu => 'See menu';

  @override
  String get login => 'Sign in';

  @override
  String get logout => 'Sign out';

  @override
  String get logoutConfirm => 'Do you want to sign out on this device?';

  @override
  String get createAccount => 'Create account';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get email => 'Email';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginWelcome => 'Welcome back!';

  @override
  String get loginSubtitle => 'Sign in to your SaborHub account.';

  @override
  String get loginSessionExpired =>
      'Your session expired for security. Please sign in again.';

  @override
  String get loginIdentifier => 'Email or ID number';

  @override
  String get loginIdentifierHint => 'E.g. ana@mail.com or 1312345678';

  @override
  String get loginForgot => 'Forgot your password?';

  @override
  String get loginNoAccount => 'Don\'t have an account?';

  @override
  String get registerSubtitle => 'Sign up to order from the app.';

  @override
  String get registerIdentification => 'ID (national ID card or passport)';

  @override
  String get registerNames => 'First names';

  @override
  String get registerSurnames => 'Last names';

  @override
  String get registerPhone => 'Phone (optional)';

  @override
  String get registerHaveAccount => 'Already have an account?';

  @override
  String get registerSignIn => 'Sign in';

  @override
  String get registerTermsLoadError =>
      'Couldn\'t load the terms and conditions.';

  @override
  String get registerAccept =>
      'I have read and accept the terms and conditions and the personal data protection policy.';

  @override
  String get registerViewTerms => 'View terms';

  @override
  String get registerViewPrivacy => 'View data policy';

  @override
  String get recoverTitle => 'Reset password';

  @override
  String get recoverIntro =>
      'Enter your account email and we\'ll send you a code to create a new password.';

  @override
  String get recoverSendCode => 'Send code';

  @override
  String recoverCodeSentTo(String email) {
    return 'Code sent to $email';
  }

  @override
  String get recoverChangeEmail => 'Change email';

  @override
  String get recoverCodeLabel => '6-digit code';

  @override
  String get recoverNewPassword => 'New password';

  @override
  String get recoverChangePassword => 'Change password';

  @override
  String get recoverResend => 'Resend code';

  @override
  String get recoverDoneTitle => 'Your password was changed';

  @override
  String get recoverDoneMessage =>
      'You can now sign in with your new password.';

  @override
  String get recoverCodeSent =>
      'If the email is registered, we sent you a 6-digit code. It expires in 15 minutes.';

  @override
  String get menuEmptyTitle => 'The menu is empty';

  @override
  String get menuEmptyMessage => 'Come back later to see today\'s dishes.';

  @override
  String get menuAll => 'All';

  @override
  String productLeft(int count) {
    return '$count left';
  }

  @override
  String get productAvailable => 'Available';

  @override
  String get productSoldOut => 'Sold out';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptyMessage => 'Add items from the menu to place your order.';

  @override
  String get ordersEmptyTitle => 'You have no orders yet';

  @override
  String get ordersEmptyMessage =>
      'When you place an order, you can track it here.';

  @override
  String get profileYourAccount => 'Your account';

  @override
  String get profilePrivacy => 'Privacy and data';

  @override
  String get profilePrivacySubtitle => 'Download my data or delete the account';

  @override
  String get profileLegalInfo => 'Legal information';

  @override
  String get legalTerms => 'Terms and conditions';

  @override
  String get legalPrivacy => 'Data protection policy';

  @override
  String get legalPrivacyShort => 'Data protection';

  @override
  String legalVersion(String version) {
    return 'Version of $version';
  }

  @override
  String get legalSpanishOnly => 'This document is only available in Spanish.';

  @override
  String get privacyDataHeader => 'Data we keep about you';

  @override
  String get privacyName => 'Name';

  @override
  String get privacyIdentification => 'ID number';

  @override
  String get privacyEmail => 'Email';

  @override
  String get privacyPhone => 'Phone';

  @override
  String get privacyClientType => 'Customer type';

  @override
  String get privacyCreated => 'Account created';

  @override
  String get privacyOrders => 'Orders placed';

  @override
  String get privacyTerms => 'Terms accepted';

  @override
  String get privacyNotRegistered => 'Not provided';

  @override
  String get privacyNoRecord => 'No record';

  @override
  String privacyTermsVersion(String version) {
    return 'Version $version';
  }

  @override
  String privacyTermsVersionOn(String version, String date) {
    return 'Version $version, on $date';
  }

  @override
  String get privacyContact =>
      'To correct your data or exercise any other right, write to us (see the data protection policy).';

  @override
  String get privacyDownload => 'Download my data';

  @override
  String get privacyShareSubject => 'My SaborHub data';

  @override
  String get privacyViewPolicy => 'View data protection policy';

  @override
  String get privacyDeleteHeader => 'Delete account';

  @override
  String get privacyDeleteExplain =>
      'Your ID number, names, email, phone and password are erased, and you won\'t be able to sign in with this account again. Your orders are kept without data that identifies you. This can\'t be undone.';

  @override
  String get privacyDeleteButton => 'Delete my account';

  @override
  String get privacyDeleteTitle => 'Delete your account?';

  @override
  String get privacyDeleteBody =>
      'This can\'t be undone. Enter your password to confirm.';

  @override
  String get privacyDeleted => 'Your account and personal data were deleted.';

  @override
  String get msgEnterIdentification => 'Enter your ID number.';

  @override
  String get msgEnterNames => 'Enter your first names.';

  @override
  String get msgEnterSurnames => 'Enter your last names.';

  @override
  String get msgEnterEmail => 'Enter your email.';

  @override
  String get msgInvalidEmail => 'Enter a valid email.';

  @override
  String get msgInvalidPhone => 'Enter a valid phone number.';

  @override
  String get msgEnterPassword => 'Enter a password.';

  @override
  String get msgPasswordPolicy =>
      'The password must have at least 8 characters, one uppercase letter, one number and one special character.';

  @override
  String get msgPasswordsDontMatch => 'Passwords don\'t match.';

  @override
  String get msgOtpSixDigits => 'The code has 6 digits.';

  @override
  String get msgEnterLoginCredentials =>
      'Enter your email or ID number and your password.';

  @override
  String get msgEnterLoginIdentifier => 'Enter your email or ID number.';

  @override
  String get msgEnterLoginPassword => 'Enter your password.';

  @override
  String get msgMustAcceptTerms =>
      'You must accept the terms and conditions and the data protection policy.';

  @override
  String get msgConfirmWithPassword => 'Enter your password to confirm.';

  @override
  String get msgStaffNotAllowed =>
      'This app is for customers. Restaurant staff must use the admin module.';

  @override
  String get msgAccountCreatedLoginManually =>
      'Your account was created. Sign in with your email and password.';

  @override
  String get msgBiometricCancelled => 'Verification cancelled.';

  @override
  String get msgBiometricFailed =>
      'We couldn\'t verify your fingerprint or face. Try again or use your password.';

  @override
  String get msgBiometricUnavailable =>
      'Your phone has no fingerprint or face set up for unlocking.';

  @override
  String get msgBiometricRevoked =>
      'Fingerprint or face sign-in is no longer valid. Sign in with your password to turn it on again.';

  @override
  String get loginBiometric => 'Sign in with fingerprint or face';

  @override
  String get biometricLoginReason =>
      'Verify your identity to sign in to SaborHub';

  @override
  String get biometricEnableReason =>
      'Verify your identity to turn on fingerprint or face sign-in';

  @override
  String get profileBiometricEnabled =>
      'Fingerprint or face sign-in turned on.';

  @override
  String get biometricOfferTitle => 'Turn on fingerprint or face sign-in?';

  @override
  String get biometricOfferMessage =>
      'Next time you\'ll sign in without typing your password. Your fingerprint or face never leaves the phone.';

  @override
  String get biometricOfferAccept => 'Turn on';

  @override
  String get biometricOfferDecline => 'Not now';

  @override
  String get profileBiometricReset => 'Reset fingerprint or face';

  @override
  String get profileBiometricResetSubtitle =>
      'Removes fingerprint sign-in from this phone, for example to use it with another account.';

  @override
  String get profileBiometricResetTitle => 'Reset fingerprint or face?';

  @override
  String get profileBiometricResetMessage =>
      'Fingerprint or face sign-in will be removed from this phone. The next account that signs in with a password can turn it on.';

  @override
  String get profileBiometricResetConfirm => 'Reset';

  @override
  String get profileBiometricResetDone =>
      'Done. When you sign in with your password we\'ll offer to turn it on again.';

  @override
  String get msgNetwork => 'No connection. Check your internet and try again.';

  @override
  String get msgSessionExpired => 'Your session expired. Please sign in again.';

  @override
  String get msgUnexpected => 'Something went wrong. Please try again.';

  @override
  String get msgUnexpectedResponse => 'Unexpected server response.';

  @override
  String get cartAdd => 'Add';

  @override
  String get cartIncrease => 'Add one unit';

  @override
  String get cartDecrease => 'Remove one unit';

  @override
  String get cartRemove => 'Remove from cart';

  @override
  String get cartModeTitle => 'Order type';

  @override
  String get cartModeOnline => 'Pick up';

  @override
  String get cartModeInPerson => 'Dine in';

  @override
  String get cartTotal => 'Total';

  @override
  String get cartTotalNote =>
      'The restaurant calculates the final total with current prices. You can pay by card from the order details or at the restaurant\'s cashier.';

  @override
  String get cartPlaceOrder => 'Place order';

  @override
  String cartOrderPlaced(int id) {
    return 'Order #$id sent.';
  }

  @override
  String cartMaxReached(int max) {
    return 'Maximum $max units';
  }

  @override
  String get cartClear => 'Empty cart';

  @override
  String get cartClearConfirm => 'Remove all items from the cart?';

  @override
  String get msgCartEmpty => 'Your cart is empty.';

  @override
  String orderNumber(int id) {
    return 'Order #$id';
  }

  @override
  String orderItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get orderStatusSolicitado => 'Requested';

  @override
  String get orderStatusConfirmado => 'Confirmed';

  @override
  String get orderStatusEnPreparacion => 'Being prepared';

  @override
  String get orderStatusListo => 'Ready';

  @override
  String get orderStatusEntregado => 'Delivered';

  @override
  String get orderStatusCancelado => 'Cancelled';

  @override
  String get orderInProgress => 'In progress';

  @override
  String get orderHistory => 'Past orders';

  @override
  String get orderProducts => 'Items';

  @override
  String get orderPayment => 'Payment';

  @override
  String get orderNoPayment => 'No payment recorded yet.';

  @override
  String orderPayCard(String amount) {
    return 'Pay $amount by card';
  }

  @override
  String get orderPayCardHint =>
      'You pay on Payphone\'s secure page: the app never sees your card details.';

  @override
  String get orderPayOpenError => 'The payment page couldn\'t be opened.';

  @override
  String get paymentPendiente => 'Pending';

  @override
  String get paymentAprobado => 'Approved';

  @override
  String get paymentRechazado => 'Rejected';

  @override
  String get paymentReembolsado => 'Refunded';

  @override
  String get paymentEfectivo => 'Cash';

  @override
  String get paymentTarjeta => 'Card';

  @override
  String get paymentTransferencia => 'Bank transfer';

  @override
  String get paymentResultTitle => 'Payment result';

  @override
  String get paymentResultChecking => 'Checking the payment…';

  @override
  String get paymentResultApproved => 'Payment approved!';

  @override
  String get paymentResultPending => 'Payment pending';

  @override
  String get paymentResultRejected => 'Payment rejected';

  @override
  String get paymentResultRefunded => 'Payment refunded';

  @override
  String get paymentResultNone => 'No payment was recorded';

  @override
  String get paymentResultNoneMessage =>
      'If you cancelled or closed the Payphone page before finishing, you were not charged. You can try again from the order.';

  @override
  String get paymentResultViewOrder => 'View order';

  @override
  String get paymentAmount => 'Amount';

  @override
  String get paymentReference => 'Reference';

  @override
  String get paymentNoReference => 'No reference';

  @override
  String get paymentStatus => 'Status';

  @override
  String get paymentMethod => 'Method';

  @override
  String get paymentDate => 'Date';

  @override
  String get paymentOrder => 'Order';

  @override
  String get orderCancelledInfo =>
      'The restaurant cancelled this order. If it was already paid, the payment is marked as refunded.';

  @override
  String get orderChangesHint =>
      'To change or cancel your order, please go to the restaurant\'s cashier.';

  @override
  String get orderLiveHint => 'Updates automatically.';

  @override
  String get orderNotFound => 'We couldn\'t find this order.';

  @override
  String get profileEditData => 'Edit my details';

  @override
  String get profileEditSubtitle => 'Names, surnames and phone';

  @override
  String get profileChangePassword => 'Change password';

  @override
  String get profileChangePasswordSubtitle => 'With a code sent to your email';

  @override
  String get profileChangePhoto => 'Change profile photo';

  @override
  String get profilePhotoTake => 'Take photo';

  @override
  String get profilePhotoChoose => 'Choose from gallery';

  @override
  String get profilePhotoRemove => 'Remove photo';

  @override
  String get profilePhotoUpdated => 'Profile photo updated';

  @override
  String get profilePhotoRemoved => 'Profile photo removed';

  @override
  String get profilePhotoHint =>
      'Only you see your photo in the app. You can remove it at any time.';

  @override
  String get profileSave => 'Save changes';

  @override
  String get profileSaved => 'Details saved';

  @override
  String get profileFixedFields =>
      'Your ID number and email identify your account and can\'t be changed.';

  @override
  String profilePasswordIntro(String email) {
    return 'We\'ll send a 6-digit code to $email to confirm it\'s you.';
  }

  @override
  String get profilePasswordChanged => 'Password updated';

  @override
  String get profileLoadError => 'Couldn\'t load your profile';

  @override
  String get paymentsTitle => 'My payments';

  @override
  String get profilePaymentsSubtitle => 'Payment history of your orders';

  @override
  String get paymentsMonthTotal => 'Paid this month';

  @override
  String get paymentsEmptyTitle => 'No payments yet';

  @override
  String get paymentsEmptyMessage =>
      'When you pay for an order, it will show up here.';

  @override
  String get branchesTitle => 'Choose where to order';

  @override
  String get branchOpen => 'Open';

  @override
  String get branchClosed => 'Closed';

  @override
  String get branchSelected => 'Selected';

  @override
  String get branchesEmptyTitle => 'No restaurants available yet';

  @override
  String get branchesEmptyMessage => 'Please try again later.';

  @override
  String get branchChange => 'Change branch';

  @override
  String get branchClosedNotice =>
      'This branch is closed right now. You can browse the menu, but it won\'t take orders until it opens.';

  @override
  String get branchSwitchTitle => 'Change branch?';

  @override
  String get branchSwitchMessage =>
      'Your cart has items from another branch. If you switch, it will be emptied.';

  @override
  String get branchSwitchConfirm => 'Switch and empty';

  @override
  String branchDistanceKm(String km) {
    return '$km km away';
  }

  @override
  String branchDistanceMeters(int meters) {
    return '$meters m away';
  }

  @override
  String get locationsTitle => 'Locations';

  @override
  String get locationOpen => 'Open';

  @override
  String get locationClosed => 'Closed';

  @override
  String get locationNearest => 'Nearest';

  @override
  String get locationChoose => 'Choose';

  @override
  String get locationDirections => 'Directions';

  @override
  String get locationReviews => 'See reviews on Google';

  @override
  String get orderReviewTitle => 'How did it go?';

  @override
  String get orderReviewBody => 'Leave your review on Google';

  @override
  String get orderReviewAction => 'Write a review';

  @override
  String get reviewOpenError => 'Could not open Google.';

  @override
  String locationsMapSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Map with $count locations',
      one: 'Map with 1 location',
      zero: 'Map with no located branches',
    );
    return '$_temp0';
  }

  @override
  String get locationsMapOffline => 'Map unavailable offline';

  @override
  String get locationsOpenMapError => 'Couldn\'t open the maps app.';

  @override
  String get msgOrderChangeNotAllowed =>
      'You can\'t make this change to the order.';

  @override
  String get msgPaymentReferenceRequired =>
      'Enter the payment reference number.';

  @override
  String get staffNavOrders => 'Orders';

  @override
  String get staffNavKitchen => 'Kitchen';

  @override
  String get staffNavReady => 'Ready';

  @override
  String get staffNavTables => 'Tables';

  @override
  String get staffBoardTitle => 'Orders in progress';

  @override
  String get staffBoardEmpty => 'No orders in progress';

  @override
  String get staffKitchenTitle => 'Kitchen';

  @override
  String get staffKitchenEmpty => 'No orders to prepare';

  @override
  String get staffReadyTitle => 'Ready to serve';

  @override
  String get staffReadyEmpty => 'No orders ready to serve';

  @override
  String get staffTablesTitle => 'Tables';

  @override
  String get staffTablesEmpty => 'No active tables';

  @override
  String get staffTablesEmptyHint => 'Tables are created from the web panel.';

  @override
  String get staffTableFree => 'Free';

  @override
  String get staffTableBusy => 'Occupied';

  @override
  String staffTableOpenOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open orders',
      one: '1 open order',
    );
    return '$_temp0';
  }

  @override
  String staffTablePending(String amount) {
    return 'To charge: $amount';
  }

  @override
  String get staffTableEmpty => 'This table has no open orders';

  @override
  String staffTableFallbackName(int id) {
    return 'Table $id';
  }

  @override
  String get staffNewRound => 'New round';

  @override
  String staffTakeOrderTitle(String table) {
    return 'New round · $table';
  }

  @override
  String get staffMenuEmpty => 'No products available at this branch';

  @override
  String get staffSendToKitchen => 'Send to kitchen';

  @override
  String staffRoundSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0 · $total';
  }

  @override
  String get staffRoundSent => 'Round sent to the kitchen';

  @override
  String staffAddOne(String product) {
    return 'Add $product';
  }

  @override
  String staffRemoveOne(String product) {
    return 'Remove $product';
  }

  @override
  String staffQuantityOf(int count, String product) {
    return '$count of $product';
  }

  @override
  String staffOrderNumber(int id) {
    return 'Order #$id';
  }

  @override
  String get staffOnline => 'Online';

  @override
  String get staffCounter => 'At the counter';

  @override
  String get staffFinalConsumer => 'Walk-in customer';

  @override
  String get staffElapsedNow => 'Now';

  @override
  String staffElapsedMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String staffElapsedHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get staffStatusReady => 'Ready';

  @override
  String get staffPaid => 'Paid';

  @override
  String get staffUnpaid => 'To charge';

  @override
  String get staffActionConfirm => 'Confirm';

  @override
  String get staffActionStartPreparing => 'Start preparing';

  @override
  String get staffActionReady => 'Mark ready';

  @override
  String get staffActionDeliver => 'Deliver';

  @override
  String get staffActionCharge => 'Charge';

  @override
  String get staffActionCancel => 'Cancel order';

  @override
  String staffCancelTitle(int id) {
    return 'Cancel order #$id?';
  }

  @override
  String get staffCancelMessage =>
      'Stock is returned and any payment is voided. This can\'t be undone.';

  @override
  String get staffCancelKeep => 'Go back';

  @override
  String get staffCancelConfirm => 'Yes, cancel';

  @override
  String staffChargeTitle(int id) {
    return 'Charge order #$id';
  }

  @override
  String get staffChargeMethod => 'Payment method';

  @override
  String get staffChargeReference => 'Reference number';

  @override
  String get staffChargeReferenceOptional => 'Reference number (optional)';

  @override
  String staffChargeConfirm(String amount) {
    return 'Record $amount payment';
  }

  @override
  String get staffCharged => 'Payment recorded';

  @override
  String get staffRoleAdmin => 'Branch administrator';

  @override
  String get staffRoleCajero => 'Cashier';

  @override
  String get staffRoleEmpleado => 'Staff';

  @override
  String get staffRoleCocinero => 'Cook';

  @override
  String get staffRoleMesero => 'Waiter';

  @override
  String staffBranch(int id) {
    return 'Branch #$id';
  }

  @override
  String get staffNoBranchTitle => 'No branch assigned';

  @override
  String get staffNoBranchMessage =>
      'Your user has no branch assigned; use the web panel.';

  @override
  String get staffProfileHint =>
      'To change your details or password, use the web panel.';

  @override
  String get menuCategoryEmptyTitle => 'No products in this category';

  @override
  String get menuCategoryEmptyMessage =>
      'Try another category or see the whole menu.';

  @override
  String get menuShowAll => 'Show all';

  @override
  String get passwordNoEmail =>
      'We couldn\'t load your email. Retry to receive the code.';

  @override
  String orderStepDone(String step) {
    return '$step: done';
  }

  @override
  String orderStepCurrent(String step) {
    return '$step: current status';
  }

  @override
  String orderStepPending(String step) {
    return '$step: pending';
  }

  @override
  String cartBranch(String name) {
    return 'Order at $name';
  }

  @override
  String get staffRoundLeaveTitle => 'Leave without sending the round?';

  @override
  String get staffRoundLeaveMessage => 'The products you added will be lost.';

  @override
  String get staffRoundLeave => 'Leave';

  @override
  String get staffRoundStay => 'Stay';

  @override
  String get loading => 'Loading';

  @override
  String get registerTermsLoading => 'Loading terms and conditions…';

  @override
  String get registerAcceptTermsHint =>
      'Accept the terms and the data policy to create your account.';

  @override
  String get cartAddClosed => 'Closed';

  @override
  String get cartAddClosedHint =>
      'This branch is closed and is not taking orders right now.';

  @override
  String get paymentCopyReference => 'Copy reference';

  @override
  String get paymentReferenceCopied => 'Reference copied';

  @override
  String recoverResendIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get staffDelayed => 'Delayed';

  @override
  String get staffUrgent => 'Urgent';

  @override
  String get updateRequiredTitle => 'Update SaborHub';

  @override
  String get updateRequiredMessage =>
      'This version of the app is no longer available. Install the latest version from the store to keep ordering.';

  @override
  String get updateAction => 'Update';

  @override
  String get updateOpenError =>
      'Couldn\'t open the store. Search for SaborHub on Google Play.';

  @override
  String get updateRecommendedMessage =>
      'A new version of SaborHub with improvements is available. We recommend updating.';

  @override
  String get updateLater => 'Not now';

  @override
  String get cartTotalNoteCashOnly =>
      'The restaurant calculates the final total with current prices. For now, payment is made at the restaurant\'s cashier.';

  @override
  String get orderPayCashOnly =>
      'Card payment isn\'t available right now. Pay at the restaurant\'s cashier.';

  @override
  String get crashReportsTitle => 'Send crash reports';

  @override
  String get crashReportsSubtitle =>
      'If the app crashes, it sends a technical report without your name, email or ID, so we can fix it.';

  @override
  String get pushChannelName => 'Orders';

  @override
  String get pushChannelDescription => 'Updates on your orders and payments.';

  @override
  String get pushSettingTitle => 'Order notifications';

  @override
  String get pushSettingSubtitle =>
      'We\'ll let you know when your order or payment changes status, even if the app is closed.';

  @override
  String get pushSettingBlocked =>
      'They\'re blocked in your phone\'s settings. Tap to open them.';

  @override
  String get pushOrderUpdated => 'Your order status changed.';

  @override
  String get pushView => 'View';

  @override
  String get pushAskTitle => 'Want us to tell you when it\'s ready?';

  @override
  String get pushAskMessage =>
      'Get a notification when your order is confirmed, is ready or your payment changes status, even with the app closed. You can turn it off in Profile.';

  @override
  String get pushAskDecline => 'Not now';

  @override
  String get pushAskAccept => 'Turn on notifications';

  @override
  String get loginOr => 'or';

  @override
  String get socialContinueWithGoogle => 'Continue with Google';

  @override
  String get msgSocialSignInFailed =>
      'Couldn\'t sign in with Google. Please try again.';

  @override
  String get msgSocialSignInUnavailable =>
      'Signing in with Google isn\'t available on this phone. Use your email and password.';

  @override
  String get msgSocialSessionLost =>
      'Your Google session ended. Sign in with Google again to continue.';

  @override
  String get socialCompleteTitle => 'Finish signing up';

  @override
  String socialCompleteSubtitle(String email) {
    return 'You signed in with Google as $email. To finish, confirm your details and accept the terms.';
  }

  @override
  String get socialCompleteNoEmail =>
      'You signed in with Google. To finish, confirm your details and accept the terms.';

  @override
  String get socialLinkTitle => 'Link your account';

  @override
  String socialLinkBody(String email) {
    return 'You already have a SaborHub account with $email. Enter your password once to link it with Google; after that you can sign in either way.';
  }

  @override
  String get socialLinkSubmit => 'Link and sign in';

  @override
  String get linkedProvidersTitle => 'Ways to sign in';

  @override
  String get linkedProviderGoogle => 'Google';

  @override
  String get linkedProviderLinked => 'Linked: you can sign in with Google';

  @override
  String get linkedProviderUnlink => 'Unlink';

  @override
  String get linkedProviderUnlinkTitle => 'Unlink Google?';

  @override
  String get linkedProviderUnlinkMessage =>
      'You won\'t be able to sign in with Google. You can keep signing in with your email and password.';

  @override
  String get linkedProviderUnlinkNeedsPassword =>
      'To unlink Google, first create a password with “Forgot your password?” on the sign-in screen.';

  @override
  String get linkedProviderUnlinked => 'Google unlinked.';

  @override
  String get requiredFieldsLegend => '* Required field';

  @override
  String fieldRequiredSemantics(String label) {
    return '$label, required';
  }

  @override
  String get passwordRequirementsTitle => 'Your password must have:';

  @override
  String get passwordReqLength => 'At least 8 characters';

  @override
  String get passwordReqUppercase => 'An uppercase letter (A–Z)';

  @override
  String get passwordReqNumber => 'A number';

  @override
  String get passwordReqSpecial => 'A special character, for example # \$ ! _';

  @override
  String get passwordReqMatch => 'Passwords match';

  @override
  String passwordReqMet(String requirement) {
    return '$requirement: done';
  }

  @override
  String passwordReqPending(String requirement) {
    return '$requirement: pending';
  }

  @override
  String get passwordReqAllMet => 'The password meets all the requirements.';

  @override
  String get msgPasswordRequirementsUnmet =>
      'The password doesn\'t meet all the requirements in the list.';

  @override
  String get privacyDeleteBodyGoogle =>
      'This can\'t be undone. Your account has no password: to confirm, sign in with Google again.';

  @override
  String get privacyDeleteWithGoogle => 'Confirm with Google';

  @override
  String get profileCreatePassword => 'Create password';

  @override
  String get profileCreatePasswordSubtitle =>
      'To also sign in with your email, using a code sent to your email';

  @override
  String get profilePasswordCreated =>
      'Password created. You can now sign in with your email and password.';

  @override
  String locationOpenUntil(String time) {
    return 'Open · closes at $time';
  }

  @override
  String locationClosedOpensToday(String time) {
    return 'Closed · opens today at $time';
  }

  @override
  String locationClosedOpensTomorrow(String time) {
    return 'Closed · opens tomorrow at $time';
  }

  @override
  String locationClosedOpensOnDay(String day, String time) {
    return 'Closed · opens $day at $time';
  }

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String locationEtaWalkMinutes(int minutes) {
    return '≈ $minutes min walk';
  }

  @override
  String locationEtaDriveMinutes(int minutes) {
    return '≈ $minutes min drive';
  }

  @override
  String locationEtaDriveHours(int hours) {
    return '≈ $hours h drive';
  }

  @override
  String locationEtaDriveHoursMinutes(int hours, int minutes) {
    return '≈ $hours h $minutes min drive';
  }

  @override
  String locationsSheetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count locations',
      one: '1 location',
      zero: 'No locations',
    );
    return '$_temp0';
  }

  @override
  String get locationsSheetHandleCollapsed =>
      'Locations panel collapsed. Tap to expand';

  @override
  String get locationsSheetHandleMedium =>
      'Locations panel half open. Tap to expand';

  @override
  String get locationsSheetHandleExpanded =>
      'Locations panel expanded. Tap to collapse';

  @override
  String get locationCardClose => 'Close location card';

  @override
  String get locationsFilterOpenNow => 'Open now';

  @override
  String get locationsSearchHint => 'Search restaurant, branch, or address';

  @override
  String get locationsSearchClear => 'Clear search';

  @override
  String get locationsFilterEmptyTitle => 'No matching locations';

  @override
  String get locationsFilterEmptyMessage =>
      'We couldn\'t find locations matching these filters. Try adjusting or clearing them.';

  @override
  String get locationsClearFilters => 'Clear filters';

  @override
  String get locationsMyLocation => 'My location';

  @override
  String get locationsFitAll => 'Show all';

  @override
  String get locationsLocationUnavailable =>
      'Turn on location or grant permission in your phone settings to center the map on you.';

  @override
  String cartItemRemoved(String name) {
    return 'Removed $name from cart';
  }

  @override
  String cartRemoveProduct(String name) {
    return 'Remove $name from cart';
  }

  @override
  String get undo => 'Undo';

  @override
  String get menuOfflineNotice =>
      'Offline. You\'re viewing the saved menu; reconnect to order.';

  @override
  String get cartAddOffline => 'Offline';

  @override
  String get cartAddOfflineHint =>
      'Offline; reconnect to order with current prices.';

  @override
  String get staffSuspendedTitle =>
      'Your restaurant is suspended. Customers cannot place orders.';

  @override
  String staffSuspendedReason(String reason) {
    return 'Message from the platform: $reason';
  }

  @override
  String staffSuspendedSince(String date) {
    return 'Suspended since $date';
  }

  @override
  String get staffRoleSuperadmin => 'Superadministrator';

  @override
  String get staffRoleAdminRestaurante => 'Restaurant administrator';

  @override
  String get staffScopePlatform => 'The whole platform';

  @override
  String get staffScopeRestaurant => 'All branches of your restaurant';

  @override
  String get staffProfileHintManagement =>
      'Full management is in the web panel. To change your details or password, use the web panel too.';

  @override
  String get staffNavRestaurants => 'Restaurants';

  @override
  String staffMembershipExpiring(String date) {
    return 'Your restaurant\'s membership expires on $date. Renew it with the platform to avoid suspension.';
  }

  @override
  String staffMembershipExpired(String date) {
    return 'Your restaurant\'s membership expired on $date. Renew it with the platform to avoid suspension.';
  }

  @override
  String get platformTitle => 'Restaurants';

  @override
  String get platformSearchHint => 'Search restaurant';

  @override
  String get platformSummaryOverdue => 'Overdue';

  @override
  String get platformSummaryDueSoon => 'Due soon';

  @override
  String get platformSummarySuspended => 'Suspended';

  @override
  String get platformFilterAll => 'All';

  @override
  String get platformFilterOverdue => 'Overdue';

  @override
  String get platformFilterDueSoon => 'Due soon';

  @override
  String get platformFilterUpToDate => 'Up to date';

  @override
  String get platformFilterNoDate => 'No date';

  @override
  String get platformFilterSuspended => 'Suspended';

  @override
  String get platformMembershipUpToDate => 'Up to date';

  @override
  String get platformMembershipNoDate => 'No date';

  @override
  String platformMembershipDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expires in $days days',
      one: 'Expires in 1 day',
      zero: 'Expires today',
    );
    return '$_temp0';
  }

  @override
  String platformMembershipOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expired $days days ago',
      one: 'Expired 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String platformExpiresOn(String date) {
    return 'Expires on $date';
  }

  @override
  String get platformNoExpiry => 'No expiry date';

  @override
  String platformBranchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count branches',
      one: '1 branch',
      zero: 'No branches',
    );
    return '$_temp0';
  }

  @override
  String get platformStatusActive => 'Active';

  @override
  String get platformStatusSuspended => 'Suspended';

  @override
  String platformReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get platformEmptyTitle => 'No restaurants yet';

  @override
  String get platformEmptyMessage =>
      'Restaurants created on the platform will show up here.';

  @override
  String get platformNoResultsTitle => 'No results';

  @override
  String get platformNoResultsMessage => 'Try another filter or search.';

  @override
  String get platformClearFilters => 'Clear filters';

  @override
  String get platformDetailTitle => 'Restaurant';

  @override
  String get platformSectionData => 'Details';

  @override
  String get platformFieldRuc => 'Tax ID (RUC)';

  @override
  String get platformFieldPhone => 'Phone';

  @override
  String get platformFieldEmail => 'Email';

  @override
  String get platformSectionMembership => 'Membership';

  @override
  String get platformSectionBranches => 'Branches';

  @override
  String get platformBranchActive => 'Active';

  @override
  String get platformBranchInactive => 'Inactive';

  @override
  String get platformBranchesEmpty => 'This restaurant has no branches.';

  @override
  String get platformBranchesError =>
      'Branches could not be loaded. Pull down to retry.';

  @override
  String get platformActionRenew => 'Renew';

  @override
  String get platformActionChangeExpiry => 'Change expiry';

  @override
  String get platformActionSuspend => 'Suspend';

  @override
  String get platformActionReactivate => 'Reactivate';

  @override
  String get platformSaved => 'Changes saved';

  @override
  String get platformRenewTitle => 'Renew membership';

  @override
  String platformRenewMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String platformRenewResult(String date) {
    return 'New expiry: $date';
  }

  @override
  String get platformRenewConfirm => 'Renew';

  @override
  String get platformExpiryTitle => 'Membership expiry';

  @override
  String get platformExpiryRemove => 'Remove date';

  @override
  String get platformSuspendTitle => 'Suspend restaurant';

  @override
  String get platformSuspendMessage =>
      'Customers will not be able to order at its branches until you reactivate it.';

  @override
  String get platformSuspendReasonLabel => 'Reason (optional)';

  @override
  String get platformReasonExpired => 'Membership expired';

  @override
  String get platformReasonUnpaid => 'Monthly payment pending';

  @override
  String get platformReasonBreach => 'Contract breach';

  @override
  String get platformSuspendConfirm => 'Suspend';

  @override
  String platformReactivateTitle(String name) {
    return 'Reactivate $name?';
  }

  @override
  String get platformReactivateMessage =>
      'It will receive customer orders again.';

  @override
  String get platformReactivateConfirm => 'Reactivate';

  @override
  String get platformSuspendedByMembership =>
      'Automatically suspended: membership expired';

  @override
  String get platformRenewedReactivated =>
      'Membership renewed and restaurant reactivated';

  @override
  String platformRenewedStillSuspended(String reason) {
    return 'Membership renewed. Still suspended for: $reason';
  }

  @override
  String get platformRenewedStillSuspendedNoReason =>
      'Membership renewed. Still suspended.';

  @override
  String get platformRenewWillReactivate =>
      'Renewing will reactivate it automatically.';

  @override
  String get platformRenewNoReactivate =>
      'It is suspended for another reason: renewing does not reactivate it.';

  @override
  String get msgEnterRestaurantName => 'Enter the restaurant name.';

  @override
  String get msgEnterBranchName => 'Enter the branch name.';

  @override
  String get msgEnterAddress => 'Enter the address.';

  @override
  String get msgInvalidRuc => 'The RUC must have 13 digits.';

  @override
  String get msgFieldTooLong => 'The text is too long.';

  @override
  String get msgInvalidLatitude =>
      'Latitude must be a number between -90 and 90.';

  @override
  String get msgInvalidLongitude =>
      'Longitude must be a number between -180 and 180.';

  @override
  String get msgCoordinatesTogether =>
      'Enter both latitude and longitude, or leave both empty.';

  @override
  String get platformNewRestaurant => 'New restaurant';

  @override
  String get platformFormEditTitle => 'Edit restaurant';

  @override
  String get platformFormName => 'Name';

  @override
  String get platformFormRuc => 'RUC (optional)';

  @override
  String get platformFormRucHelper => '13 digits';

  @override
  String get platformFormPhone => 'Phone (optional)';

  @override
  String get platformFormEmail => 'Email (optional)';

  @override
  String get platformFormCreateRestaurant => 'Create restaurant';

  @override
  String get platformFormSave => 'Save changes';

  @override
  String get platformFormCreated => 'Created successfully';

  @override
  String get platformDiscardTitle => 'Discard changes?';

  @override
  String get platformDiscardMessage =>
      'If you leave now you will lose what you typed.';

  @override
  String get platformDiscardKeep => 'Keep editing';

  @override
  String get platformDiscardConfirm => 'Discard';

  @override
  String get platformActionEditData => 'Edit details';

  @override
  String get platformActionAddBranch => 'Add branch';

  @override
  String get platformActionCreateAdmin => 'Create administrator';

  @override
  String get platformBranchFormTitle => 'New branch';

  @override
  String get platformBranchFormName => 'Branch name';

  @override
  String get platformBranchFormAddress => 'Address';

  @override
  String get platformBranchFormPhone => 'Phone (optional)';

  @override
  String get platformBranchFormCreate => 'Create branch';

  @override
  String get platformLocationTitle => 'Location on the map';

  @override
  String get platformLocationHint =>
      'Tap the map to place the marker or type the coordinates. Optional: without a location the branch does not appear on the app map.';

  @override
  String get platformLocationLatitude => 'Latitude';

  @override
  String get platformLocationLongitude => 'Longitude';

  @override
  String get platformLocationUseMine => 'Use my location';

  @override
  String get platformLocationLocating => 'Finding your location…';

  @override
  String get platformLocationUnavailable =>
      'We could not get your location. Check the permission and GPS.';

  @override
  String get platformLocationMapSemantics =>
      'Map to choose the location. Tap a point to move the marker.';

  @override
  String get platformLocationMarkerSemantics => 'Branch marker';

  @override
  String get platformAdminFormTitle => 'New administrator';

  @override
  String get platformAdminFormCargo => 'Role: restaurant administrator';

  @override
  String get platformAdminFormIdentification => 'ID number';

  @override
  String get platformAdminFormNames => 'First names';

  @override
  String get platformAdminFormSurnames => 'Last names';

  @override
  String get platformAdminFormEmail => 'Email';

  @override
  String get platformAdminFormPhone => 'Phone (optional)';

  @override
  String get platformAdminFormPassword => 'Initial password';

  @override
  String get platformAdminFormCreate => 'Create administrator';

  @override
  String get platformSectionAdmins => 'Administrators';

  @override
  String get platformAdminsEmpty => 'This restaurant has no administrator yet.';

  @override
  String get platformAdminsError =>
      'Could not load the administrators. Pull down to retry.';

  @override
  String get msgEnterAdminIdentification => 'Enter the ID number.';

  @override
  String get msgEnterAdminNames => 'Enter the first names.';

  @override
  String get msgEnterAdminSurnames => 'Enter the last names.';

  @override
  String get msgEnterAdminEmail => 'Enter the email.';

  @override
  String branchRatingLabel(String rating, int count) {
    return '$rating ★ ($count)';
  }

  @override
  String branchRatingSemantics(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ratings',
      one: '$count rating',
    );
    return '$rating out of 5 stars, $_temp0';
  }

  @override
  String get cuisineMariscos => 'Seafood';

  @override
  String get cuisineComidaTipica => 'Local cuisine';

  @override
  String get cuisineParrilla => 'Grill';

  @override
  String get cuisinePollo => 'Chicken';

  @override
  String get cuisinePizza => 'Pizza';

  @override
  String get cuisineHamburguesas => 'Burgers';

  @override
  String get cuisineComidaRapida => 'Fast food';

  @override
  String get cuisineCafeteria => 'Café';

  @override
  String get cuisinePostres => 'Desserts';

  @override
  String get cuisineVegetariana => 'Vegetarian';

  @override
  String get cuisineInternacional => 'International';

  @override
  String get cuisineBebidas => 'Drinks';

  @override
  String recommendationsTitle(String query) {
    return 'Recommended for “$query”';
  }

  @override
  String get orderRateTitle => 'How was your order?';

  @override
  String get orderRateSubmit => 'Submit rating';

  @override
  String get orderRateThanks => 'Thanks for your rating!';

  @override
  String orderRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return 'You rated $_temp0';
  }

  @override
  String ratingStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get msgPickupTooSoon => 'Pick a time at least 15 minutes from now.';

  @override
  String get msgPickupTooFar =>
      'You can only schedule pickup within the next 24 hours.';

  @override
  String get msgPickupOutsideHours =>
      'The place is closed at that time. Pick a time within its opening hours.';

  @override
  String get msgPickupClosedNow =>
      'The place is closed right now. Schedule a pickup time.';

  @override
  String get msgReorderNothing =>
      'None of the products in that order are available right now.';

  @override
  String get cartPickupTitle => 'When will you pick it up?';

  @override
  String get cartPickupAsap => 'As soon as possible';

  @override
  String get cartPickupSchedule => 'Schedule';

  @override
  String cartPickupAsapReady(int minutes) {
    return 'Ready in about $minutes min';
  }

  @override
  String get cartPickupAsapPlain =>
      'They start preparing as soon as your order arrives.';

  @override
  String get cartPickupClosedNow =>
      'This place is closed right now. Schedule a pickup time.';

  @override
  String cartPickupChosen(String when) {
    return 'Pickup: $when';
  }

  @override
  String get cartPickupChange => 'Change time';

  @override
  String get cartPickupToday => 'Today';

  @override
  String get cartPickupTomorrow => 'Tomorrow';

  @override
  String cartPickupWhen(String day, String time) {
    return '$day at $time';
  }

  @override
  String get cartPickupPickerTitle => 'Pickup time';

  @override
  String cartPickupPickTime(String time) {
    return 'Choose time: $time';
  }

  @override
  String get cartPickupConfirm => 'Confirm';

  @override
  String get cartPickupHint => 'Between 15 minutes and 24 hours from now.';

  @override
  String get cartNoteAdd => 'Add note';

  @override
  String get cartNoteEdit => 'Edit note';

  @override
  String get cartNoteTitle => 'Note for the kitchen';

  @override
  String get cartNoteHint => 'E.g. no onions';

  @override
  String get cartNoteSave => 'Save';

  @override
  String get cartNoteRemove => 'Remove note';

  @override
  String noteLabel(String note) {
    return 'Note: $note';
  }

  @override
  String get orderReorder => 'Order again';

  @override
  String get orderReorderBusy => 'Preparing your cart…';

  @override
  String reorderAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'We added $count products',
      one: 'We added 1 product',
    );
    return '$_temp0';
  }

  @override
  String reorderUnavailable(String names) {
    return 'Unavailable: $names';
  }

  @override
  String reorderPriceChanged(String names) {
    return 'The price changed for $names';
  }

  @override
  String reorderAdjusted(String names) {
    return 'We adjusted the quantity of $names';
  }

  @override
  String get reorderDismiss => 'Dismiss summary';

  @override
  String orderPickupAt(String when) {
    return 'Scheduled pickup: $when';
  }

  @override
  String orderReadyEstimate(String time) {
    return 'Ready around $time';
  }

  @override
  String staffPickupAt(String time) {
    return 'Pickup at $time';
  }

  @override
  String staffPickupAtDay(String day, String time) {
    return 'Pickup $day at $time';
  }

  @override
  String staffNoteLabel(String note) {
    return 'Note: $note';
  }

  @override
  String branchEstimateLabel(int minutes) {
    return '~$minutes min';
  }

  @override
  String branchEstimateSemantics(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'Estimated time $_temp0';
  }

  @override
  String get menuSearchLabel => 'Search the menu';

  @override
  String get menuSearchClear => 'Clear search';

  @override
  String menuSearchEmptyTitle(String query) {
    return 'We couldn\'t find “$query”';
  }

  @override
  String get menuSearchEmptyMessage => 'Try another name or ingredient.';

  @override
  String get menuSearchOtherCategoriesMessage =>
      'There are matches in other categories of the menu.';

  @override
  String get menuSearchAllCategories => 'See in all categories';

  @override
  String get favoritesChip => 'Favorites';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get favoriteAdded => 'Saved to favorites';

  @override
  String get favoriteRemoved => 'Removed from favorites';

  @override
  String get menuFavoritesEmptyTitle => 'No favorites here yet';

  @override
  String get menuFavoritesEmptyMessage =>
      'Tap the heart on a product to save it here';

  @override
  String get locationsFavoritesEmptyTitle => 'No favorite locations yet';

  @override
  String get locationsFavoritesEmptyMessage =>
      'Tap the heart on a location to save it here.';

  @override
  String get orderPickupCodeTitle => 'Your pickup code';

  @override
  String get orderPickupCodeHint => 'Say it at the counter when you pick up';

  @override
  String orderPickupCodeSemantics(String digits) {
    return 'Your pickup code: $digits. Say it at the counter when you pick up.';
  }

  @override
  String orderPickupCodeShort(String code) {
    return 'Pickup code: $code';
  }

  @override
  String get staffPickupCodeTitle => 'Pickup code';

  @override
  String staffPickupCodeMessage(int id) {
    return 'Ask the customer for the 4-digit code of order #$id.';
  }

  @override
  String get staffPickupCodeLabel => '4-digit code';

  @override
  String get staffPickupCodeConfirm => 'Hand over';

  @override
  String get staffPickupCodeFormat => 'Enter the 4 digits.';

  @override
  String get staffPickupCodeCancel => 'Cancel';

  @override
  String get msgPickupCodeRequired => 'Ask the customer for their pickup code.';

  @override
  String get staffNavProducts => 'Products';

  @override
  String get staffProductsTitle => 'Products';

  @override
  String get staffProductsSearch => 'Search product';

  @override
  String get staffProductsEmpty => 'This branch has no products.';

  @override
  String staffProductsNoMatch(String query) {
    return 'No product matches “$query”.';
  }

  @override
  String get staffProductsHint =>
      'Turn a product off when it runs out: customers stop seeing it on the menu.';

  @override
  String get staffProductAvailable => 'Available';

  @override
  String get staffProductUnavailable => 'Sold out';

  @override
  String get staffPauseAction => 'Pause orders';

  @override
  String get staffPauseSheetTitle => 'Pause orders';

  @override
  String get staffPauseSheetMessage =>
      'Customers won\'t be able to order online during this time.';

  @override
  String staffPauseMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get staffPauseReasonLabel => 'Reason (optional)';

  @override
  String get staffPauseConfirm => 'Pause';

  @override
  String staffPausedBanner(String time) {
    return 'Orders paused until $time';
  }

  @override
  String get staffPauseResume => 'Resume';

  @override
  String get staffPauseResumed => 'Orders resumed.';

  @override
  String branchPausedUntil(String time) {
    return 'Not taking orders until $time';
  }

  @override
  String cartPickupPausedNow(String time) {
    return 'This place isn\'t taking orders until $time. Schedule your pickup after the pause.';
  }

  @override
  String get msgPickupBranchPaused =>
      'The place paused orders for now. Schedule a pickup time after the pause.';

  @override
  String get msgPickupBeforePauseEnds => 'Choose a time after the pause ends.';

  @override
  String get staffNewOrderSoundTitle => 'New order sound';

  @override
  String get staffNewOrderSoundSubtitle =>
      'Plays a sound and vibrates when a new order reaches your queue.';

  @override
  String get newOrderChannelName => 'New orders';

  @override
  String get newOrderChannelDescription =>
      'Sound alert when a new order reaches the restaurant.';

  @override
  String newOrderNotificationTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new orders',
      one: 'New order',
    );
    return '$_temp0';
  }

  @override
  String get newOrderNotificationBody => 'Check the order queue.';

  @override
  String get staffPickupCodeSkip => 'Hand over without code';

  @override
  String get staffPickupCodeSkipConfirm =>
      'Confirm that you checked the order with the customer';

  @override
  String get staffPickupCodeBlocked =>
      'Ask an administrator to hand over this order';

  @override
  String get staffPickupCodeSkipAccept => 'Confirm';

  @override
  String get staffDelayNoticeTag => 'Not confirmed';

  @override
  String get staffDelayNoticeSemantics => 'Delayed order: still unconfirmed';

  @override
  String get staffDelayAlertsTitle => 'Delayed order alerts';

  @override
  String get staffDelayAlertsSubtitle =>
      'We\'ll let you know when an order has gone several minutes without confirmation, even if the app is closed.';

  @override
  String get staffDelayAskTitle => 'Want alerts for delayed orders?';

  @override
  String get staffDelayAskMessage =>
      'Get a notification when an order at your branch has gone several minutes without confirmation, even with the app closed. You can turn it off in Profile.';

  @override
  String get staffDelayPushFallback =>
      'An order is delayed and still unconfirmed.';

  @override
  String get msgEnterAddressAlias =>
      'Enter a name for the address, such as Home.';

  @override
  String get msgEnterAddressStreet => 'Enter the street or address.';

  @override
  String get msgAddressAliasTooLong => 'The name cannot exceed 40 characters.';

  @override
  String get msgAddressStreetTooLong =>
      'The street cannot exceed 200 characters.';

  @override
  String get msgAddressReferenceTooLong =>
      'The reference cannot exceed 200 characters.';

  @override
  String get msgAddressLocationRequired => 'Choose a point on the map.';

  @override
  String get msgDeliveryAddressRequired => 'Choose a delivery address.';

  @override
  String get msgDeliveryQuoteRequired =>
      'Wait for the delivery quote before placing your order.';

  @override
  String get msgDeliveryUnavailable =>
      'Home delivery isn\'t available for this order.';

  @override
  String get msgDeliveryBranchClosed => 'This place is closed right now.';

  @override
  String get msgDeliveryBranchPaused =>
      'The place paused orders for now. Try again when it resumes.';

  @override
  String get profileAddresses => 'My addresses';

  @override
  String get profileAddressesSubtitle => 'Saved addresses for home delivery';

  @override
  String get addressesTitle => 'My addresses';

  @override
  String get addressesEmptyTitle => 'No saved addresses yet';

  @override
  String get addressesEmptyMessage =>
      'Save your address to order for delivery.';

  @override
  String get addressesAdd => 'Add address';

  @override
  String addressesLimitReached(int max) {
    return 'You reached the maximum of $max addresses. Delete one to add another.';
  }

  @override
  String get addressesEdit => 'Edit address';

  @override
  String get addressesDelete => 'Delete address';

  @override
  String get addressesDeleteConfirmTitle => 'Delete this address?';

  @override
  String addressesDeleteConfirmMessage(String alias) {
    return '“$alias” will be deleted. Past orders will keep their address.';
  }

  @override
  String get addressesDeleted => 'Address deleted';

  @override
  String get addressesSaved => 'Address saved';

  @override
  String get addressFormNewTitle => 'New address';

  @override
  String get addressFormEditTitle => 'Edit address';

  @override
  String get addressFormAlias => 'Name (e.g. Home, Work)';

  @override
  String get addressFormStreet => 'Street and number';

  @override
  String get addressFormReference => 'Reference (optional)';

  @override
  String get addressFormReferenceHint => 'Building, floor, landmark...';

  @override
  String get addressFormMapTitle => 'Location on the map';

  @override
  String get addressFormMapHint =>
      'Move the map to place the pin at your delivery spot.';

  @override
  String get addressFormMapSemantics => 'Map to choose your delivery spot';

  @override
  String get addressFormPrivacyNotice =>
      'Your location is only sent if you save this address.';

  @override
  String get addressFormSave => 'Save address';

  @override
  String get addressFormSaveChanges => 'Save changes';

  @override
  String branchDeliveryCost(String cost) {
    return 'Delivery: $cost';
  }

  @override
  String get cartModeDelivery => 'Delivery';

  @override
  String get cartDeliveryAddressTitle => 'Delivery address';

  @override
  String get cartDeliveryAddressEmpty =>
      'Add an address to receive your order.';

  @override
  String get cartDeliveryAddressSelect => 'Choose address';

  @override
  String get cartDeliveryAddressChange => 'Change';

  @override
  String get cartDeliveryAddressSheetTitle => 'Choose an address';

  @override
  String get cartDeliveryQuoting => 'Calculating delivery...';

  @override
  String get cartDeliveryNoService =>
      'This branch doesn\'t have delivery available right now.';

  @override
  String cartDeliveryOutOfRange(String distance) {
    return 'Out of delivery range ($distance km from the branch).';
  }

  @override
  String get cartDeliveryOutOfRangePlain =>
      'Your address is outside the delivery area.';

  @override
  String cartDeliveryBelowMinimum(String missing, String minimum) {
    return 'Add $missing more to reach the $minimum minimum.';
  }

  @override
  String get cartDeliveryUnavailable =>
      'Delivery isn\'t available for this address.';

  @override
  String get cartSubtotal => 'Subtotal';

  @override
  String get cartDeliveryFee => 'Delivery';

  @override
  String get cartDeliveryPaymentNote =>
      'Pay by card before your order heads out, or in cash upon delivery.';

  @override
  String get cartDeliveryPaymentNoteCashOnly => 'Pay in cash upon delivery.';

  @override
  String cartDeliveryPausedNow(String time) {
    return 'This place isn\'t taking orders until $time.';
  }

  @override
  String get cartDeliveryClosedNow => 'This place is closed right now.';

  @override
  String get orderStatusEnCamino => 'On the way';

  @override
  String get orderStatusListoDelivery => 'Ready for delivery';

  @override
  String get orderStatusUnknown => 'In progress';

  @override
  String get orderModalityUnknown => 'Order';

  @override
  String get orderDeliveryAddressTitle => 'Delivery address';

  @override
  String orderArrivalEstimate(String time) {
    return 'Estimated arrival around $time';
  }

  @override
  String get orderDeliveryCodeHint =>
      'Give this code to the driver when you receive your order';

  @override
  String orderDeliveryCodeSemantics(String digits) {
    return 'Your pickup code: $digits. Give this code to the driver when you receive your order.';
  }

  @override
  String get orderPayCardDeliveryHint =>
      'You can pay by card before your order heads out, or in cash upon delivery.';

  @override
  String get orderPayCashDeliveryOnly =>
      'Card payment isn\'t available right now. Pay in cash upon delivery.';

  @override
  String get staffNavDeliveries => 'Deliveries';

  @override
  String get staffRoleRepartidor => 'Delivery driver';

  @override
  String get staffDelivery => 'Delivery';

  @override
  String get staffWaitingDriver => 'Waiting for driver';

  @override
  String staffDriverAssigned(String name) {
    return 'Driver: $name';
  }

  @override
  String get staffDriverAssignedGeneric => 'Driver assigned';

  @override
  String get deliveriesTitle => 'Deliveries';

  @override
  String get deliveriesMineSection => 'My deliveries';

  @override
  String get deliveriesAvailableSection => 'Available';

  @override
  String get deliveriesMineEmpty =>
      'You don\'t have any assigned deliveries yet.';

  @override
  String get deliveriesAvailableEmpty => 'No deliveries available right now.';

  @override
  String get deliveriesEmptyTitle => 'No deliveries right now';

  @override
  String get deliveriesEmptyMessage =>
      'Ready delivery orders will appear here.';

  @override
  String get deliveriesOfflineBanner =>
      'You\'re offline. Showing the last available list.';

  @override
  String deliveryDistanceKm(String km) {
    return '$km km';
  }

  @override
  String deliveryDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String get deliveryReadyNow => 'Ready just now';

  @override
  String deliveryReadyMinutes(int minutes) {
    return 'Ready $minutes min ago';
  }

  @override
  String deliveryReadyHours(int hours, int minutes) {
    return 'Ready $hours h $minutes min ago';
  }

  @override
  String get deliveryPaidBadge => 'Already paid';

  @override
  String deliveryCollectCash(String amount) {
    return 'Collect cash: $amount';
  }

  @override
  String get deliveryAddressHiddenHint =>
      'You\'ll see the address once you take it';

  @override
  String get deliveryActionTake => 'Take';

  @override
  String get deliveryActionDirections => 'Directions';

  @override
  String get deliveryActionCall => 'Call';

  @override
  String get deliveryActionStartRoute => 'Head out to deliver';

  @override
  String get deliveryActionComplete => 'Deliver';

  @override
  String deliveryStartConfirmTitle(int id) {
    return 'Head out to deliver order #$id?';
  }

  @override
  String get deliveryStartConfirmMessage =>
      'We\'ll notify the customer that their order is on the way.';

  @override
  String get deliveryStartConfirmAccept => 'Head out';

  @override
  String deliveryCashCheckbox(String amount) {
    return 'I received $amount in cash';
  }

  @override
  String get deliveryCodeBlocked =>
      'Ask an administrator to close this delivery';

  @override
  String get deliveryAlreadyPaidNotice =>
      'This order is already paid. Confirm again without collecting cash.';

  @override
  String get deliveryCashRequiredNotice =>
      'This order requires cash collection. Check the box and confirm.';

  @override
  String get deliveryDirectionsError => 'Could not open maps.';

  @override
  String get deliveryCallError => 'Could not open the phone dialer.';

  @override
  String get deliveryCompleted => 'Delivery completed';
}
