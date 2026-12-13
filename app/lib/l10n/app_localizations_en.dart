// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Orvik';

  @override
  String get tagline => 'Field service orders that work without signal';

  @override
  String get landingTitle => 'My day on the road, in one sheet';

  @override
  String get landingBody =>
      'I see my route, open each job sheet, tick the checklist, photograph before and after, collect the signature and charge — even offline. When the signal returns, I sync everything.';

  @override
  String get landingRoute => 'Today\'s route';

  @override
  String get startNow => 'I start now';

  @override
  String get iHaveAccount => 'I already have an account';

  @override
  String get loginTitle => 'I sign in to my route';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get enter => 'Sign in';

  @override
  String get createAccount => 'I create my company account';

  @override
  String get companyName => 'Company name';

  @override
  String get yourName => 'My name';

  @override
  String get forgotPassword => 'I forgot my password';

  @override
  String get recoverTitle => 'I recover my password';

  @override
  String get recoverBody =>
      'I enter my email and receive a link to choose a new password.';

  @override
  String get sendRecovery => 'Send me the link';

  @override
  String get recoverySent =>
      'If this email has an account, the link is on its way.';

  @override
  String get back => 'Back';

  @override
  String get routeToday => 'My route';

  @override
  String get agenda => 'Agenda';

  @override
  String get clients => 'Clients';

  @override
  String get stock => 'Stock';

  @override
  String get billing => 'Billing';

  @override
  String get settings => 'Settings';

  @override
  String get sync => 'Sync';

  @override
  String pendingSync(int count) {
    return '$count change(s) waiting to sync';
  }

  @override
  String get syncNow => 'I sync now';

  @override
  String get syncedOk => 'Everything is synced.';

  @override
  String get conflictTitle => 'Sync conflict';

  @override
  String get conflictBody =>
      'This sheet changed on the server while I worked offline. I review both versions before deciding.';

  @override
  String get savedOffline =>
      'Saved on this device. I sync when the signal returns.';

  @override
  String get newOrder => 'New job';

  @override
  String get orderTitle => 'What am I going to do?';

  @override
  String get client => 'Client';

  @override
  String get equipment => 'Equipment';

  @override
  String get scheduledDate => 'Date';

  @override
  String get scheduledTime => 'Time';

  @override
  String get priority => 'Priority';

  @override
  String get description => 'Details';

  @override
  String get checklist => 'Checklist';

  @override
  String get addChecklistItem => 'Add item';

  @override
  String get photosBefore => 'Photos before';

  @override
  String get photosAfter => 'Photos after';

  @override
  String get takePhoto => 'I take a photo';

  @override
  String get chooseGallery => 'I choose from the gallery';

  @override
  String get signature => 'Client signature';

  @override
  String get signHere => 'Sign here with your finger';

  @override
  String get signedBy => 'Signed by';

  @override
  String get clear => 'Clear';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get partsUsed => 'Parts I used';

  @override
  String get addPart => 'Add part';

  @override
  String get travelTime => 'Travel (min)';

  @override
  String get executionTime => 'Work (min)';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusOnTheWay => 'On the way';

  @override
  String get statusWorking => 'Working';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusDone => 'Done';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get iAmOnTheWay => 'I am on my way';

  @override
  String get iStarted => 'I started the job';

  @override
  String get iPause => 'I pause';

  @override
  String get iFinish => 'I finished the job';

  @override
  String get openMap => 'Open in my map app';

  @override
  String get newClient => 'New client';

  @override
  String get clientName => 'Client name';

  @override
  String get address => 'Address';

  @override
  String get phone => 'Phone';

  @override
  String get facadePhoto => 'Facade photo';

  @override
  String get equipments => 'Equipments';

  @override
  String get newEquipment => 'New equipment';

  @override
  String get brand => 'Brand';

  @override
  String get model => 'Model';

  @override
  String get serial => 'Serial number';

  @override
  String get equipmentPhoto => 'Equipment photo';

  @override
  String get parts => 'Parts';

  @override
  String get newPart => 'New part';

  @override
  String get sku => 'SKU';

  @override
  String get stockQty => 'In stock';

  @override
  String get minStock => 'Minimum';

  @override
  String get price => 'Price';

  @override
  String get lowStock => 'Low stock';

  @override
  String get quotes => 'Quotes';

  @override
  String get newQuote => 'New quote';

  @override
  String get approvalLink => 'Client approval link';

  @override
  String get charges => 'Charges';

  @override
  String get newCharge => 'New charge';

  @override
  String get amount => 'Amount';

  @override
  String get installments => 'Installments';

  @override
  String get method => 'Method';

  @override
  String get payPartial => 'I record a payment';

  @override
  String get receipt => 'Receipt';

  @override
  String paidOf(String paid, String total) {
    return '$paid of $total paid';
  }

  @override
  String get reports => 'Reports';

  @override
  String get downloadOrdersCsv => 'Download jobs CSV';

  @override
  String get downloadChargesCsv => 'Download charges CSV';

  @override
  String get company => 'Company';

  @override
  String get logo => 'Logo';

  @override
  String get language => 'Language';

  @override
  String get team => 'Team';

  @override
  String get newUser => 'New person';

  @override
  String get roleTechnician => 'Technician';

  @override
  String get roleManager => 'Manager';

  @override
  String get logout => 'I sign out';

  @override
  String get emptyRoute => 'No jobs on my route today. I add the first one.';

  @override
  String get emptyClients => 'No clients yet.';

  @override
  String get emptyStock => 'No parts yet.';

  @override
  String get loading => 'Loading…';

  @override
  String get errorGeneric => 'Something went wrong. I try again.';

  @override
  String get retry => 'Try again';

  @override
  String get select => 'Select';

  @override
  String get none => 'None';

  @override
  String get today => 'Today';

  @override
  String get search => 'Search';

  @override
  String get demoNote => 'Demo data, fictional';
}
