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
  String get landingTitle =>
      'The whole day on one board, from dispatch to receipt';

  @override
  String get startNow => 'Build today\'s route';

  @override
  String get iHaveAccount => 'Access account';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get enter => 'Sign in';

  @override
  String get createAccount => 'Create company account';

  @override
  String get companyName => 'Company name';

  @override
  String get yourName => 'Name';

  @override
  String get forgotPassword => 'Recover password';

  @override
  String get recoverTitle => 'Recover password';

  @override
  String get recoverBody => 'Email to receive a new-password link.';

  @override
  String get sendRecovery => 'Send link';

  @override
  String get recoverySent =>
      'If this email has an account, the link is on its way.';

  @override
  String get back => 'Back';

  @override
  String get routeToday => 'Route';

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
  String get syncNow => 'Sync now';

  @override
  String get syncedOk => 'Everything is synced.';

  @override
  String get conflictTitle => 'Sync conflict';

  @override
  String get conflictBody =>
      'This sheet changed on the server during offline work. Review both versions before deciding.';

  @override
  String get savedOffline =>
      'Saved on this device. Sync when the signal returns.';

  @override
  String get newOrder => 'New job';

  @override
  String get orderTitle => 'Job';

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
  String get takePhoto => 'Take photo';

  @override
  String get chooseGallery => 'Choose from gallery';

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
  String get partsUsed => 'Parts used';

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
  String get iAmOnTheWay => 'On the way';

  @override
  String get iStarted => 'Start job';

  @override
  String get iPause => 'Pause';

  @override
  String get iFinish => 'Finish job';

  @override
  String get openMap => 'Open in map app';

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
  String get payPartial => 'Record payment';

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
  String get logout => 'Sign out';

  @override
  String get emptyRoute => 'No jobs on the route today. Add the first one.';

  @override
  String get emptyClients => 'No clients yet.';

  @override
  String get emptyStock => 'No parts yet.';

  @override
  String get emptyCharges => 'No charges yet.';

  @override
  String get emptyDayOrders => 'No jobs on this day.';

  @override
  String get emptyEquipments => 'No equipment yet.';

  @override
  String get emptyQuotes => 'No quotes yet.';

  @override
  String get copyPix => 'Copy Pix';

  @override
  String get moreActions => 'More actions';

  @override
  String get noResults => 'Nothing matches this search.';

  @override
  String get openCheckout => 'Open checkout';

  @override
  String get pixCopied => 'Pix copied.';

  @override
  String get searchClients => 'Search by name';

  @override
  String get searchParts => 'Search by name or SKU';

  @override
  String get loading => 'Loading…';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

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

  @override
  String get landingSupport =>
      'Day route, job sheet with checklist, before/after photos, parts, signature and Pix charging — even offline, with version conflicts shown instead of overwritten.';

  @override
  String get offlineProofLabel => 'No signal — saved on this device';

  @override
  String get syncedProofLabel => 'Signal back — synced';

  @override
  String get demoStop1Service => 'Store split unit preventive service';

  @override
  String get demoStop2Service => 'Condenser capacitor replacement';

  @override
  String get demoStop3Service => '12,000 BTU split unit installation';

  @override
  String get demoStop4Service => 'Piping leak repair';

  @override
  String get demoCheck1 => 'Check power and breaker';

  @override
  String get demoCheck2 => 'Photograph before service';

  @override
  String get demoCheck3 => 'Test with client';

  @override
  String get demoPhotoTag => 'Before & after captured';

  @override
  String get demoSignedTag => 'Signature captured on screen';

  @override
  String get demoChargeTag => 'Pix · 3x · R\$ 380.00';

  @override
  String get demoPartsTag => 'Split air filter · 35uF capacitor';

  @override
  String get resume => 'Resume work';

  @override
  String get boardTitle => 'Day board';

  @override
  String get unassigned => 'Unassigned';

  @override
  String get nextVisit => 'Next stop';

  @override
  String get openSheet => 'Open full sheet';

  @override
  String get reschedule => 'Reschedule';

  @override
  String get cancelOrder => 'Cancel order';

  @override
  String get cancelOrderBody =>
      'The job leaves the route and the agenda. The record stays in history.';

  @override
  String get orderCancelled => 'Order cancelled.';

  @override
  String get orderRescheduled => 'Time updated.';

  @override
  String get assignedTo => 'Assigned to';

  @override
  String get conflictPending => 'Pending version conflict';

  @override
  String get inspectorEmpty => 'Select a job to open its sheet here.';

  @override
  String get inspectorHide => 'Collapse sheet';

  @override
  String get technician => 'Technician';

  @override
  String get ruleOffline =>
      'Without signal the work continues: sheet, checklist and photos stay on the device.';

  @override
  String get ruleConflict =>
      'Two diverging versions become a visible conflict on the sheet, never a silent overwrite.';

  @override
  String get ruleSync =>
      'When the signal returns the queue syncs once, without duplicates.';

  @override
  String get photoCaption => 'Technician installing an air unit in the field';

  @override
  String get photoCredit =>
      'Photo: SuperTech HVAC Services · Flickr · CC BY-SA 2.0';

  @override
  String get proofTitle =>
      'From dispatch to receipt without signal — follow the proof';

  @override
  String get proofStepOpen => 'Open sheet';

  @override
  String get proofStepPhoto => 'Photos';

  @override
  String get proofStepOffline => 'Finish offline';

  @override
  String get proofStepCharge => 'Charge';

  @override
  String get proofRestart => 'Restart';

  @override
  String get proofDone => 'Proof complete: sheet, photos, queue and receipt.';

  @override
  String get proofDayBar => 'Day route · 4 stops';

  @override
  String get proofReceiptPaid => 'Fully paid · Pix 3x';

  @override
  String get nextStepCharge => 'Next step: create the charge for this job.';

  @override
  String get nextStepSignalBack => 'Next step: sync when the signal returns.';

  @override
  String get chargeOpen => 'Open';

  @override
  String get chargePartial => 'Partial';

  @override
  String get chargePaid => 'Paid';

  @override
  String get chargeCancelled => 'Cancelled';

  @override
  String get cancelCharge => 'Cancel charge';

  @override
  String get cancelChargeBody =>
      'The balance stops being due. Payments already received and their receipts are kept.';

  @override
  String get chargeCancelledToast => 'Charge cancelled. Receipts kept.';

  @override
  String get chargeCancelledNote => 'Cancelled, paid amount kept';

  @override
  String get conflictKeepMine => 'Resend the device edit';

  @override
  String get conflictKeepServer => 'Keep server version';

  @override
  String get conflictResolvedToast => 'Conflict resolved.';
}
