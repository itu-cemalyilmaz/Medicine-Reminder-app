// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Medicine Reminder';

  @override
  String get medicineListTitle => 'My Medicines';

  @override
  String get addMedicineTitle => 'Add Medicine';

  @override
  String get editMedicineTitle => 'Edit Medicine';

  @override
  String get addMedicineTooltip => 'Add Medicine';

  @override
  String get historyTooltip => 'History / Stats';

  @override
  String get emptyMedicineList =>
      'No medicines yet. Use the \"+\" button to add your first reminder.';

  @override
  String get deleteMedicineTitle => 'Delete Medicine';

  @override
  String deleteMedicineMessage(Object name) {
    return '\"$name\" will be removed. All reminders will be cancelled.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String deletedMedicineMessage(Object name) {
    return '$name deleted.';
  }

  @override
  String get startDatePickerHelp => 'Start Date';

  @override
  String get endDatePickerHelp => 'End Date';

  @override
  String get select => 'Select';

  @override
  String get timePickerHelp => 'Pick Time';

  @override
  String get errorEndBeforeStart =>
      'End date cannot be earlier than the start date.';

  @override
  String get errorNoTimes => 'Add at least one reminder time.';

  @override
  String get errorNoDays => 'Select at least one weekday.';

  @override
  String get medicineNameLabel => 'Medicine name';

  @override
  String get requiredField => 'Required';

  @override
  String get doseLabel => 'Dose';

  @override
  String get notesLabel => 'Notes (optional)';

  @override
  String get startLabel => 'Start';

  @override
  String get endLabel => 'End';

  @override
  String get reminderTimes => 'Reminder Times';

  @override
  String get editTime => 'Edit time';

  @override
  String get remove => 'Remove';

  @override
  String get addTime => 'Add time';

  @override
  String get days => 'Days';

  @override
  String get weekdaysPreset => 'Weekdays';

  @override
  String get weekendPreset => 'Weekend';

  @override
  String get allDaysPreset => 'All';

  @override
  String get save => 'Save';

  @override
  String get historyTitle => 'History / Stats';

  @override
  String get last7Days => 'Last 7 Days';

  @override
  String get statsTaken => 'Taken';

  @override
  String get statsMissed => 'Missed';

  @override
  String get statsSnoozed => 'Snoozed';

  @override
  String get noLogs => 'No entries yet.';

  @override
  String plannedAt(Object time) {
    return 'Scheduled: $time';
  }

  @override
  String takenAt(Object time) {
    return 'Taken: $time';
  }

  @override
  String get statusTaken => 'Taken';

  @override
  String get statusMissed => 'Missed';

  @override
  String get statusSnoozed => 'Snoozed';

  @override
  String get permissionRationale =>
      'Allow notifications so we can remind you about your medicines.';

  @override
  String get notificationsGranted => 'Notifications enabled.';

  @override
  String get notificationsDenied =>
      'Notifications are disabled. Enable them from settings.';

  @override
  String get notificationActionTaken => 'Taken';

  @override
  String get notificationActionSnooze => 'Snooze';

  @override
  String get notificationActionSkip => 'Skip';

  @override
  String get languageTooltip => 'Change language';

  @override
  String get themeTooltip => 'Toggle theme';

  @override
  String get languageSystemOption => 'System default';

  @override
  String get languageTurkishOption => 'Turkish';

  @override
  String get languageEnglishOption => 'English';

  @override
  String get weekdayShortMonday => 'Mon';

  @override
  String get weekdayShortTuesday => 'Tue';

  @override
  String get weekdayShortWednesday => 'Wed';

  @override
  String get weekdayShortThursday => 'Thu';

  @override
  String get weekdayShortFriday => 'Fri';

  @override
  String get weekdayShortSaturday => 'Sat';

  @override
  String get weekdayShortSunday => 'Sun';

  @override
  String get aiSuggestionsTitle => 'AI suggestions';

  @override
  String get aiSuggestionsPreview =>
      'Review two-sentence placeholders until your AI API key is connected.';

  @override
  String get aiSuggestionsEmptyState =>
      'Add medications to unlock two-sentence AI briefings per drug.';

  @override
  String get aiSuggestionsViewButton => 'Open AI briefings';

  @override
  String get aiSuggestionsConnectCta =>
      'Connect your AI API to fill these two lines with leaflet insights.';

  @override
  String get aiSuggestionsError =>
      'We could not reach the AI service. Try again in a moment.';

  @override
  String get aiSuggestionsRetry => 'Retry';

  @override
  String get timingBucketMorning => 'Morning';

  @override
  String get timingBucketMidday => 'Midday';

  @override
  String get timingBucketEvening => 'Evening';

  @override
  String get timingBucketLateNight => 'Late night';

  @override
  String get overviewAdherenceLabel => 'adherence';

  @override
  String get overviewTherapySnapshot => 'Therapy snapshot';

  @override
  String overviewMomentumMessage(Object current, Object best) {
    return 'Keep riding the momentum. Streak $current days \\u2022 Best $best days';
  }

  @override
  String get historyKpiAdherenceLabel => 'Adherence rate';

  @override
  String get historyKpiAdherenceTrendSteady => '+ steady';

  @override
  String get historyKpiAdherenceTrendImprove => '+ needs focus';

  @override
  String get historyKpiStreakLabel => 'Active streak';

  @override
  String get historyKpiStreakStart => 'start today';

  @override
  String historyKpiStreakBest(Object days) {
    return 'best $days days';
  }

  @override
  String get historyKpiOnTimeLabel => 'On-time doses';

  @override
  String get historyKpiOnTimeUpToDate => 'up to date';

  @override
  String historyKpiOnTimePending(Object doses) {
    return '$doses pending doses';
  }

  @override
  String get historyTrendTitle => 'Weekly adherence trend';

  @override
  String get historyTrendEmpty =>
      'Tracking will appear here after a few days of logs.';

  @override
  String get historyTimingTitle => 'Timing patterns';

  @override
  String get historyTimingEmpty =>
      'Once reminders are logged we will spotlight the busiest parts of your day.';

  @override
  String get historyInsightsEmpty =>
      'Insights will unlock once tracking data is available.';

  @override
  String get historyInsightsTitle => 'Interactive insights';

  @override
  String get historyTimelineTitle => 'Recent timeline';

  @override
  String get historyInsightConsistencyTitle => 'Consistency';

  @override
  String historyInsightConsistencyHigh(Object day) {
    return 'Rock solid! $day led the week—copy that routine elsewhere.';
  }

  @override
  String historyInsightConsistencyLow(Object percentage) {
    return 'Small tweaks boost adherence. Anchor reminders to a daily habit to lift it above $percentage%.';
  }

  @override
  String get historyInsightTimingTitle => 'Timing focus';

  @override
  String get historyInsightTimingEmpty =>
      'Once we learn your rhythm, we will highlight the calmest window.';

  @override
  String historyInsightTimingTip(Object window) {
    return '$window hosts the bulk of doses—use that energy to stack new meds nearby.';
  }

  @override
  String get historyInsightSnoozeTitle => 'Snooze watch';

  @override
  String get historyInsightSnoozeLow =>
      'Snoozes stay low. Keep leveraging reminders before they ring.';

  @override
  String get historyInsightSnoozeHigh =>
      'Snoozes are creeping up—consider nudging reminders earlier or pairing them with alarms.';

  @override
  String get historyInsightOpportunityTitle => 'Opportunity';

  @override
  String historyInsightOpportunityTip(Object day) {
    return 'Lowest momentum hit on $day. Plan a gentle nudge or caregiver check-in there.';
  }

  @override
  String get sideEffectsTitle => 'Side Effects';

  @override
  String get logNewSideEffect => 'Log Side Effect';

  @override
  String get noSideEffects => 'No side effects logged yet.';

  @override
  String get sideEffectLogged => 'Side effect logged.';

  @override
  String get logSideEffectTitle => 'Log Side Effect';

  @override
  String get sideEffectDescription => 'Description';

  @override
  String get sideEffectDescriptionHint => 'e.g., Headache, Nausea';

  @override
  String get severityLabel => 'Severity';

  @override
  String get severityScale => '1 (Mild) - 5 (Severe)';

  @override
  String get conditionPregnancy => 'Pregnancy';

  @override
  String get conditionHighBloodPressure => 'High Blood Pressure';

  @override
  String get conditionDiabetes => 'Diabetes';

  @override
  String get conditionHeartDisease => 'Heart Disease';

  @override
  String get conditionKidneyDisease => 'Kidney Disease';

  @override
  String get conditionLiverDisease => 'Liver Disease';

  @override
  String get conditionAsthma => 'Asthma';

  @override
  String get conditionStroke => 'Stroke History';

  @override
  String get conditionSeizureDisorder => 'Seizure Disorder';

  @override
  String get conditionImmuneDeficiency => 'Immune Deficiency';

  @override
  String get conditionUlcer => 'Stomach Ulcer';

  @override
  String get conditionThyroidDisorder => 'Thyroid Disorder';

  @override
  String get healthProfileTitle => 'Health Profile';

  @override
  String get healthProfileDescription =>
      'Select any chronic conditions to enhance safety checks.';

  @override
  String get healthProfileUpdated => 'Health profile updated.';

  @override
  String get safetyAndHealth => 'Safety & Health';

  @override
  String get sideEffects => 'Side Effects';

  @override
  String get healthProfile => 'Health Profile';

  @override
  String get safetyWarningTitle => 'Safety Warning';

  @override
  String get safetyIssuesDetected => 'Issues Detected:';

  @override
  String get safetyProceedQuestion => 'Do you want to proceed?';

  @override
  String get proceedAnyway => 'Proceed Anyway';

  @override
  String get aiSuggestionsNoInfo => 'No information available at this time.';

  @override
  String get settingsProfileSection => 'Profile Section';

  @override
  String get settingsNameLabel => 'Your Name';

  @override
  String get settingsAgeLabel => 'Your Age';

  @override
  String get settingsStockWarningSection => 'Stock Warning Limit';

  @override
  String get settingsStockWarningTitle => 'Stock Warning Limit';

  @override
  String get settingsStockWarningDesc =>
      'Warn when medicine count falls below:';

  @override
  String settingsCriticalMedicinesCount(Object count) {
    return 'Current critical medicines: $count';
  }

  @override
  String get settingsCriticalMedicinesList => 'Critical Medicines List';

  @override
  String get settingsCriticalStockWarning => 'Critical Stock Warning';

  @override
  String settingsMedicinesLeft(Object name, Object count) {
    return '$name — $count left';
  }

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsAppearanceTitle => 'Appearance';

  @override
  String get settingsRefreshReminders => 'Refresh Reminders';

  @override
  String get settingsRefreshRemindersDesc => 'Reschedule all notifications';

  @override
  String get settingsRemindersRefreshed => 'Reminders refreshed ✓';

  @override
  String get mapSearchButton => 'Find Pharmacy';

  @override
  String get mapSearchTooltip => 'Find nearest pharmacies';

  @override
  String get mapSearching => 'Searching pharmacies...';

  @override
  String get mapSearchPrompt => 'Find nearby → Tap Find Pharmacy';

  @override
  String get mapNotFound => 'No pharmacy found';

  @override
  String mapFound(Object count) {
    return 'Found $count pharmacies';
  }

  @override
  String mapError(Object error) {
    return 'Failed to load pharmacies: $error';
  }

  @override
  String get mapAppOpenError => 'Failed to open map application';

  @override
  String get mapPermissionDenied =>
      'Location permission denied. Enable it in settings.';

  @override
  String get mapLocationButton => 'My Location';

  @override
  String get mapRetryButton => 'Retry';

  @override
  String get mapDirectionsButton => 'Directions';

  @override
  String medicineListHeader(Object count) {
    return 'Tracking $count medicines';
  }

  @override
  String get medicineListEmptyTitle => 'No Medicines';

  @override
  String get medicineListEmptyDesc =>
      'Add your first medicine to start tracking.';

  @override
  String get medicineListAddFirst => 'Add First Medicine';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsNotificationsSection => 'Notifications';

  @override
  String get bottomNavMedicine => 'My Medicines';

  @override
  String get bottomNavMap => 'Pharmacy Map';

  @override
  String get bottomNavSettings => 'Settings';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSaved => 'Profile saved ✓';

  @override
  String get takeTodayDose => 'Take Today\'s Dose';

  @override
  String get outOfStock => 'Out of Stock';

  @override
  String get totalQuantityLabel => 'Total Quantity (optional)';

  @override
  String get totalQuantityHint => 'Leave empty to disable stock tracking';

  @override
  String get invalidNumberError => 'Enter a valid number';

  @override
  String get dutyPharmacy => 'Duty Pharmacy';

  @override
  String get apiTimeoutError => 'API timed out. (15s)';

  @override
  String get apiFailureError => 'API returned unsuccessful response.';
}
