import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('tr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine Reminder'**
  String get appTitle;

  /// No description provided for @medicineListTitle.
  ///
  /// In en, this message translates to:
  /// **'My Medicines'**
  String get medicineListTitle;

  /// No description provided for @addMedicineTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Medicine'**
  String get addMedicineTitle;

  /// No description provided for @editMedicineTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Medicine'**
  String get editMedicineTitle;

  /// No description provided for @addMedicineTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add Medicine'**
  String get addMedicineTooltip;

  /// No description provided for @historyTooltip.
  ///
  /// In en, this message translates to:
  /// **'History / Stats'**
  String get historyTooltip;

  /// No description provided for @emptyMedicineList.
  ///
  /// In en, this message translates to:
  /// **'No medicines yet. Use the \"+\" button to add your first reminder.'**
  String get emptyMedicineList;

  /// No description provided for @deleteMedicineTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Medicine'**
  String get deleteMedicineTitle;

  /// No description provided for @deleteMedicineMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed. All reminders will be cancelled.'**
  String deleteMedicineMessage(Object name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @deletedMedicineMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted.'**
  String deletedMedicineMessage(Object name);

  /// No description provided for @startDatePickerHelp.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDatePickerHelp;

  /// No description provided for @endDatePickerHelp.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDatePickerHelp;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @timePickerHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick Time'**
  String get timePickerHelp;

  /// No description provided for @errorEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'End date cannot be earlier than the start date.'**
  String get errorEndBeforeStart;

  /// No description provided for @errorNoTimes.
  ///
  /// In en, this message translates to:
  /// **'Add at least one reminder time.'**
  String get errorNoTimes;

  /// No description provided for @errorNoDays.
  ///
  /// In en, this message translates to:
  /// **'Select at least one weekday.'**
  String get errorNoDays;

  /// No description provided for @medicineNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Medicine name'**
  String get medicineNameLabel;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @doseLabel.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get doseLabel;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesLabel;

  /// No description provided for @startLabel.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startLabel;

  /// No description provided for @endLabel.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endLabel;

  /// No description provided for @reminderTimes.
  ///
  /// In en, this message translates to:
  /// **'Reminder Times'**
  String get reminderTimes;

  /// No description provided for @editTime.
  ///
  /// In en, this message translates to:
  /// **'Edit time'**
  String get editTime;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @addTime.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get addTime;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @weekdaysPreset.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get weekdaysPreset;

  /// No description provided for @weekendPreset.
  ///
  /// In en, this message translates to:
  /// **'Weekend'**
  String get weekendPreset;

  /// No description provided for @allDaysPreset.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allDaysPreset;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History / Stats'**
  String get historyTitle;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get last7Days;

  /// No description provided for @statsTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get statsTaken;

  /// No description provided for @statsMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get statsMissed;

  /// No description provided for @statsSnoozed.
  ///
  /// In en, this message translates to:
  /// **'Snoozed'**
  String get statsSnoozed;

  /// No description provided for @noLogs.
  ///
  /// In en, this message translates to:
  /// **'No entries yet.'**
  String get noLogs;

  /// No description provided for @plannedAt.
  ///
  /// In en, this message translates to:
  /// **'Scheduled: {time}'**
  String plannedAt(Object time);

  /// No description provided for @takenAt.
  ///
  /// In en, this message translates to:
  /// **'Taken: {time}'**
  String takenAt(Object time);

  /// No description provided for @statusTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get statusTaken;

  /// No description provided for @statusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get statusMissed;

  /// No description provided for @statusSnoozed.
  ///
  /// In en, this message translates to:
  /// **'Snoozed'**
  String get statusSnoozed;

  /// No description provided for @permissionRationale.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications so we can remind you about your medicines.'**
  String get permissionRationale;

  /// No description provided for @notificationsGranted.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled.'**
  String get notificationsGranted;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are disabled. Enable them from settings.'**
  String get notificationsDenied;

  /// No description provided for @notificationActionTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get notificationActionTaken;

  /// No description provided for @notificationActionSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get notificationActionSnooze;

  /// No description provided for @notificationActionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get notificationActionSkip;

  /// No description provided for @languageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get languageTooltip;

  /// No description provided for @themeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle theme'**
  String get themeTooltip;

  /// No description provided for @languageSystemOption.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemOption;

  /// No description provided for @languageTurkishOption.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get languageTurkishOption;

  /// No description provided for @languageEnglishOption.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglishOption;

  /// No description provided for @weekdayShortMonday.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayShortMonday;

  /// No description provided for @weekdayShortTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayShortTuesday;

  /// No description provided for @weekdayShortWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayShortWednesday;

  /// No description provided for @weekdayShortThursday.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayShortThursday;

  /// No description provided for @weekdayShortFriday.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayShortFriday;

  /// No description provided for @weekdayShortSaturday.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdayShortSaturday;

  /// No description provided for @weekdayShortSunday.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdayShortSunday;

  /// No description provided for @aiSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI suggestions'**
  String get aiSuggestionsTitle;

  /// No description provided for @aiSuggestionsPreview.
  ///
  /// In en, this message translates to:
  /// **'Review two-sentence placeholders until your AI API key is connected.'**
  String get aiSuggestionsPreview;

  /// No description provided for @aiSuggestionsEmptyState.
  ///
  /// In en, this message translates to:
  /// **'Add medications to unlock two-sentence AI briefings per drug.'**
  String get aiSuggestionsEmptyState;

  /// No description provided for @aiSuggestionsViewButton.
  ///
  /// In en, this message translates to:
  /// **'Open AI briefings'**
  String get aiSuggestionsViewButton;

  /// No description provided for @aiSuggestionsConnectCta.
  ///
  /// In en, this message translates to:
  /// **'Connect your AI API to fill these two lines with leaflet insights.'**
  String get aiSuggestionsConnectCta;

  /// No description provided for @aiSuggestionsError.
  ///
  /// In en, this message translates to:
  /// **'We could not reach the AI service. Try again in a moment.'**
  String get aiSuggestionsError;

  /// No description provided for @aiSuggestionsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get aiSuggestionsRetry;

  /// No description provided for @timingBucketMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get timingBucketMorning;

  /// No description provided for @timingBucketMidday.
  ///
  /// In en, this message translates to:
  /// **'Midday'**
  String get timingBucketMidday;

  /// No description provided for @timingBucketEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get timingBucketEvening;

  /// No description provided for @timingBucketLateNight.
  ///
  /// In en, this message translates to:
  /// **'Late night'**
  String get timingBucketLateNight;

  /// No description provided for @overviewAdherenceLabel.
  ///
  /// In en, this message translates to:
  /// **'adherence'**
  String get overviewAdherenceLabel;

  /// No description provided for @overviewTherapySnapshot.
  ///
  /// In en, this message translates to:
  /// **'Therapy snapshot'**
  String get overviewTherapySnapshot;

  /// No description provided for @overviewMomentumMessage.
  ///
  /// In en, this message translates to:
  /// **'Keep riding the momentum. Streak {current} days \\u2022 Best {best} days'**
  String overviewMomentumMessage(Object current, Object best);

  /// No description provided for @historyKpiAdherenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Adherence rate'**
  String get historyKpiAdherenceLabel;

  /// No description provided for @historyKpiAdherenceTrendSteady.
  ///
  /// In en, this message translates to:
  /// **'+ steady'**
  String get historyKpiAdherenceTrendSteady;

  /// No description provided for @historyKpiAdherenceTrendImprove.
  ///
  /// In en, this message translates to:
  /// **'+ needs focus'**
  String get historyKpiAdherenceTrendImprove;

  /// No description provided for @historyKpiStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Active streak'**
  String get historyKpiStreakLabel;

  /// No description provided for @historyKpiStreakStart.
  ///
  /// In en, this message translates to:
  /// **'start today'**
  String get historyKpiStreakStart;

  /// No description provided for @historyKpiStreakBest.
  ///
  /// In en, this message translates to:
  /// **'best {days} days'**
  String historyKpiStreakBest(Object days);

  /// No description provided for @historyKpiOnTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'On-time doses'**
  String get historyKpiOnTimeLabel;

  /// No description provided for @historyKpiOnTimeUpToDate.
  ///
  /// In en, this message translates to:
  /// **'up to date'**
  String get historyKpiOnTimeUpToDate;

  /// No description provided for @historyKpiOnTimePending.
  ///
  /// In en, this message translates to:
  /// **'{doses} pending doses'**
  String historyKpiOnTimePending(Object doses);

  /// No description provided for @historyTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly adherence trend'**
  String get historyTrendTitle;

  /// No description provided for @historyTrendEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tracking will appear here after a few days of logs.'**
  String get historyTrendEmpty;

  /// No description provided for @historyTimingTitle.
  ///
  /// In en, this message translates to:
  /// **'Timing patterns'**
  String get historyTimingTitle;

  /// No description provided for @historyTimingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Once reminders are logged we will spotlight the busiest parts of your day.'**
  String get historyTimingEmpty;

  /// No description provided for @historyInsightsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Insights will unlock once tracking data is available.'**
  String get historyInsightsEmpty;

  /// No description provided for @historyInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Interactive insights'**
  String get historyInsightsTitle;

  /// No description provided for @historyTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent timeline'**
  String get historyTimelineTitle;

  /// No description provided for @historyInsightConsistencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get historyInsightConsistencyTitle;

  /// No description provided for @historyInsightConsistencyHigh.
  ///
  /// In en, this message translates to:
  /// **'Rock solid! {day} led the week—copy that routine elsewhere.'**
  String historyInsightConsistencyHigh(Object day);

  /// No description provided for @historyInsightConsistencyLow.
  ///
  /// In en, this message translates to:
  /// **'Small tweaks boost adherence. Anchor reminders to a daily habit to lift it above {percentage}%.'**
  String historyInsightConsistencyLow(Object percentage);

  /// No description provided for @historyInsightTimingTitle.
  ///
  /// In en, this message translates to:
  /// **'Timing focus'**
  String get historyInsightTimingTitle;

  /// No description provided for @historyInsightTimingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Once we learn your rhythm, we will highlight the calmest window.'**
  String get historyInsightTimingEmpty;

  /// No description provided for @historyInsightTimingTip.
  ///
  /// In en, this message translates to:
  /// **'{window} hosts the bulk of doses—use that energy to stack new meds nearby.'**
  String historyInsightTimingTip(Object window);

  /// No description provided for @historyInsightSnoozeTitle.
  ///
  /// In en, this message translates to:
  /// **'Snooze watch'**
  String get historyInsightSnoozeTitle;

  /// No description provided for @historyInsightSnoozeLow.
  ///
  /// In en, this message translates to:
  /// **'Snoozes stay low. Keep leveraging reminders before they ring.'**
  String get historyInsightSnoozeLow;

  /// No description provided for @historyInsightSnoozeHigh.
  ///
  /// In en, this message translates to:
  /// **'Snoozes are creeping up—consider nudging reminders earlier or pairing them with alarms.'**
  String get historyInsightSnoozeHigh;

  /// No description provided for @historyInsightOpportunityTitle.
  ///
  /// In en, this message translates to:
  /// **'Opportunity'**
  String get historyInsightOpportunityTitle;

  /// No description provided for @historyInsightOpportunityTip.
  ///
  /// In en, this message translates to:
  /// **'Lowest momentum hit on {day}. Plan a gentle nudge or caregiver check-in there.'**
  String historyInsightOpportunityTip(Object day);

  /// No description provided for @sideEffectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Side Effects'**
  String get sideEffectsTitle;

  /// No description provided for @logNewSideEffect.
  ///
  /// In en, this message translates to:
  /// **'Log Side Effect'**
  String get logNewSideEffect;

  /// No description provided for @noSideEffects.
  ///
  /// In en, this message translates to:
  /// **'No side effects logged yet.'**
  String get noSideEffects;

  /// No description provided for @sideEffectLogged.
  ///
  /// In en, this message translates to:
  /// **'Side effect logged.'**
  String get sideEffectLogged;

  /// No description provided for @logSideEffectTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Side Effect'**
  String get logSideEffectTitle;

  /// No description provided for @sideEffectDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get sideEffectDescription;

  /// No description provided for @sideEffectDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Headache, Nausea'**
  String get sideEffectDescriptionHint;

  /// No description provided for @severityLabel.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get severityLabel;

  /// No description provided for @severityScale.
  ///
  /// In en, this message translates to:
  /// **'1 (Mild) - 5 (Severe)'**
  String get severityScale;

  /// No description provided for @conditionPregnancy.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy'**
  String get conditionPregnancy;

  /// No description provided for @conditionHighBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'High Blood Pressure'**
  String get conditionHighBloodPressure;

  /// No description provided for @conditionDiabetes.
  ///
  /// In en, this message translates to:
  /// **'Diabetes'**
  String get conditionDiabetes;

  /// No description provided for @conditionHeartDisease.
  ///
  /// In en, this message translates to:
  /// **'Heart Disease'**
  String get conditionHeartDisease;

  /// No description provided for @conditionKidneyDisease.
  ///
  /// In en, this message translates to:
  /// **'Kidney Disease'**
  String get conditionKidneyDisease;

  /// No description provided for @conditionLiverDisease.
  ///
  /// In en, this message translates to:
  /// **'Liver Disease'**
  String get conditionLiverDisease;

  /// No description provided for @conditionAsthma.
  ///
  /// In en, this message translates to:
  /// **'Asthma'**
  String get conditionAsthma;

  /// No description provided for @conditionStroke.
  ///
  /// In en, this message translates to:
  /// **'Stroke History'**
  String get conditionStroke;

  /// No description provided for @conditionSeizureDisorder.
  ///
  /// In en, this message translates to:
  /// **'Seizure Disorder'**
  String get conditionSeizureDisorder;

  /// No description provided for @conditionImmuneDeficiency.
  ///
  /// In en, this message translates to:
  /// **'Immune Deficiency'**
  String get conditionImmuneDeficiency;

  /// No description provided for @conditionUlcer.
  ///
  /// In en, this message translates to:
  /// **'Stomach Ulcer'**
  String get conditionUlcer;

  /// No description provided for @conditionThyroidDisorder.
  ///
  /// In en, this message translates to:
  /// **'Thyroid Disorder'**
  String get conditionThyroidDisorder;

  /// No description provided for @healthProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Profile'**
  String get healthProfileTitle;

  /// No description provided for @healthProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'Select any chronic conditions to enhance safety checks.'**
  String get healthProfileDescription;

  /// No description provided for @healthProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Health profile updated.'**
  String get healthProfileUpdated;

  /// No description provided for @safetyAndHealth.
  ///
  /// In en, this message translates to:
  /// **'Safety & Health'**
  String get safetyAndHealth;

  /// No description provided for @sideEffects.
  ///
  /// In en, this message translates to:
  /// **'Side Effects'**
  String get sideEffects;

  /// No description provided for @healthProfile.
  ///
  /// In en, this message translates to:
  /// **'Health Profile'**
  String get healthProfile;

  /// No description provided for @safetyWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Warning'**
  String get safetyWarningTitle;

  /// No description provided for @safetyIssuesDetected.
  ///
  /// In en, this message translates to:
  /// **'Issues Detected:'**
  String get safetyIssuesDetected;

  /// No description provided for @safetyProceedQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you want to proceed?'**
  String get safetyProceedQuestion;

  /// No description provided for @proceedAnyway.
  ///
  /// In en, this message translates to:
  /// **'Proceed Anyway'**
  String get proceedAnyway;

  /// No description provided for @aiSuggestionsNoInfo.
  ///
  /// In en, this message translates to:
  /// **'No information available at this time.'**
  String get aiSuggestionsNoInfo;

  /// No description provided for @settingsProfileSection.
  ///
  /// In en, this message translates to:
  /// **'Profile Section'**
  String get settingsProfileSection;

  /// No description provided for @settingsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get settingsNameLabel;

  /// No description provided for @settingsAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Age'**
  String get settingsAgeLabel;

  /// No description provided for @settingsStockWarningSection.
  ///
  /// In en, this message translates to:
  /// **'Stock Warning Limit'**
  String get settingsStockWarningSection;

  /// No description provided for @settingsStockWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock Warning Limit'**
  String get settingsStockWarningTitle;

  /// No description provided for @settingsStockWarningDesc.
  ///
  /// In en, this message translates to:
  /// **'Warn when medicine count falls below:'**
  String get settingsStockWarningDesc;

  /// No description provided for @settingsCriticalMedicinesCount.
  ///
  /// In en, this message translates to:
  /// **'Current critical medicines: {count}'**
  String settingsCriticalMedicinesCount(Object count);

  /// No description provided for @settingsCriticalMedicinesList.
  ///
  /// In en, this message translates to:
  /// **'Critical Medicines List'**
  String get settingsCriticalMedicinesList;

  /// No description provided for @settingsCriticalStockWarning.
  ///
  /// In en, this message translates to:
  /// **'Critical Stock Warning'**
  String get settingsCriticalStockWarning;

  /// No description provided for @settingsMedicinesLeft.
  ///
  /// In en, this message translates to:
  /// **'{name} — {count} left'**
  String settingsMedicinesLeft(Object name, Object count);

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsRefreshReminders.
  ///
  /// In en, this message translates to:
  /// **'Refresh Reminders'**
  String get settingsRefreshReminders;

  /// No description provided for @settingsRefreshRemindersDesc.
  ///
  /// In en, this message translates to:
  /// **'Reschedule all notifications'**
  String get settingsRefreshRemindersDesc;

  /// No description provided for @settingsRemindersRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Reminders refreshed ✓'**
  String get settingsRemindersRefreshed;

  /// No description provided for @mapSearchButton.
  ///
  /// In en, this message translates to:
  /// **'Find Pharmacy'**
  String get mapSearchButton;

  /// No description provided for @mapSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Find nearest pharmacies'**
  String get mapSearchTooltip;

  /// No description provided for @mapSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching pharmacies...'**
  String get mapSearching;

  /// No description provided for @mapSearchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Find nearby → Tap Find Pharmacy'**
  String get mapSearchPrompt;

  /// No description provided for @mapNotFound.
  ///
  /// In en, this message translates to:
  /// **'No pharmacy found'**
  String get mapNotFound;

  /// No description provided for @mapFound.
  ///
  /// In en, this message translates to:
  /// **'Found {count} pharmacies'**
  String mapFound(Object count);

  /// No description provided for @mapError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load pharmacies: {error}'**
  String mapError(Object error);

  /// No description provided for @mapAppOpenError.
  ///
  /// In en, this message translates to:
  /// **'Failed to open map application'**
  String get mapAppOpenError;

  /// No description provided for @mapPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied. Enable it in settings.'**
  String get mapPermissionDenied;

  /// No description provided for @mapLocationButton.
  ///
  /// In en, this message translates to:
  /// **'My Location'**
  String get mapLocationButton;

  /// No description provided for @mapRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get mapRetryButton;

  /// No description provided for @mapDirectionsButton.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get mapDirectionsButton;

  /// No description provided for @medicineListHeader.
  ///
  /// In en, this message translates to:
  /// **'Tracking {count} medicines'**
  String medicineListHeader(Object count);

  /// No description provided for @medicineListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Medicines'**
  String get medicineListEmptyTitle;

  /// No description provided for @medicineListEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Add your first medicine to start tracking.'**
  String get medicineListEmptyDesc;

  /// No description provided for @medicineListAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add First Medicine'**
  String get medicineListAddFirst;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsNotificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotificationsSection;

  /// No description provided for @bottomNavMedicine.
  ///
  /// In en, this message translates to:
  /// **'My Medicines'**
  String get bottomNavMedicine;

  /// No description provided for @bottomNavMap.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy Map'**
  String get bottomNavMap;

  /// No description provided for @bottomNavSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get bottomNavSettings;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved ✓'**
  String get profileSaved;

  /// No description provided for @takeTodayDose.
  ///
  /// In en, this message translates to:
  /// **'Take Today\'s Dose'**
  String get takeTodayDose;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get outOfStock;

  /// No description provided for @totalQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Quantity (optional)'**
  String get totalQuantityLabel;

  /// No description provided for @totalQuantityHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to disable stock tracking'**
  String get totalQuantityHint;

  /// No description provided for @invalidNumberError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get invalidNumberError;

  /// No description provided for @dutyPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Duty Pharmacy'**
  String get dutyPharmacy;

  /// No description provided for @apiTimeoutError.
  ///
  /// In en, this message translates to:
  /// **'API timed out. (15s)'**
  String get apiTimeoutError;

  /// No description provided for @apiFailureError.
  ///
  /// In en, this message translates to:
  /// **'API returned unsuccessful response.'**
  String get apiFailureError;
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
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
