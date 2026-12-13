// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Treatment Tracker';

  @override
  String get home => 'Home';

  @override
  String get medicaments => 'Medications';

  @override
  String get traitements => 'Treatments';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get notifications => 'Notifications';

  @override
  String get about => 'About';

  @override
  String get myProfile => 'My Profile';

  @override
  String get personalInfo => 'Personal Information';

  @override
  String get manageProfile => 'Manage your profile information';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone Number';

  @override
  String get birthDate => 'Date of Birth';

  @override
  String get gender => 'Gender';

  @override
  String get female => 'Female';

  @override
  String get male => 'Male';

  @override
  String get other => 'Other';

  @override
  String get saveProfile => 'Save Profile';

  @override
  String get saving => 'Saving...';

  @override
  String get profileSaved => 'Profile saved successfully.';

  @override
  String get profileSaveError => 'An error occurred while saving.';

  @override
  String get chooseLanguage => 'Choose Language';

  @override
  String get manageReminders => 'Manage Reminders';

  @override
  String get appInformation => 'App Information';

  @override
  String get close => 'Close';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get enableNotifications => 'Enable Notifications';

  @override
  String get notificationDescription =>
      'Receive reminders so you don\'t forget to take your medication.';

  @override
  String get aboutDescription =>
      'An app to organize and track your medications and treatments.';

  @override
  String get version => 'Version';

  @override
  String get developer => 'Developed as part of a university project';

  @override
  String get choosePhoto => 'Choose Photo';

  @override
  String get cancel => 'Cancel';

  @override
  String get logout => 'Sign out';

  @override
  String get logoutConfirmation => 'Are you sure you want to sign out?';

  @override
  String get showMenu => 'Expand menu';

  @override
  String get hideMenu => 'Collapse menu';

  @override
  String get statistics => 'Statistics';

  @override
  String get medicationTracking => 'Dose Tracking';

  @override
  String get myMedications => 'My Medications';

  @override
  String get myTreatments => 'My Treatments';

  @override
  String get deleteQuestion => 'Do you want to delete?';

  @override
  String deleteMedicationQuestion(Object name) {
    return 'Do you want to delete $name?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get noMedication => 'No medications';

  @override
  String get noTreatment => 'No treatments';

  @override
  String get error => 'Error';

  @override
  String get stopped => 'Stopped';

  @override
  String get completed => 'Completed';

  @override
  String get inProgress => 'In Progress';

  @override
  String get stop => 'Stop';

  @override
  String get allTreatments => 'All Treatments';

  @override
  String get medication => 'Medication';

  @override
  String get dose => 'Dose';

  @override
  String get duration => 'Duration';

  @override
  String get days => 'days';

  @override
  String get start => 'Start';

  @override
  String get status => 'Status';

  @override
  String get active => 'Active';

  @override
  String get takenDoses => 'Taken Doses';

  @override
  String get missedDoses => 'Missed Doses';

  @override
  String get noRecordedDose => 'No recorded doses';

  @override
  String get globalAdherenceRate => 'Overall Adherence Rate';

  @override
  String get adherenceRate => 'Adherence Rate';

  @override
  String get doseHistory => 'Dose History';

  @override
  String get date => 'Date';

  @override
  String get scheduledTime => 'Scheduled Time';

  @override
  String get actualDoseTime => 'Actual Dose Time';

  @override
  String get pending => 'Pending';

  @override
  String get doseTaken => 'Taken';

  @override
  String get missed => 'Missed';

  @override
  String get postponed => 'Postponed';

  @override
  String get noDoseToday => 'No doses on this day';

  @override
  String get dosesOf => 'Doses for';

  @override
  String get taken => 'Taken';

  @override
  String get day => 'Day';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get dailySevenDays => 'Daily - 7 days';

  @override
  String get weeklyFourWeeks => 'Weekly - 4 weeks';

  @override
  String get monthlySixMonths => 'Monthly - 6 months';

  @override
  String get adherenceCharts => 'Adherence Charts';

  @override
  String get performed => 'Taken';

  @override
  String get forgotten => 'Missed';

  @override
  String get day6 => '6 days ago';

  @override
  String get day5 => '5 days ago';

  @override
  String get day4 => '4 days ago';

  @override
  String get day3 => '3 days ago';

  @override
  String get day2 => '2 days ago';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get todayShort => 'Today';

  @override
  String get week3 => '3 weeks ago';

  @override
  String get week2 => '2 weeks ago';

  @override
  String get week1 => 'Last week';

  @override
  String get thisWeek => 'This week';

  @override
  String get month5 => '5 months ago';

  @override
  String get month4 => '4 months ago';

  @override
  String get month3 => '3 months ago';

  @override
  String get month2 => '2 months ago';

  @override
  String get month1 => 'Last month';

  @override
  String get thisMonth => 'This month';

  @override
  String get editMedication => 'Edit Medication';

  @override
  String get newMedication => 'New Medication';

  @override
  String get name => 'Name';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get form => 'Form (tablets, syrup...)';

  @override
  String get dosage => 'Strength (e.g. 500 mg)';

  @override
  String get save => 'Save';

  @override
  String get newTreatment => 'New Treatment';

  @override
  String get addMedicationFirst => 'Add a medication first';

  @override
  String get chooseMedication => 'Choose a medication';

  @override
  String get doseExample => 'Dose (e.g. one tablet)';

  @override
  String get doseRequired => 'Dose is required';

  @override
  String get doseSchedule => 'Dose Schedule';

  @override
  String get add => 'Add';

  @override
  String get meal => 'Meals';

  @override
  String get before => 'Before meals';

  @override
  String get after => 'After meals';

  @override
  String get anytime => 'Anytime';

  @override
  String get startDate => 'Start Date';

  @override
  String get durationDays => 'Duration (days)';

  @override
  String get durationValidation => 'From 1 to 365 days';

  @override
  String get addScheduleRequired => 'Add at least one scheduled time';

  @override
  String get treatmentDetails => 'Treatment Details';

  @override
  String get adherenceHistory => 'Dose History';

  @override
  String get navStatistics => 'Statistics';

  @override
  String get navSettings => 'Settings';

  @override
  String get navAbout => 'About';

  @override
  String greeting(Object name) {
    return 'Hello, $name';
  }

  @override
  String get homeHeroTitle => 'Take Care of Your Health';

  @override
  String get homeHeroDescription =>
      'Track your treatments and daily doses with ease.';

  @override
  String get dailyTracking => 'Today\'s Tracking';

  @override
  String get nextDose => 'Next Dose';

  @override
  String get quickAccess => 'Quick Access';

  @override
  String get remaining => 'Remaining';

  @override
  String scheduledToday(Object count) {
    return '$count doses scheduled today';
  }

  @override
  String get noUpcomingDose => 'No upcoming doses';

  @override
  String get today => 'Today';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get stockEmpty => 'Out of Stock';

  @override
  String get stockLow => 'Low Stock';

  @override
  String get stockAvailable => 'Stock Available';

  @override
  String get medicationExpired => 'Medication Expired';

  @override
  String get expirySoon => 'Expiring Soon';

  @override
  String get expiresToday => 'Expires Today';

  @override
  String expiresInDays(Object days) {
    return 'Expires in $days days';
  }

  @override
  String expiredSinceDays(Object days) {
    return 'Expired $days days ago';
  }

  @override
  String get quantityToAdd => 'Quantity to Add';

  @override
  String get stockLabel => 'Stock:';

  @override
  String get expiryLabel => 'Expiry Date:';

  @override
  String get stockManagementTitle => 'Medication Management';

  @override
  String get stockManagementDescription =>
      'Manage your medications and monitor your stock.';

  @override
  String get searchMedication => 'Search for a medication...';

  @override
  String get totalMedications => 'Total Medications';

  @override
  String get availableStock => 'Available Stock';

  @override
  String get lowStockCount => 'Low Stock';

  @override
  String get filterAll => 'All';

  @override
  String get filterLowStock => 'Low Stock';

  @override
  String get filterExpiringSoon => 'Expiring Soon';

  @override
  String get filterExpired => 'Expired';

  @override
  String get noMedicationFound => 'No medication found';

  @override
  String get renewTreatment => 'Renew Treatment';

  @override
  String get newDurationDays => 'New Duration (days)';

  @override
  String get confirm => 'Confirm';

  @override
  String get durationRangeError => 'Duration must be between 1 and 365 days.';

  @override
  String get treatmentCreated => 'New treatment created successfully.';

  @override
  String get confirmStopTreatment =>
      'Are you sure you want to stop this treatment?';

  @override
  String get confirmDeleteTreatment =>
      'Are you sure you want to delete this treatment?';

  @override
  String get renew => 'Renew';

  @override
  String get seeDetails => 'View Details';

  @override
  String get firstTreatmentHint => 'Add your first treatment to get started.';

  @override
  String get treatmentTrackingTitle => 'Your Treatment Tracking';

  @override
  String get treatmentTrackingDescription =>
      'View and manage your treatments easily.';

  @override
  String get all => 'All';

  @override
  String get activeTreatments => 'Active';

  @override
  String get stoppedTreatments => 'Stopped';

  @override
  String get followDosesDescription =>
      'Track your progress and treatment adherence.';

  @override
  String get generalSummary => 'General Summary';

  @override
  String get performedDoseRate => 'Taken Dose Rate';

  @override
  String get adherenceEvolution => 'Adherence Evolution';

  @override
  String get doseDistribution => 'Dose Distribution';

  @override
  String get totalRecordedDoses => 'Total Recorded Doses';

  @override
  String get additionalInformation => 'Additional information';

  @override
  String get addMedicationPhoto => 'Add medication photo';

  @override
  String get addStock => 'Add stock';

  @override
  String get alertThreshold => 'Alert threshold';

  @override
  String get atTime => 'at';

  @override
  String get chooseDate => 'Choose date';

  @override
  String get chooseDoseTimes => 'Choose dose times';

  @override
  String get createTreatmentDescription => 'Create a new treatment';

  @override
  String get currentStock => 'Current stock';

  @override
  String get deleteDate => 'Delete date';

  @override
  String get doseLabel => 'Dose';

  @override
  String get edit => 'Edit';

  @override
  String get editTreatment => 'Edit treatment';

  @override
  String get editTreatmentDescription => 'Edit treatment information';

  @override
  String get enterDosage => 'Enter dosage';

  @override
  String enterField(String champ) {
    return 'Enter $champ';
  }

  @override
  String get enterForm => 'Enter form';

  @override
  String get enterValidNumber => 'Enter a valid number';

  @override
  String get expiryDate => 'Expiry date';

  @override
  String get imageError => 'Image error';

  @override
  String get invalidQuantity => 'Invalid quantity';

  @override
  String get medicationAndDosage => 'Medication and dosage';

  @override
  String get medicationDetails => 'Medication details';

  @override
  String get medicationInformation => 'Medication information';

  @override
  String get noStockMovement => 'No stock movements';

  @override
  String get notes => 'Notes';

  @override
  String get notificationsDisabled => 'Notifications are disabled';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get noUsageHistory => 'No usage history';

  @override
  String get quantityMustBePositive => 'Quantity must be greater than zero';

  @override
  String get quantityPerDose => 'Quantity per dose';

  @override
  String get quantityPerDoseHelper => 'Amount to take each time';

  @override
  String get statisticsDescription =>
      'Summary of treatment and dose statistics';

  @override
  String get statusLabel => 'Status';

  @override
  String get stockAddedSuccessfully => 'Stock added successfully';

  @override
  String get stockAddition => 'Stock addition';

  @override
  String get stockAlertHelper =>
      'You will be notified when stock reaches this threshold';

  @override
  String get stockManagement => 'Stock management';

  @override
  String get stockMovementHistory => 'Stock movement history';

  @override
  String get stockRemoval => 'Stock removal';

  @override
  String get stockUnit => 'Stock unit';

  @override
  String get tapToChoosePhoto => 'Tap to choose a photo';

  @override
  String get testNotificationSent => 'Test notification sent';

  @override
  String get testStockAlert => 'Test stock alert';

  @override
  String get treatmentDuration => 'Treatment duration';

  @override
  String get unitCapsule => 'Capsule';

  @override
  String get unitDose => 'Dose';

  @override
  String get unitDrop => 'Drop';

  @override
  String get unitMl => 'mL';

  @override
  String get unitSachet => 'Sachet';

  @override
  String get unitTablet => 'Tablet';

  @override
  String get unitUnit => 'Unit';

  @override
  String get usageHistory => 'Usage history';
}
