import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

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
    Locale('ta'),
  ];

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @remarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get remarks;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @yourChild.
  ///
  /// In en, this message translates to:
  /// **'your child'**
  String get yourChild;

  /// No description provided for @updatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String updatedAt(String time);

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline: showing saved data'**
  String get offlineBanner;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Pull to retry.'**
  String get errorGeneric;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorOffline;

  /// No description provided for @errorSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get errorSignedOut;

  /// No description provided for @errorNotLinked.
  ///
  /// In en, this message translates to:
  /// **'This student is not linked to your mobile number.'**
  String get errorNotLinked;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errorNotFound;

  /// No description provided for @errorTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get errorTooMany;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This version of the app is no longer supported. Please update to continue.'**
  String get updateRequiredMessage;

  /// No description provided for @openPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Open Play Store'**
  String get openPlayStore;

  /// No description provided for @openAppStore.
  ///
  /// In en, this message translates to:
  /// **'Open App Store'**
  String get openAppStore;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Back shortly'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceMessage.
  ///
  /// In en, this message translates to:
  /// **'The app is under maintenance. Please try again in a few minutes.'**
  String get maintenanceMessage;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version of the app is available.'**
  String get updateAvailable;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the mobile number and password the academy gave you.'**
  String get loginSubtitle;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Attendance, tests, fees and Reached Home for your children, in one place.'**
  String get loginTagline;

  /// No description provided for @loginSecureNote.
  ///
  /// In en, this message translates to:
  /// **'Private to your family. Only you can see your children\'s details.'**
  String get loginSecureNote;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @mobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10 digit mobile number.'**
  String get mobileInvalid;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @otpComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Sign-in with a code is coming soon.'**
  String get otpComingSoon;

  /// No description provided for @tryAgainIn.
  ///
  /// In en, this message translates to:
  /// **'Try again in {seconds}s'**
  String tryAgainIn(int seconds);

  /// No description provided for @callAcademy.
  ///
  /// In en, this message translates to:
  /// **'Call the academy'**
  String get callAcademy;

  /// No description provided for @setYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Set your password'**
  String get setYourPassword;

  /// No description provided for @mustChangePasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'For your security, please replace the password the academy gave you with one only you know.'**
  String get mustChangePasswordMessage;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmPassword;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters. Use letters and numbers.'**
  String get passwordHint;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match.'**
  String get passwordMismatch;

  /// No description provided for @passwordSameAsOld.
  ///
  /// In en, this message translates to:
  /// **'New password must be different from the current one.'**
  String get passwordSameAsOld;

  /// No description provided for @savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get savePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get passwordChanged;

  /// No description provided for @passwordChangedOthers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Password changed. 1 other phone was signed out.} other{Password changed. {count} other phones were signed out.}}'**
  String passwordChangedOthers(int count);

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabAcademics.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get tabAcademics;

  /// No description provided for @tabFees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get tabFees;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @noChildren.
  ///
  /// In en, this message translates to:
  /// **'No students are linked to this number. Please contact the academy.'**
  String get noChildren;

  /// No description provided for @childChipSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}, {standard}'**
  String childChipSemantics(String name, String standard);

  /// No description provided for @childHeaderSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}, {classLine}'**
  String childHeaderSemantics(String name, String classLine);

  /// No description provided for @setHomeBanner.
  ///
  /// In en, this message translates to:
  /// **'Set your home location so Reached Home can confirm {name} is home'**
  String setHomeBanner(String name);

  /// No description provided for @mistakesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 mistake this month: see details} other{{count} mistakes this month: see details}}'**
  String mistakesThisMonth(int count);

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performance;

  /// No description provided for @tests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get tests;

  /// No description provided for @test.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get test;

  /// No description provided for @behaviour.
  ///
  /// In en, this message translates to:
  /// **'Behaviour'**
  String get behaviour;

  /// No description provided for @discipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get discipline;

  /// No description provided for @study.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get study;

  /// No description provided for @feesDueNow.
  ///
  /// In en, this message translates to:
  /// **'Fees due now'**
  String get feesDueNow;

  /// No description provided for @allPaid.
  ///
  /// In en, this message translates to:
  /// **'All paid'**
  String get allPaid;

  /// No description provided for @monthsOverdue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month overdue} other{{count} months overdue}}'**
  String monthsOverdue(int count);

  /// No description provided for @nextDueLine.
  ///
  /// In en, this message translates to:
  /// **'Next: {label} · {amount}'**
  String nextDueLine(String label, String amount);

  /// No description provided for @latestTest.
  ///
  /// In en, this message translates to:
  /// **'Latest test'**
  String get latestTest;

  /// No description provided for @latestTestSubject.
  ///
  /// In en, this message translates to:
  /// **'Latest test · {subject}'**
  String latestTestSubject(String subject);

  /// No description provided for @noTestsYet.
  ///
  /// In en, this message translates to:
  /// **'No tests yet'**
  String get noTestsYet;

  /// No description provided for @daysPresentOf.
  ///
  /// In en, this message translates to:
  /// **'{present} of {total} days'**
  String daysPresentOf(int present, int total);

  /// No description provided for @feesDue.
  ///
  /// In en, this message translates to:
  /// **'Fees due'**
  String get feesDue;

  /// No description provided for @monthsOverdueNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month overdue.} other{{count} months overdue.}}'**
  String monthsOverdueNote(int count);

  /// No description provided for @nextDueOn.
  ///
  /// In en, this message translates to:
  /// **'{amount} next due on {date}.'**
  String nextDueOn(String amount, String date);

  /// No description provided for @statusToday.
  ///
  /// In en, this message translates to:
  /// **'{status} today.'**
  String statusToday(String status);

  /// No description provided for @daysOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{present} of {total} days.'**
  String daysOfTotal(int present, int total);

  /// No description provided for @subjectTest.
  ///
  /// In en, this message translates to:
  /// **'{subject} test'**
  String subjectTest(String subject);

  /// No description provided for @remarksFromTeachers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Good days this month. No remarks.} =1{Good days this month. 1 remark from teachers.} other{Good days this month. {count} remarks from teachers.}}'**
  String remarksFromTeachers(int count);

  /// No description provided for @disciplineNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Mistake this month. Open to see what happened.} other{Mistakes this month. Open to see what happened.}}'**
  String disciplineNote(int count);

  /// No description provided for @goodDaysRemarks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{good days · no remarks} =1{good days · 1 remark} other{good days · {count} remarks}}'**
  String goodDaysRemarks(int count);

  /// No description provided for @resultFullMark.
  ///
  /// In en, this message translates to:
  /// **'Full mark'**
  String get resultFullMark;

  /// No description provided for @resultPass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get resultPass;

  /// No description provided for @resultFail.
  ///
  /// In en, this message translates to:
  /// **'Fail'**
  String get resultFail;

  /// No description provided for @resultNotTaken.
  ///
  /// In en, this message translates to:
  /// **'Not taken'**
  String get resultNotTaken;

  /// No description provided for @statusPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get statusPresent;

  /// No description provided for @statusAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get statusAbsent;

  /// No description provided for @statusLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get statusLate;

  /// No description provided for @statusEarlyOut.
  ///
  /// In en, this message translates to:
  /// **'Early out'**
  String get statusEarlyOut;

  /// No description provided for @statusHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get statusHoliday;

  /// No description provided for @statusDiscontinued.
  ///
  /// In en, this message translates to:
  /// **'Discontinued'**
  String get statusDiscontinued;

  /// No description provided for @reachedHomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reached Home'**
  String get reachedHomeLabel;

  /// No description provided for @reachedHomeButton.
  ///
  /// In en, this message translates to:
  /// **'Reached Home'**
  String get reachedHomeButton;

  /// No description provided for @hasReachedHome.
  ///
  /// In en, this message translates to:
  /// **'Has {name} reached home?'**
  String hasReachedHome(String name);

  /// No description provided for @tuitionEndedAt.
  ///
  /// In en, this message translates to:
  /// **'Tuition ended at {time}'**
  String tuitionEndedAt(String time);

  /// No description provided for @earlyOutAt.
  ///
  /// In en, this message translates to:
  /// **'Left early at {time}'**
  String earlyOutAt(String time);

  /// No description provided for @pastUsualTime.
  ///
  /// In en, this message translates to:
  /// **'It\'s past the usual time'**
  String get pastUsualTime;

  /// No description provided for @reachedHomeNotYet.
  ///
  /// In en, this message translates to:
  /// **'You can confirm once {name}\'s class is over.'**
  String reachedHomeNotYet(String name);

  /// No description provided for @opensInMinutes.
  ///
  /// In en, this message translates to:
  /// **'Opens in {minutes} min'**
  String opensInMinutes(int minutes);

  /// No description provided for @opensInHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'Opens in {hours} h {minutes} min'**
  String opensInHoursMinutes(int hours, int minutes);

  /// No description provided for @opensInLessThanMinute.
  ///
  /// In en, this message translates to:
  /// **'Opens in less than a minute'**
  String get opensInLessThanMinute;

  /// No description provided for @reachedHomeAt.
  ///
  /// In en, this message translates to:
  /// **'Reached home at {time}'**
  String reachedHomeAt(String time);

  /// No description provided for @reachedHomeNothingToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing to confirm today.'**
  String get reachedHomeNothingToday;

  /// No description provided for @confirmedSnack.
  ///
  /// In en, this message translates to:
  /// **'Thank you. The academy knows {name} is home.'**
  String confirmedSnack(String name);

  /// No description provided for @couldNotConfirm.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm'**
  String get couldNotConfirm;

  /// No description provided for @locAtHome.
  ///
  /// In en, this message translates to:
  /// **'At home'**
  String get locAtHome;

  /// No description provided for @locAway.
  ///
  /// In en, this message translates to:
  /// **'Away from home'**
  String get locAway;

  /// No description provided for @locNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone location'**
  String get locNoPhone;

  /// No description provided for @locHomeNotSet.
  ///
  /// In en, this message translates to:
  /// **'Home not set'**
  String get locHomeNotSet;

  /// No description provided for @reachedHomeHistory.
  ///
  /// In en, this message translates to:
  /// **'Reached Home history'**
  String get reachedHomeHistory;

  /// No description provided for @historyFor.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Reached Home'**
  String historyFor(String name);

  /// No description provided for @daysConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Days confirmed'**
  String get daysConfirmed;

  /// No description provided for @averageTimeToHome.
  ///
  /// In en, this message translates to:
  /// **'Average time to get home'**
  String get averageTimeToHome;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @noConfirmationsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No Reached Home confirmations this month.'**
  String get noConfirmationsThisMonth;

  /// No description provided for @classEndedAt.
  ///
  /// In en, this message translates to:
  /// **'Class ended {time}'**
  String classEndedAt(String time);

  /// No description provided for @minutesAfterClass.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =0{right after class} =1{1 min after class} other{{minutes} min after class}}'**
  String minutesAfterClass(int minutes);

  /// No description provided for @byRelation.
  ///
  /// In en, this message translates to:
  /// **'by {relation}'**
  String byRelation(String relation);

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Has {name} reached home?'**
  String reminderTitle(String name);

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to confirm.'**
  String get reminderBody;

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Reached Home reminders'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'An evening reminder to confirm your child reached home after tuition.'**
  String get reminderChannelDescription;

  /// No description provided for @notifExplainerTitle.
  ///
  /// In en, this message translates to:
  /// **'Evening reminder'**
  String get notifExplainerTitle;

  /// No description provided for @notifExplainerBody.
  ///
  /// In en, this message translates to:
  /// **'We can remind you each evening, after tuition ends, to tap Reached Home. Nothing else is sent.'**
  String get notifExplainerBody;

  /// No description provided for @turnOnReminders.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders'**
  String get turnOnReminders;

  /// No description provided for @locationExplainerTitle.
  ///
  /// In en, this message translates to:
  /// **'Use your location'**
  String get locationExplainerTitle;

  /// No description provided for @locationExplainerReachedHome.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s location is checked once, right now, against the home location saved for your child. It is never tracked in the background.'**
  String get locationExplainerReachedHome;

  /// No description provided for @locationExplainerHome.
  ///
  /// In en, this message translates to:
  /// **'We use your phone\'s location once, right now, to save where your house is.'**
  String get locationExplainerHome;

  /// No description provided for @confirmWithoutLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm without location'**
  String get confirmWithoutLocation;

  /// No description provided for @locationNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Location needed'**
  String get locationNeededTitle;

  /// No description provided for @locationNeededBody.
  ///
  /// In en, this message translates to:
  /// **'The academy asks for your phone\'s location to confirm Reached Home. Allow location for this app in Settings.'**
  String get locationNeededBody;

  /// No description provided for @locationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this phone. Turn it on and try again.'**
  String get locationServiceOff;

  /// No description provided for @locationDeniedDrag.
  ///
  /// In en, this message translates to:
  /// **'Location permission is off. Allow location for this app in Settings.'**
  String get locationDeniedDrag;

  /// No description provided for @locationTimeout.
  ///
  /// In en, this message translates to:
  /// **'Could not get your location. Move near a window and try again.'**
  String get locationTimeout;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @homeLocation.
  ///
  /// In en, this message translates to:
  /// **'Home location'**
  String get homeLocation;

  /// No description provided for @homeLocationFor.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s home'**
  String homeLocationFor(String name);

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyLocation;

  /// No description provided for @placePinHint.
  ///
  /// In en, this message translates to:
  /// **'Stand inside your house and tap \"Use my current location\". Reached Home is only accepted near this point.'**
  String get placePinHint;

  /// No description provided for @locationNotAccurate.
  ///
  /// In en, this message translates to:
  /// **'Location not accurate enough. Move near a window and try again.'**
  String get locationNotAccurate;

  /// No description provided for @accuracyMetres.
  ///
  /// In en, this message translates to:
  /// **'Accurate to about {metres} m'**
  String accuracyMetres(int metres);

  /// No description provided for @addressOnFile.
  ///
  /// In en, this message translates to:
  /// **'Address on file'**
  String get addressOnFile;

  /// No description provided for @alsoUseFor.
  ///
  /// In en, this message translates to:
  /// **'Also use this home for {name}'**
  String alsoUseFor(String name);

  /// No description provided for @saveHome.
  ///
  /// In en, this message translates to:
  /// **'Save home location'**
  String get saveHome;

  /// No description provided for @homeSaved.
  ///
  /// In en, this message translates to:
  /// **'Home location saved.'**
  String get homeSaved;

  /// No description provided for @savedHome.
  ///
  /// In en, this message translates to:
  /// **'Saved home location'**
  String get savedHome;

  /// No description provided for @homeNotSetYet.
  ///
  /// In en, this message translates to:
  /// **'Not set yet'**
  String get homeNotSetYet;

  /// No description provided for @newHomeReading.
  ///
  /// In en, this message translates to:
  /// **'Your current location'**
  String get newHomeReading;

  /// No description provided for @homeNotMappedTitle.
  ///
  /// In en, this message translates to:
  /// **'Home location not set'**
  String get homeNotMappedTitle;

  /// No description provided for @homeNotMappedBody.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s home location is not saved yet. Set it while you are at home, then tap Reached Home.'**
  String homeNotMappedBody(String name);

  /// No description provided for @setHomeNow.
  ///
  /// In en, this message translates to:
  /// **'Set home location'**
  String get setHomeNow;

  /// No description provided for @awayFromHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Not at home yet'**
  String get awayFromHomeTitle;

  /// No description provided for @awayFromHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone is {distance} from {name}\'s saved home location. Tap Reached Home once you are home.'**
  String awayFromHomeBody(String distance, String name);

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @chooseMonth.
  ///
  /// In en, this message translates to:
  /// **'Month: {month}. Tap to choose another.'**
  String chooseMonth(String month);

  /// No description provided for @noAttendanceThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No attendance marked this month yet.'**
  String get noAttendanceThisMonth;

  /// No description provided for @attendancePercentSemantics.
  ///
  /// In en, this message translates to:
  /// **'Attendance {percent}'**
  String attendancePercentSemantics(String percent);

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'current streak'**
  String get currentStreak;

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'best streak'**
  String get bestStreak;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @earlyOuts.
  ///
  /// In en, this message translates to:
  /// **'Early outs'**
  String get earlyOuts;

  /// No description provided for @earlyOutTime.
  ///
  /// In en, this message translates to:
  /// **'Early out time'**
  String get earlyOutTime;

  /// No description provided for @attendanceTrend.
  ///
  /// In en, this message translates to:
  /// **'Last few months'**
  String get attendanceTrend;

  /// No description provided for @trendSemantics.
  ///
  /// In en, this message translates to:
  /// **'Attendance by month: {summary}'**
  String trendSemantics(String summary);

  /// No description provided for @overallScore.
  ///
  /// In en, this message translates to:
  /// **'Overall score'**
  String get overallScore;

  /// No description provided for @overallScoreHint.
  ///
  /// In en, this message translates to:
  /// **'Study, class work and home work this month'**
  String get overallScoreHint;

  /// No description provided for @noPerformanceThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No class work recorded this month yet.'**
  String get noPerformanceThisMonth;

  /// No description provided for @dayByDay.
  ///
  /// In en, this message translates to:
  /// **'Day by day'**
  String get dayByDay;

  /// No description provided for @noTestsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No tests this month yet.'**
  String get noTestsThisMonth;

  /// No description provided for @testsTaken.
  ///
  /// In en, this message translates to:
  /// **'Tests taken'**
  String get testsTaken;

  /// No description provided for @passRate.
  ///
  /// In en, this message translates to:
  /// **'Pass rate'**
  String get passRate;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @fullMarks.
  ///
  /// In en, this message translates to:
  /// **'Full marks'**
  String get fullMarks;

  /// No description provided for @bySubject.
  ///
  /// In en, this message translates to:
  /// **'By subject'**
  String get bySubject;

  /// No description provided for @testsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 test} other{{count} tests}}'**
  String testsCount(int count);

  /// No description provided for @failedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String failedCount(int count);

  /// No description provided for @testDetails.
  ///
  /// In en, this message translates to:
  /// **'Test details'**
  String get testDetails;

  /// No description provided for @passMarks.
  ///
  /// In en, this message translates to:
  /// **'Pass marks'**
  String get passMarks;

  /// No description provided for @lessonsCovered.
  ///
  /// In en, this message translates to:
  /// **'Lessons covered'**
  String get lessonsCovered;

  /// No description provided for @goodDays.
  ///
  /// In en, this message translates to:
  /// **'Good days'**
  String get goodDays;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @disciplineRemark.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get disciplineRemark;

  /// No description provided for @critical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get critical;

  /// No description provided for @mostCommonRemarks.
  ///
  /// In en, this message translates to:
  /// **'Most common remarks'**
  String get mostCommonRemarks;

  /// No description provided for @noBehaviourRemarks.
  ///
  /// In en, this message translates to:
  /// **'No behaviour remarks this month 🎉'**
  String get noBehaviourRemarks;

  /// No description provided for @noBehaviourGraded.
  ///
  /// In en, this message translates to:
  /// **'No behaviour recorded this month yet.'**
  String get noBehaviourGraded;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @pastMonths.
  ///
  /// In en, this message translates to:
  /// **'Past months'**
  String get pastMonths;

  /// No description provided for @mistakesLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{mistake} other{mistakes}}'**
  String mistakesLabel(int count);

  /// No description provided for @noMistakesMessage.
  ///
  /// In en, this message translates to:
  /// **'No mistakes this month. Keep it up!'**
  String get noMistakesMessage;

  /// No description provided for @thresholdCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get thresholdCall;

  /// No description provided for @thresholdMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get thresholdMeeting;

  /// No description provided for @thresholdAt.
  ///
  /// In en, this message translates to:
  /// **'{label} at {count}'**
  String thresholdAt(String label, int count);

  /// No description provided for @thresholdReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get thresholdReview;

  /// No description provided for @thresholdSemantics.
  ///
  /// In en, this message translates to:
  /// **'{value} mistakes. The academy calls at {call}, meets you at {meeting} and reviews at {review}.'**
  String thresholdSemantics(int value, int call, int meeting, int review);

  /// No description provided for @stepDone.
  ///
  /// In en, this message translates to:
  /// **'{step} done'**
  String stepDone(String step);

  /// No description provided for @stepDoneOn.
  ///
  /// In en, this message translates to:
  /// **'{step} done on {date}'**
  String stepDoneOn(String step, String date);

  /// No description provided for @stepPending.
  ///
  /// In en, this message translates to:
  /// **'{step} pending'**
  String stepPending(String step);

  /// No description provided for @latePermissions.
  ///
  /// In en, this message translates to:
  /// **'Late permissions'**
  String get latePermissions;

  /// No description provided for @disciplinePermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get disciplinePermissions;

  /// No description provided for @disciplineFooter.
  ///
  /// In en, this message translates to:
  /// **'The academy counts test, study and behaviour mistakes each month so that we can help early, together.'**
  String get disciplineFooter;

  /// No description provided for @dueNow.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get dueNow;

  /// No description provided for @scholarship.
  ///
  /// In en, this message translates to:
  /// **'Scholarship'**
  String get scholarship;

  /// No description provided for @payAtOffice.
  ///
  /// In en, this message translates to:
  /// **'Pay at the academy office'**
  String get payAtOffice;

  /// No description provided for @nextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get nextDue;

  /// No description provided for @onDate.
  ///
  /// In en, this message translates to:
  /// **'on {date}'**
  String onDate(String date);

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get totalPaid;

  /// No description provided for @monthlyFee.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee'**
  String get monthlyFee;

  /// No description provided for @dueDay.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDay;

  /// No description provided for @dueOnDay.
  ///
  /// In en, this message translates to:
  /// **'Due on the {day} of every month'**
  String dueOnDay(String day);

  /// No description provided for @academicYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get academicYear;

  /// No description provided for @yearlyPlan.
  ///
  /// In en, this message translates to:
  /// **'Yearly plan'**
  String get yearlyPlan;

  /// No description provided for @planAmount.
  ///
  /// In en, this message translates to:
  /// **'Plan amount'**
  String get planAmount;

  /// No description provided for @feesGroupDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get feesGroupDue;

  /// No description provided for @feesGroupPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get feesGroupPaid;

  /// No description provided for @feesGroupUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get feesGroupUpcoming;

  /// No description provided for @noFeeMonths.
  ///
  /// In en, this message translates to:
  /// **'No fee months for this academic year yet.'**
  String get noFeeMonths;

  /// No description provided for @feePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get feePaid;

  /// No description provided for @feeCoveredByStart.
  ///
  /// In en, this message translates to:
  /// **'Covered by starting payment'**
  String get feeCoveredByStart;

  /// No description provided for @feeRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get feeRefunded;

  /// No description provided for @feeNoFee.
  ///
  /// In en, this message translates to:
  /// **'No fee'**
  String get feeNoFee;

  /// No description provided for @feeUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get feeUpcoming;

  /// No description provided for @feePartial.
  ///
  /// In en, this message translates to:
  /// **'Partially paid'**
  String get feePartial;

  /// No description provided for @feeOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get feeOverdue;

  /// No description provided for @feeDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get feeDueToday;

  /// No description provided for @paidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on {date}'**
  String paidOn(String date);

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due on {date}'**
  String dueOn(String date);

  /// No description provided for @paidAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String paidAmount(String amount);

  /// No description provided for @discountAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} discount'**
  String discountAmount(String amount);

  /// No description provided for @ofAmount.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String ofAmount(String amount);

  /// No description provided for @receipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receipts;

  /// No description provided for @receiptsFor.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s receipts'**
  String receiptsFor(String name);

  /// No description provided for @noReceipts.
  ///
  /// In en, this message translates to:
  /// **'No receipts yet.'**
  String get noReceipts;

  /// No description provided for @receiptNo.
  ///
  /// In en, this message translates to:
  /// **'Receipt {number}'**
  String receiptNo(String number);

  /// No description provided for @forMonths.
  ///
  /// In en, this message translates to:
  /// **'For {months}'**
  String forMonths(String months);

  /// No description provided for @downloadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Download receipt'**
  String get downloadReceipt;

  /// No description provided for @receiptSaved.
  ///
  /// In en, this message translates to:
  /// **'Receipt downloaded'**
  String get receiptSaved;

  /// No description provided for @receiptNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Receipt not available.'**
  String get receiptNotAvailable;

  /// No description provided for @noPdfViewer.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open PDFs. Use Share instead.'**
  String get noPdfViewer;

  /// No description provided for @temporaryBatch.
  ///
  /// In en, this message translates to:
  /// **'Temporary batch'**
  String get temporaryBatch;

  /// No description provided for @classTimings.
  ///
  /// In en, this message translates to:
  /// **'Class timings'**
  String get classTimings;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{age} years'**
  String ageYears(String age);

  /// No description provided for @bloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get bloodGroup;

  /// No description provided for @school.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get school;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// No description provided for @admissionDate.
  ///
  /// In en, this message translates to:
  /// **'Admission date'**
  String get admissionDate;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @skills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get skills;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @contactsOnFile.
  ///
  /// In en, this message translates to:
  /// **'Contacts on file'**
  String get contactsOnFile;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {mobile}'**
  String signedInAs(String mobile);

  /// No description provided for @linkedChildren.
  ///
  /// In en, this message translates to:
  /// **'Linked children'**
  String get linkedChildren;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @reachedHomeReminder.
  ///
  /// In en, this message translates to:
  /// **'Reached Home reminder'**
  String get reachedHomeReminder;

  /// No description provided for @reachedHomeReminderHint.
  ///
  /// In en, this message translates to:
  /// **'A reminder each evening after tuition ends'**
  String get reachedHomeReminderHint;

  /// No description provided for @signedInDevices.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get signedInDevices;

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get thisDevice;

  /// No description provided for @unknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get unknownDevice;

  /// No description provided for @lastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active {when}'**
  String lastActive(String when);

  /// No description provided for @signOutAllDevices.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices'**
  String get signOutAllDevices;

  /// No description provided for @signOutAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out all'**
  String get signOutAll;

  /// No description provided for @signOutAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Every phone signed in with this number, including this one, will be signed out. Use this if a phone is lost.'**
  String get signOutAllConfirm;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get appVersion;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will need your mobile number and password to sign in again.'**
  String get signOutConfirmBody;

  /// No description provided for @gradeLabel.
  ///
  /// In en, this message translates to:
  /// **'{grade, select, excellent{Excellent!} veryGood{Very Good!} good{Good!} needsImprovement{Needs Improvement!} critical{Critical Attention Required!} other{}}'**
  String gradeLabel(String grade);

  /// No description provided for @gradeLabelUrgent.
  ///
  /// In en, this message translates to:
  /// **'Immediate Attention Required!'**
  String get gradeLabelUrgent;

  /// No description provided for @gradeRange.
  ///
  /// In en, this message translates to:
  /// **'{grade, select, excellent{100%} veryGood{91% to 99%} good{76% to 90%} needsImprovement{51% to 75%} critical{Below 50%} other{}}'**
  String gradeRange(String grade);

  /// No description provided for @disciplineHeadline.
  ///
  /// In en, this message translates to:
  /// **'{grade, select, excellent{Excellent Discipline!} veryGood{Good Discipline!} good{More Discipline Required!} needsImprovement{Focus on Discipline and Studies!} critical{Immediate Parent Attention Needed!} other{}}'**
  String disciplineHeadline(String grade);

  /// No description provided for @feedbackAttendance.
  ///
  /// In en, this message translates to:
  /// **'{grade, select, excellent{Your child maintains 100% attendance. Keep it up!} veryGood{Your child has good attendance. Encourage them to maintain 100%.} good{Your child\'s attendance needs some improvement. Kindly ensure regular attendance.} needsImprovement{Your child is missing several classes. Please ensure regular attendance without unnecessary leave.} critical{Your child\'s attendance is very low. Kindly take immediate steps to improve attendance.} other{}}'**
  String feedbackAttendance(String grade);

  /// No description provided for @feedbackStudy.
  ///
  /// In en, this message translates to:
  /// **'{grade, select, excellent{Your child is studying very well. If they continue the same effort, they can score excellent marks in the exams. Keep it up!} veryGood{Your child is studying well and has the ability to score even higher marks. With a little more hard work, they can become a top scorer.} good{Your child needs to work harder. Many portions are still not completed. Daily revision is very important. Please encourage your child to study regularly from the beginning of next month.} needsImprovement{Your child is studying at an average level. They need to concentrate more on studies, practise spellings and revise lessons properly at home. Regular hard work and avoiding unnecessary distractions will help them score better marks.} critical{Your child needs more attention in studies. Please focus on one-mark questions and regular practice. Following a proper daily study schedule can help your child improve and pass the exams.} other{}}'**
  String feedbackStudy(String grade);

  /// No description provided for @feedbackTests.
  ///
  /// In en, this message translates to:
  /// **'{grade, select, excellent{All tests are performed extremely well. Keep maintaining the same hard work and consistency. Also, focus on neat handwriting and answer presentation.} veryGood{Tests are performed well, but marks are low in a few tests. Revise well before every test to score full marks. Avoid writing short answers and write answers according to the marks given.} good{Full marks are not scored in all subjects. Only a limited number of questions are prepared for the tests. Study the complete test portions properly. This will help to perform better in tests and score good marks in exams.} needsImprovement{Your child is just managing to pass the tests. Practise difficult words by writing them. Study and practise all the questions given in the daily schedule. Consistent hard work is necessary to improve marks.} critical{Better use of study time can help to score much higher marks. Read the questions, learn the answers, revise them thoroughly and practise writing them at least once. Daily hard work and regular practice are essential for improvement.} other{}}'**
  String feedbackTests(String grade);

  /// No description provided for @feedbackDiscipline.
  ///
  /// In en, this message translates to:
  /// **'{grade, select, excellent{Your child is maintaining good discipline. With this positive behaviour and continued focus on studies, there is a great opportunity to score high marks in the exams. Keep it up!} veryGood{A few discipline mistakes are affecting your child\'s overall performance. Maintaining 100% discipline will help your child concentrate better on studies and achieve higher marks.} good{Discipline mistakes are affecting your child\'s marks. If your child maintains 100% discipline, they can focus completely on studies and improve their academic performance.} needsImprovement{Discipline mistakes are affecting your child\'s concentration. Kindly monitor whether your child is studying properly at home or spending time on unnecessary activities. Avoiding discipline mistakes and focusing on studies are important to score better marks.} critical{Your child is getting distracted, which is leading to frequent discipline mistakes. Kindly monitor your child at home and encourage them to concentrate more on studies. Reducing discipline mistakes is very important to improve study performance. If these mistakes continue, exam marks may be seriously affected.} other{}}'**
  String feedbackDiscipline(String grade);

  /// No description provided for @attendanceFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceFeedbackTitle;

  /// No description provided for @studyFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Study performance'**
  String get studyFeedbackTitle;

  /// No description provided for @testsFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Test performance'**
  String get testsFeedbackTitle;

  /// No description provided for @disciplineFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get disciplineFeedbackTitle;

  /// No description provided for @gradeScaleButton.
  ///
  /// In en, this message translates to:
  /// **'How is this rated?'**
  String get gradeScaleButton;

  /// No description provided for @gradeScaleTitle.
  ///
  /// In en, this message translates to:
  /// **'{area} feedback'**
  String gradeScaleTitle(String area);

  /// No description provided for @gradeScaleFooter.
  ///
  /// In en, this message translates to:
  /// **'BB Academy – Together, let\'s help every child succeed!'**
  String get gradeScaleFooter;

  /// No description provided for @gradeYourChild.
  ///
  /// In en, this message translates to:
  /// **'Your child'**
  String get gradeYourChild;

  /// No description provided for @gradeNoData.
  ///
  /// In en, this message translates to:
  /// **'Not enough records this month to rate.'**
  String get gradeNoData;

  /// No description provided for @averageMarks.
  ///
  /// In en, this message translates to:
  /// **'Average marks'**
  String get averageMarks;

  /// No description provided for @goodDaysShare.
  ///
  /// In en, this message translates to:
  /// **'Well-behaved days'**
  String get goodDaysShare;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @todayOverview.
  ///
  /// In en, this message translates to:
  /// **'Today at a glance'**
  String get todayOverview;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @loginAsParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get loginAsParent;

  /// No description provided for @loginAsStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get loginAsStaff;

  /// No description provided for @staffLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your academy desk username and password.'**
  String get staffLoginSubtitle;

  /// No description provided for @staffUsername.
  ///
  /// In en, this message translates to:
  /// **'Username, email or mobile'**
  String get staffUsername;

  /// No description provided for @staffUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your username.'**
  String get staffUsernameRequired;

  /// No description provided for @staffBoardTitle.
  ///
  /// In en, this message translates to:
  /// **'Class & Reached Home'**
  String get staffBoardTitle;

  /// No description provided for @staffHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String staffHello(String name);

  /// No description provided for @standardLabel.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standardLabel;

  /// No description provided for @batchLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get batchLabel;

  /// No description provided for @staffChooseClass.
  ///
  /// In en, this message translates to:
  /// **'Choose a standard and batch to start.'**
  String get staffChooseClass;

  /// No description provided for @classNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Class not started'**
  String get classNotStarted;

  /// No description provided for @classNotStartedHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Class Started when the class begins.'**
  String get classNotStartedHint;

  /// No description provided for @classStartedButton.
  ///
  /// In en, this message translates to:
  /// **'Class Started'**
  String get classStartedButton;

  /// No description provided for @classEndedButton.
  ///
  /// In en, this message translates to:
  /// **'Class Ended'**
  String get classEndedButton;

  /// No description provided for @classInProgress.
  ///
  /// In en, this message translates to:
  /// **'Class is going on'**
  String get classInProgress;

  /// No description provided for @classStartedAtFor.
  ///
  /// In en, this message translates to:
  /// **'Started at {time} · {duration}'**
  String classStartedAtFor(String time, String duration);

  /// No description provided for @classEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'Class ended at {time}'**
  String classEndedTitle(String time);

  /// No description provided for @classRanFor.
  ///
  /// In en, this message translates to:
  /// **'Started {time} · ran {duration}'**
  String classRanFor(String time, String duration);

  /// No description provided for @classEndedHint.
  ///
  /// In en, this message translates to:
  /// **'Parents can now mark Reached Home.'**
  String get classEndedHint;

  /// No description provided for @classByStaff.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String classByStaff(String name);

  /// No description provided for @endClassConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'End the class?'**
  String get endClassConfirmTitle;

  /// No description provided for @endClassConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Parents of {standard} {batch} will be asked to mark Reached Home. This cannot be undone.'**
  String endClassConfirmBody(String standard, String batch);

  /// No description provided for @classStartedSnack.
  ///
  /// In en, this message translates to:
  /// **'Class started'**
  String get classStartedSnack;

  /// No description provided for @classEndedSnack.
  ///
  /// In en, this message translates to:
  /// **'Class ended. Parents can now mark Reached Home.'**
  String get classEndedSnack;

  /// No description provided for @noClassRecorded.
  ///
  /// In en, this message translates to:
  /// **'No class was recorded on this day.'**
  String get noClassRecorded;

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @summaryReached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get summaryReached;

  /// No description provided for @summaryNotReached.
  ///
  /// In en, this message translates to:
  /// **'Not reached'**
  String get summaryNotReached;

  /// No description provided for @summaryAverage.
  ///
  /// In en, this message translates to:
  /// **'Avg. time'**
  String get summaryAverage;

  /// No description provided for @summaryOfTotal.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String summaryOfTotal(int total);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @studentReachedAt.
  ///
  /// In en, this message translates to:
  /// **'Reached at {time}'**
  String studentReachedAt(String time);

  /// No description provided for @studentTook.
  ///
  /// In en, this message translates to:
  /// **'took {minutes} min'**
  String studentTook(int minutes);

  /// No description provided for @studentNotReached.
  ///
  /// In en, this message translates to:
  /// **'Not reached yet'**
  String get studentNotReached;

  /// No description provided for @studentOverdue.
  ///
  /// In en, this message translates to:
  /// **'Not reached · overdue'**
  String get studentOverdue;

  /// No description provided for @studentMissed.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get studentMissed;

  /// No description provided for @studentWaitingClassEnd.
  ///
  /// In en, this message translates to:
  /// **'Waiting for class to end'**
  String get studentWaitingClassEnd;

  /// No description provided for @noAppBadge.
  ///
  /// In en, this message translates to:
  /// **'No app'**
  String get noAppBadge;

  /// No description provided for @callParent.
  ///
  /// In en, this message translates to:
  /// **'Call parent'**
  String get callParent;

  /// No description provided for @noStudentsInClass.
  ///
  /// In en, this message translates to:
  /// **'No students in this standard and batch.'**
  String get noStudentsInClass;

  /// No description provided for @pickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get pickDay;

  /// No description provided for @quickLinks.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get quickLinks;

  /// No description provided for @callContact.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String callContact(String name);

  /// No description provided for @aboutStudent.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutStudent;

  /// No description provided for @heroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Here is {name}\'s day at the academy.'**
  String heroSubtitle(String name);

  /// No description provided for @heroSubtitleAll.
  ///
  /// In en, this message translates to:
  /// **'Here is your children\'s day at the academy.'**
  String get heroSubtitleAll;

  /// No description provided for @exploreSections.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreSections;

  /// No description provided for @journeyStarted.
  ///
  /// In en, this message translates to:
  /// **'Class started'**
  String get journeyStarted;

  /// No description provided for @journeyEnded.
  ///
  /// In en, this message translates to:
  /// **'Class ended'**
  String get journeyEnded;

  /// No description provided for @journeyHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get journeyHome;

  /// No description provided for @journeySemantics.
  ///
  /// In en, this message translates to:
  /// **'Class started {start}, class ended {end}, home {home}.'**
  String journeySemantics(String start, String end, String home);

  /// No description provided for @journeyNotYet.
  ///
  /// In en, this message translates to:
  /// **'not yet'**
  String get journeyNotYet;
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
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
