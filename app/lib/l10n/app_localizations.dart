import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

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
    Locale('en'),
    Locale('es'),
    Locale('pt'),
    Locale('pt', 'BR'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Orvik'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Field service orders that work without signal'**
  String get tagline;

  /// No description provided for @landingTitle.
  ///
  /// In en, this message translates to:
  /// **'The whole day on one board, from dispatch to receipt'**
  String get landingTitle;

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Build today\'s route'**
  String get startNow;

  /// No description provided for @iHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Access account'**
  String get iHaveAccount;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enter.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get enter;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create company account'**
  String get createAccount;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get companyName;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get yourName;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Recover password'**
  String get forgotPassword;

  /// No description provided for @recoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover password'**
  String get recoverTitle;

  /// No description provided for @recoverBody.
  ///
  /// In en, this message translates to:
  /// **'Email to receive a new-password link.'**
  String get recoverBody;

  /// No description provided for @sendRecovery.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get sendRecovery;

  /// No description provided for @recoverySent.
  ///
  /// In en, this message translates to:
  /// **'If this email has an account, the link is on its way.'**
  String get recoverySent;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @routeToday.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get routeToday;

  /// No description provided for @agenda.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get agenda;

  /// No description provided for @clients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clients;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @billing.
  ///
  /// In en, this message translates to:
  /// **'Billing'**
  String get billing;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get sync;

  /// No description provided for @pendingSync.
  ///
  /// In en, this message translates to:
  /// **'{count} change(s) waiting to sync'**
  String pendingSync(int count);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncedOk.
  ///
  /// In en, this message translates to:
  /// **'Everything is synced.'**
  String get syncedOk;

  /// No description provided for @conflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync conflict'**
  String get conflictTitle;

  /// No description provided for @conflictBody.
  ///
  /// In en, this message translates to:
  /// **'This sheet changed on the server during offline work. Review both versions before deciding.'**
  String get conflictBody;

  /// No description provided for @savedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. Sync when the signal returns.'**
  String get savedOffline;

  /// No description provided for @newOrder.
  ///
  /// In en, this message translates to:
  /// **'New job'**
  String get newOrder;

  /// No description provided for @orderTitle.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get orderTitle;

  /// No description provided for @client.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get client;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @scheduledDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get scheduledDate;

  /// No description provided for @scheduledTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get scheduledTime;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get description;

  /// No description provided for @checklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklist;

  /// No description provided for @addChecklistItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addChecklistItem;

  /// No description provided for @photosBefore.
  ///
  /// In en, this message translates to:
  /// **'Photos before'**
  String get photosBefore;

  /// No description provided for @photosAfter.
  ///
  /// In en, this message translates to:
  /// **'Photos after'**
  String get photosAfter;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseGallery;

  /// No description provided for @signature.
  ///
  /// In en, this message translates to:
  /// **'Client signature'**
  String get signature;

  /// No description provided for @signHere.
  ///
  /// In en, this message translates to:
  /// **'Sign here with your finger'**
  String get signHere;

  /// No description provided for @signedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by'**
  String get signedBy;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @partsUsed.
  ///
  /// In en, this message translates to:
  /// **'Parts used'**
  String get partsUsed;

  /// No description provided for @addPart.
  ///
  /// In en, this message translates to:
  /// **'Add part'**
  String get addPart;

  /// No description provided for @travelTime.
  ///
  /// In en, this message translates to:
  /// **'Travel (min)'**
  String get travelTime;

  /// No description provided for @executionTime.
  ///
  /// In en, this message translates to:
  /// **'Work (min)'**
  String get executionTime;

  /// No description provided for @statusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get statusScheduled;

  /// No description provided for @statusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get statusOnTheWay;

  /// No description provided for @statusWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get statusWorking;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @iAmOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get iAmOnTheWay;

  /// No description provided for @iStarted.
  ///
  /// In en, this message translates to:
  /// **'Start job'**
  String get iStarted;

  /// No description provided for @iPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get iPause;

  /// No description provided for @iFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish job'**
  String get iFinish;

  /// No description provided for @openMap.
  ///
  /// In en, this message translates to:
  /// **'Open in map app'**
  String get openMap;

  /// No description provided for @newClient.
  ///
  /// In en, this message translates to:
  /// **'New client'**
  String get newClient;

  /// No description provided for @clientName.
  ///
  /// In en, this message translates to:
  /// **'Client name'**
  String get clientName;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @facadePhoto.
  ///
  /// In en, this message translates to:
  /// **'Facade photo'**
  String get facadePhoto;

  /// No description provided for @equipments.
  ///
  /// In en, this message translates to:
  /// **'Equipments'**
  String get equipments;

  /// No description provided for @newEquipment.
  ///
  /// In en, this message translates to:
  /// **'New equipment'**
  String get newEquipment;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @serial.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get serial;

  /// No description provided for @equipmentPhoto.
  ///
  /// In en, this message translates to:
  /// **'Equipment photo'**
  String get equipmentPhoto;

  /// No description provided for @parts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get parts;

  /// No description provided for @newPart.
  ///
  /// In en, this message translates to:
  /// **'New part'**
  String get newPart;

  /// No description provided for @sku.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get sku;

  /// No description provided for @stockQty.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get stockQty;

  /// No description provided for @minStock.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get minStock;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get lowStock;

  /// No description provided for @quotes.
  ///
  /// In en, this message translates to:
  /// **'Quotes'**
  String get quotes;

  /// No description provided for @newQuote.
  ///
  /// In en, this message translates to:
  /// **'New quote'**
  String get newQuote;

  /// No description provided for @approvalLink.
  ///
  /// In en, this message translates to:
  /// **'Client approval link'**
  String get approvalLink;

  /// No description provided for @charges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get charges;

  /// No description provided for @newCharge.
  ///
  /// In en, this message translates to:
  /// **'New charge'**
  String get newCharge;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @installments.
  ///
  /// In en, this message translates to:
  /// **'Installments'**
  String get installments;

  /// No description provided for @method.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get method;

  /// No description provided for @payPartial.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get payPartial;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @paidOf.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total} paid'**
  String paidOf(String paid, String total);

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @downloadOrdersCsv.
  ///
  /// In en, this message translates to:
  /// **'Download jobs CSV'**
  String get downloadOrdersCsv;

  /// No description provided for @downloadChargesCsv.
  ///
  /// In en, this message translates to:
  /// **'Download charges CSV'**
  String get downloadChargesCsv;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @logo.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get logo;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @team.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get team;

  /// No description provided for @newUser.
  ///
  /// In en, this message translates to:
  /// **'New person'**
  String get newUser;

  /// No description provided for @roleTechnician.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get roleTechnician;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @emptyRoute.
  ///
  /// In en, this message translates to:
  /// **'No jobs on the route today. Add the first one.'**
  String get emptyRoute;

  /// No description provided for @emptyClients.
  ///
  /// In en, this message translates to:
  /// **'No clients yet.'**
  String get emptyClients;

  /// No description provided for @emptyStock.
  ///
  /// In en, this message translates to:
  /// **'No parts yet.'**
  String get emptyStock;

  /// No description provided for @emptyCharges.
  ///
  /// In en, this message translates to:
  /// **'No charges yet.'**
  String get emptyCharges;

  /// No description provided for @emptyDayOrders.
  ///
  /// In en, this message translates to:
  /// **'No jobs on this day.'**
  String get emptyDayOrders;

  /// No description provided for @emptyEquipments.
  ///
  /// In en, this message translates to:
  /// **'No equipment yet.'**
  String get emptyEquipments;

  /// No description provided for @emptyQuotes.
  ///
  /// In en, this message translates to:
  /// **'No quotes yet.'**
  String get emptyQuotes;

  /// No description provided for @copyPix.
  ///
  /// In en, this message translates to:
  /// **'Copy Pix'**
  String get copyPix;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this search.'**
  String get noResults;

  /// No description provided for @openCheckout.
  ///
  /// In en, this message translates to:
  /// **'Open checkout'**
  String get openCheckout;

  /// No description provided for @pixCopied.
  ///
  /// In en, this message translates to:
  /// **'Pix copied.'**
  String get pixCopied;

  /// No description provided for @searchClients.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get searchClients;

  /// No description provided for @searchParts.
  ///
  /// In en, this message translates to:
  /// **'Search by name or SKU'**
  String get searchParts;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGeneric;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @demoNote.
  ///
  /// In en, this message translates to:
  /// **'Demo data, fictional'**
  String get demoNote;

  /// No description provided for @landingSupport.
  ///
  /// In en, this message translates to:
  /// **'Day route, job sheet with checklist, before/after photos, parts, signature and Pix charging — even offline, with version conflicts shown instead of overwritten.'**
  String get landingSupport;

  /// No description provided for @offlineProofLabel.
  ///
  /// In en, this message translates to:
  /// **'No signal — saved on this device'**
  String get offlineProofLabel;

  /// No description provided for @syncedProofLabel.
  ///
  /// In en, this message translates to:
  /// **'Signal back — synced'**
  String get syncedProofLabel;

  /// No description provided for @demoStop1Service.
  ///
  /// In en, this message translates to:
  /// **'Store split unit preventive service'**
  String get demoStop1Service;

  /// No description provided for @demoStop2Service.
  ///
  /// In en, this message translates to:
  /// **'Condenser capacitor replacement'**
  String get demoStop2Service;

  /// No description provided for @demoStop3Service.
  ///
  /// In en, this message translates to:
  /// **'12,000 BTU split unit installation'**
  String get demoStop3Service;

  /// No description provided for @demoStop4Service.
  ///
  /// In en, this message translates to:
  /// **'Piping leak repair'**
  String get demoStop4Service;

  /// No description provided for @demoCheck1.
  ///
  /// In en, this message translates to:
  /// **'Check power and breaker'**
  String get demoCheck1;

  /// No description provided for @demoCheck2.
  ///
  /// In en, this message translates to:
  /// **'Photograph before service'**
  String get demoCheck2;

  /// No description provided for @demoCheck3.
  ///
  /// In en, this message translates to:
  /// **'Test with client'**
  String get demoCheck3;

  /// No description provided for @demoPhotoTag.
  ///
  /// In en, this message translates to:
  /// **'Before & after captured'**
  String get demoPhotoTag;

  /// No description provided for @demoSignedTag.
  ///
  /// In en, this message translates to:
  /// **'Signature captured on screen'**
  String get demoSignedTag;

  /// No description provided for @demoChargeTag.
  ///
  /// In en, this message translates to:
  /// **'Pix · 3x · R\$ 380.00'**
  String get demoChargeTag;

  /// No description provided for @demoPartsTag.
  ///
  /// In en, this message translates to:
  /// **'Split air filter · 35uF capacitor'**
  String get demoPartsTag;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume work'**
  String get resume;

  /// No description provided for @boardTitle.
  ///
  /// In en, this message translates to:
  /// **'Day board'**
  String get boardTitle;

  /// No description provided for @unassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassigned;

  /// No description provided for @nextVisit.
  ///
  /// In en, this message translates to:
  /// **'Next stop'**
  String get nextVisit;

  /// No description provided for @openSheet.
  ///
  /// In en, this message translates to:
  /// **'Open full sheet'**
  String get openSheet;

  /// No description provided for @reschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get reschedule;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get cancelOrder;

  /// No description provided for @cancelOrderBody.
  ///
  /// In en, this message translates to:
  /// **'The job leaves the route and the agenda. The record stays in history.'**
  String get cancelOrderBody;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled.'**
  String get orderCancelled;

  /// No description provided for @orderRescheduled.
  ///
  /// In en, this message translates to:
  /// **'Time updated.'**
  String get orderRescheduled;

  /// No description provided for @assignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get assignedTo;

  /// No description provided for @conflictPending.
  ///
  /// In en, this message translates to:
  /// **'Pending version conflict'**
  String get conflictPending;

  /// No description provided for @inspectorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Select a job to open its sheet here.'**
  String get inspectorEmpty;

  /// No description provided for @inspectorHide.
  ///
  /// In en, this message translates to:
  /// **'Collapse sheet'**
  String get inspectorHide;

  /// No description provided for @technician.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get technician;

  /// No description provided for @ruleOffline.
  ///
  /// In en, this message translates to:
  /// **'Without signal the work continues: sheet, checklist and photos stay on the device.'**
  String get ruleOffline;

  /// No description provided for @ruleConflict.
  ///
  /// In en, this message translates to:
  /// **'Two diverging versions become a visible conflict on the sheet, never a silent overwrite.'**
  String get ruleConflict;

  /// No description provided for @ruleSync.
  ///
  /// In en, this message translates to:
  /// **'When the signal returns the queue syncs once, without duplicates.'**
  String get ruleSync;

  /// No description provided for @photoCaption.
  ///
  /// In en, this message translates to:
  /// **'Technician installing an air unit in the field'**
  String get photoCaption;

  /// No description provided for @photoCredit.
  ///
  /// In en, this message translates to:
  /// **'Photo: SuperTech HVAC Services · Flickr · CC BY-SA 2.0'**
  String get photoCredit;

  /// No description provided for @proofTitle.
  ///
  /// In en, this message translates to:
  /// **'From dispatch to receipt without signal — follow the proof'**
  String get proofTitle;

  /// No description provided for @proofStepOpen.
  ///
  /// In en, this message translates to:
  /// **'Open sheet'**
  String get proofStepOpen;

  /// No description provided for @proofStepPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get proofStepPhoto;

  /// No description provided for @proofStepOffline.
  ///
  /// In en, this message translates to:
  /// **'Finish offline'**
  String get proofStepOffline;

  /// No description provided for @proofStepCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get proofStepCharge;

  /// No description provided for @proofRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get proofRestart;

  /// No description provided for @proofDone.
  ///
  /// In en, this message translates to:
  /// **'Proof complete: sheet, photos, queue and receipt.'**
  String get proofDone;

  /// No description provided for @proofDayBar.
  ///
  /// In en, this message translates to:
  /// **'Day route · 4 stops'**
  String get proofDayBar;

  /// No description provided for @proofReceiptPaid.
  ///
  /// In en, this message translates to:
  /// **'Fully paid · Pix 3x'**
  String get proofReceiptPaid;

  /// No description provided for @nextStepCharge.
  ///
  /// In en, this message translates to:
  /// **'Next step: create the charge for this job.'**
  String get nextStepCharge;

  /// No description provided for @nextStepSignalBack.
  ///
  /// In en, this message translates to:
  /// **'Next step: sync when the signal returns.'**
  String get nextStepSignalBack;

  /// No description provided for @chargeOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get chargeOpen;

  /// No description provided for @chargePartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get chargePartial;

  /// No description provided for @chargePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get chargePaid;

  /// No description provided for @chargeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get chargeCancelled;

  /// No description provided for @cancelCharge.
  ///
  /// In en, this message translates to:
  /// **'Cancel charge'**
  String get cancelCharge;

  /// No description provided for @cancelChargeBody.
  ///
  /// In en, this message translates to:
  /// **'The balance stops being due. Payments already received and their receipts are kept.'**
  String get cancelChargeBody;

  /// No description provided for @chargeCancelledToast.
  ///
  /// In en, this message translates to:
  /// **'Charge cancelled. Receipts kept.'**
  String get chargeCancelledToast;

  /// No description provided for @chargeCancelledNote.
  ///
  /// In en, this message translates to:
  /// **'Cancelled, paid amount kept'**
  String get chargeCancelledNote;

  /// No description provided for @conflictKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Resend the device edit'**
  String get conflictKeepMine;

  /// No description provided for @conflictKeepServer.
  ///
  /// In en, this message translates to:
  /// **'Keep server version'**
  String get conflictKeepServer;

  /// No description provided for @conflictResolvedToast.
  ///
  /// In en, this message translates to:
  /// **'Conflict resolved.'**
  String get conflictResolvedToast;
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
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
