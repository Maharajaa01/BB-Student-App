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
  /// **'Parents and students sign in with the mobile number and password the academy gave you.'**
  String get loginSubtitle;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Attendance, tests, marks, fees and Reached Home for your family, in one place.'**
  String get loginTagline;

  /// No description provided for @loginSceneFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Together with BB Academy'**
  String get loginSceneFamilyTitle;

  /// No description provided for @loginSceneStudyTitle.
  ///
  /// In en, this message translates to:
  /// **'Tests, Marks & Progress'**
  String get loginSceneStudyTitle;

  /// No description provided for @loginSceneStudyBody.
  ///
  /// In en, this message translates to:
  /// **'Follow daily class work, test scores and monthly study remarks.'**
  String get loginSceneStudyBody;

  /// No description provided for @loginSceneSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Evening Reached Home'**
  String get loginSceneSafetyTitle;

  /// No description provided for @loginSceneSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'One tap confirms your child reached home safely after tuition.'**
  String get loginSceneSafetyBody;

  /// No description provided for @loginTapToExplore.
  ///
  /// In en, this message translates to:
  /// **'Tap icons or swipe to explore'**
  String get loginTapToExplore;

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
  /// **'Reached Home report'**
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
  /// **'{grade, select, excellent{Winning Mode} veryGood{Hardworking Mode} good{Improving Mode} needsImprovement{Distraction Mode} critical{Danger Mode} other{}}'**
  String gradeLabel(String grade);

  /// No description provided for @gradeRange.
  ///
  /// In en, this message translates to:
  /// **'{grade, select, excellent{91% to 100%} veryGood{81% to 90%} good{71% to 80%} needsImprovement{61% to 70%} critical{60% & below} other{}}'**
  String gradeRange(String grade);

  /// No description provided for @disciplineHeadline.
  ///
  /// In en, this message translates to:
  /// **'{grade, select, excellent{Excellent Discipline!} veryGood{Good Discipline!} good{More Discipline Required!} needsImprovement{Focus on Discipline and Studies!} critical{Immediate Parent Attention Needed!} other{}}'**
  String disciplineHeadline(String grade);

  /// No description provided for @feedbackAttendance.
  ///
  /// In en, this message translates to:
  /// **'{grade, select, excellent{Your child\'s attendance is excellent. Keep it up!} veryGood{Your child has good attendance. Encourage them to maintain 100%.} good{Your child\'s attendance needs some improvement. Kindly ensure regular attendance.} needsImprovement{Your child is missing several classes. Please ensure regular attendance without unnecessary leave.} critical{Your child\'s attendance is very low. Kindly take immediate steps to improve attendance.} other{}}'**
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

  /// No description provided for @exploreAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance Performance'**
  String get exploreAttendance;

  /// No description provided for @exploreStudy.
  ///
  /// In en, this message translates to:
  /// **'Study Performance'**
  String get exploreStudy;

  /// No description provided for @exploreTests.
  ///
  /// In en, this message translates to:
  /// **'Test Performance'**
  String get exploreTests;

  /// No description provided for @exploreBehaviour.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get exploreBehaviour;

  /// No description provided for @exploreDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Critical Mistakes'**
  String get exploreDiscipline;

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

  /// No description provided for @feesYearPaid.
  ///
  /// In en, this message translates to:
  /// **'Year paid'**
  String get feesYearPaid;

  /// No description provided for @feesYearPaidSemantics.
  ///
  /// In en, this message translates to:
  /// **'{percent} of this year\'s fees paid'**
  String feesYearPaidSemantics(String percent);

  /// No description provided for @feesAllPaidNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay right now. Thank you!'**
  String get feesAllPaidNote;

  /// No description provided for @gpsSettling.
  ///
  /// In en, this message translates to:
  /// **'Improving accuracy…'**
  String get gpsSettling;

  /// No description provided for @gpsAccuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'GPS accuracy'**
  String get gpsAccuracyLabel;

  /// No description provided for @feesNextDueNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay now. Next due on {date}.'**
  String feesNextDueNote(String date);

  /// No description provided for @rhStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get rhStatusWaiting;

  /// No description provided for @rhStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Running late'**
  String get rhStatusOverdue;

  /// No description provided for @rhStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'Opens after class'**
  String get rhStatusLocked;

  /// No description provided for @rhStatusSafe.
  ///
  /// In en, this message translates to:
  /// **'Home safe'**
  String get rhStatusSafe;

  /// No description provided for @rhStatusQuiet.
  ///
  /// In en, this message translates to:
  /// **'No check today'**
  String get rhStatusQuiet;

  /// No description provided for @classRank.
  ///
  /// In en, this message translates to:
  /// **'Class rank'**
  String get classRank;

  /// No description provided for @rankThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get rankThisMonth;

  /// No description provided for @rankOutOf.
  ///
  /// In en, this message translates to:
  /// **'of {count} students'**
  String rankOutOf(int count);

  /// No description provided for @rankGroup.
  ///
  /// In en, this message translates to:
  /// **'{standard} · Batch {batch}'**
  String rankGroup(String standard, String batch);

  /// No description provided for @rankAmongBoys.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank} of {count} among boys'**
  String rankAmongBoys(int rank, int count);

  /// No description provided for @rankAmongGirls.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank} of {count} among girls'**
  String rankAmongGirls(int rank, int count);

  /// No description provided for @rankMarks.
  ///
  /// In en, this message translates to:
  /// **'Test marks'**
  String get rankMarks;

  /// No description provided for @rankNextGoal.
  ///
  /// In en, this message translates to:
  /// **'Only {points} more points to reach rank {rank}'**
  String rankNextGoal(String points, int rank);

  /// No description provided for @rankNextGoalBody.
  ///
  /// In en, this message translates to:
  /// **'A little more effort in the next tests can move {name} up.'**
  String rankNextGoalBody(String name);

  /// No description provided for @rankTopOfClass.
  ///
  /// In en, this message translates to:
  /// **'Top of the class!'**
  String get rankTopOfClass;

  /// No description provided for @rankTopOfClassBody.
  ///
  /// In en, this message translates to:
  /// **'{name} has the most points in the batch. Keep it up!'**
  String rankTopOfClassBody(String name);

  /// No description provided for @rankBehindTopper.
  ///
  /// In en, this message translates to:
  /// **'{points} points behind the first rank'**
  String rankBehindTopper(String points);

  /// No description provided for @rankFirst.
  ///
  /// In en, this message translates to:
  /// **'First rank'**
  String get rankFirst;

  /// No description provided for @rankTopBoy.
  ///
  /// In en, this message translates to:
  /// **'Top boy'**
  String get rankTopBoy;

  /// No description provided for @rankTopGirl.
  ///
  /// In en, this message translates to:
  /// **'Top girl'**
  String get rankTopGirl;

  /// No description provided for @rankToppers.
  ///
  /// In en, this message translates to:
  /// **'Class toppers'**
  String get rankToppers;

  /// No description provided for @rankYourChild.
  ///
  /// In en, this message translates to:
  /// **'Your child'**
  String get rankYourChild;

  /// No description provided for @rankNotRanked.
  ///
  /// In en, this message translates to:
  /// **'Not ranked yet'**
  String get rankNotRanked;

  /// No description provided for @rankNoToppers.
  ///
  /// In en, this message translates to:
  /// **'No toppers yet for this period.'**
  String get rankNoToppers;

  /// No description provided for @rankHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'Points = Study (Excellent 10, Completed 5) + test marks − 10 for each discipline mistake (−1 when parents were informed) − 100 for each critical mistake. Students who skipped a test or study, or studied other portions, still get a rank but can\'t be the winner.'**
  String get rankHowItWorks;

  /// No description provided for @rankTeaser.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank} of {count}'**
  String rankTeaser(int rank, int count);

  /// No description provided for @rankTeaserHint.
  ///
  /// In en, this message translates to:
  /// **'See where your child stands and who tops the class'**
  String get rankTeaserHint;

  /// No description provided for @rankThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get rankThisWeek;

  /// No description provided for @rankPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get rankPoints;

  /// No description provided for @rankPointsValue.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String rankPointsValue(String points);

  /// No description provided for @rankShowingLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Nothing is graded yet this week, so this is last week\'s rank.'**
  String get rankShowingLastWeek;

  /// No description provided for @rankPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get rankPreviousWeek;

  /// No description provided for @rankNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get rankNextWeek;

  /// No description provided for @rankChooseWeek.
  ///
  /// In en, this message translates to:
  /// **'Week of {label}. Choose another week'**
  String rankChooseWeek(String label);

  /// No description provided for @rankBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'How {name}\'s points add up'**
  String rankBreakdownTitle(String name);

  /// No description provided for @rankStudyRow.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get rankStudyRow;

  /// No description provided for @rankStudyDetail.
  ///
  /// In en, this message translates to:
  /// **'{excellent} excellent × 10 · {completed} completed × 5'**
  String rankStudyDetail(int excellent, int completed);

  /// No description provided for @rankTestRow.
  ///
  /// In en, this message translates to:
  /// **'Test marks'**
  String get rankTestRow;

  /// No description provided for @rankDisciplineRow.
  ///
  /// In en, this message translates to:
  /// **'Discipline mistakes'**
  String get rankDisciplineRow;

  /// No description provided for @rankDisciplineDetail.
  ///
  /// In en, this message translates to:
  /// **'{count} × −10'**
  String rankDisciplineDetail(int count);

  /// No description provided for @rankDisciplineInformedDetail.
  ///
  /// In en, this message translates to:
  /// **'{count} × −10 · {informed} parents informed × −1'**
  String rankDisciplineInformedDetail(int count, int informed);

  /// No description provided for @rankCriticalRow.
  ///
  /// In en, this message translates to:
  /// **'Critical mistakes'**
  String get rankCriticalRow;

  /// No description provided for @rankCriticalDetail.
  ///
  /// In en, this message translates to:
  /// **'{count} × −100'**
  String rankCriticalDetail(int count);

  /// No description provided for @rankTotalPoints.
  ///
  /// In en, this message translates to:
  /// **'Total points'**
  String get rankTotalPoints;

  /// No description provided for @rankNotEligibleTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be the winner this time'**
  String get rankNotEligibleTitle;

  /// No description provided for @rankDisciplineInformedOnly.
  ///
  /// In en, this message translates to:
  /// **'{informed} parents informed × −1'**
  String rankDisciplineInformedOnly(int informed);

  /// No description provided for @happyBirthday.
  ///
  /// In en, this message translates to:
  /// **'Happy Birthday!'**
  String get happyBirthday;

  /// No description provided for @birthdayGreetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Happy Birthday, {name}!'**
  String birthdayGreetingTitle(String name);

  /// No description provided for @birthdayGreetingBody.
  ///
  /// In en, this message translates to:
  /// **'Wishing {name} a joyful year full of learning, laughter and success. From all of us at the academy.'**
  String birthdayGreetingBody(String name);

  /// No description provided for @birthdayBannerNote.
  ///
  /// In en, this message translates to:
  /// **'{name} turns a year wiser today. Tap to celebrate again.'**
  String birthdayBannerNote(String name);

  /// No description provided for @birthdayThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get birthdayThanks;

  /// No description provided for @birthdayToday.
  ///
  /// In en, this message translates to:
  /// **'Birthday today'**
  String get birthdayToday;

  /// No description provided for @birthdayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Birthday tomorrow'**
  String get birthdayTomorrow;

  /// No description provided for @birthdayInDays.
  ///
  /// In en, this message translates to:
  /// **'Birthday in {days} days'**
  String birthdayInDays(int days);

  /// No description provided for @parentMeetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Please meet the staff'**
  String get parentMeetingTitle;

  /// No description provided for @parentMeetingBody.
  ///
  /// In en, this message translates to:
  /// **'The academy has asked to meet you about {name}. This stays on Home until you have met the staff.'**
  String parentMeetingBody(String name);

  /// No description provided for @parentMeetingMistakes.
  ///
  /// In en, this message translates to:
  /// **'{month}: {list} mistakes'**
  String parentMeetingMistakes(String month, String list);

  /// No description provided for @parentMeetingCategoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {category}'**
  String parentMeetingCategoryCount(int count, String category);

  /// No description provided for @parentMeetingAttendance.
  ///
  /// In en, this message translates to:
  /// **'{month}: absent or late on {count} days'**
  String parentMeetingAttendance(String month, int count);

  /// No description provided for @parentMeetingInformed.
  ///
  /// In en, this message translates to:
  /// **'Informed on {date}'**
  String parentMeetingInformed(String date);

  /// No description provided for @paidLateDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Paid 1 day late} other{Paid {count} days late}}'**
  String paidLateDays(int count);

  /// No description provided for @overdueByDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Overdue by 1 day} other{Overdue by {count} days}}'**
  String overdueByDays(int count);

  /// No description provided for @feeDueBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s fees need to be paid'**
  String feeDueBannerTitle(String name);

  /// No description provided for @feeDueTodayNote.
  ///
  /// In en, this message translates to:
  /// **'Due today.'**
  String get feeDueTodayNote;

  /// No description provided for @feesWasDueOn.
  ///
  /// In en, this message translates to:
  /// **'Was due on {date}.'**
  String feesWasDueOn(String date);

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get payNow;

  /// No description provided for @payInAdvance.
  ///
  /// In en, this message translates to:
  /// **'Pay in advance'**
  String get payInAdvance;

  /// No description provided for @payFeesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay fees'**
  String get payFeesTitle;

  /// No description provided for @payChooseMonths.
  ///
  /// In en, this message translates to:
  /// **'Months are paid in order, oldest first.'**
  String get payChooseMonths;

  /// No description provided for @payYearlyBalance.
  ///
  /// In en, this message translates to:
  /// **'Yearly plan balance'**
  String get payYearlyBalance;

  /// No description provided for @payTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get payTotal;

  /// No description provided for @payAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String payAmount(String amount);

  /// No description provided for @paySecureNote.
  ///
  /// In en, this message translates to:
  /// **'Secured by Razorpay: UPI, cards and net banking. Your receipt is issued as soon as the payment goes through.'**
  String get paySecureNote;

  /// No description provided for @payOrAtOffice.
  ///
  /// In en, this message translates to:
  /// **'Pay online, or at the academy office.'**
  String get payOrAtOffice;

  /// No description provided for @paySuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment successful'**
  String get paySuccessTitle;

  /// No description provided for @paySuccessBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid. Your receipt is ready.'**
  String paySuccessBody(String amount);

  /// No description provided for @payReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get payReceivedTitle;

  /// No description provided for @payReceivedBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} has reached us. Your receipt will appear under Receipts shortly. Please do not pay again.'**
  String payReceivedBody(String amount);

  /// No description provided for @payReceivedOfficeBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} has reached us. The academy office will issue your receipt. Please do not pay again.'**
  String payReceivedOfficeBody(String amount);

  /// No description provided for @payFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment did not go through. Please try again.'**
  String get payFailed;

  /// No description provided for @payCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled.'**
  String get payCancelled;

  /// No description provided for @payAdvanceTag.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get payAdvanceTag;

  /// No description provided for @holidaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Holidays announced'**
  String get holidaysTitle;

  /// No description provided for @holidaysBody.
  ///
  /// In en, this message translates to:
  /// **'No class for {name} on these days.'**
  String holidaysBody(String name);

  /// No description provided for @holidayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get holidayToday;

  /// No description provided for @holidayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get holidayTomorrow;

  /// No description provided for @holidayInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 day} other{In {count} days}}'**
  String holidayInDays(int count);

  /// No description provided for @holidayDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String holidayDayCount(int count);

  /// No description provided for @holidayLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave for {name}'**
  String holidayLeave(String name);

  /// No description provided for @holidayTypeRain.
  ///
  /// In en, this message translates to:
  /// **'Rain holiday'**
  String get holidayTypeRain;

  /// No description provided for @holidayTypeGovernment.
  ///
  /// In en, this message translates to:
  /// **'Government holiday'**
  String get holidayTypeGovernment;

  /// No description provided for @holidayTypeSchool.
  ///
  /// In en, this message translates to:
  /// **'School holiday'**
  String get holidayTypeSchool;

  /// No description provided for @holidayTypeEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency holiday'**
  String get holidayTypeEmergency;

  /// No description provided for @holidayTypeMeeting.
  ///
  /// In en, this message translates to:
  /// **'Staff meeting'**
  String get holidayTypeMeeting;

  /// No description provided for @holidayTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get holidayTypeOther;

  /// No description provided for @awayEyebrow.
  ///
  /// In en, this message translates to:
  /// **'A note from the academy'**
  String get awayEyebrow;

  /// No description provided for @awayDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day away} other{{days} days away}}'**
  String awayDays(int days);

  /// No description provided for @awayYourChild.
  ///
  /// In en, this message translates to:
  /// **'your child'**
  String get awayYourChild;

  /// No description provided for @awayTitle.
  ///
  /// In en, this message translates to:
  /// **'You missed caring for {name}'**
  String awayTitle(String name);

  /// No description provided for @awayBody.
  ///
  /// In en, this message translates to:
  /// **'You have not opened the app for over a week. Check on {name} every day: attendance, tests, behaviour and whether they reached home safely.'**
  String awayBody(String name);

  /// No description provided for @awayCheckNow.
  ///
  /// In en, this message translates to:
  /// **'See today\'s update'**
  String get awayCheckNow;

  /// No description provided for @awayLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get awayLater;

  /// No description provided for @lateDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Late days'**
  String get lateDaysLabel;

  /// No description provided for @longestTimeToHome.
  ///
  /// In en, this message translates to:
  /// **'Longest time to get home'**
  String get longestTimeToHome;

  /// No description provided for @lateRule.
  ///
  /// In en, this message translates to:
  /// **'Late means home more than {minutes} min after class ended.'**
  String lateRule(int minutes);

  /// No description provided for @onTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get onTimeLabel;

  /// No description provided for @timeToHomeChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Minutes to get home after class'**
  String get timeToHomeChartTitle;

  /// No description provided for @timeToHomeChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'{late} of {total} days were late.'**
  String timeToHomeChartSemantics(int late, int total);

  /// No description provided for @filterAllDays.
  ///
  /// In en, this message translates to:
  /// **'All days ({count})'**
  String filterAllDays(int count);

  /// No description provided for @filterLateDays.
  ///
  /// In en, this message translates to:
  /// **'Late ({count})'**
  String filterLateDays(int count);

  /// No description provided for @noLateDaysThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No late days this month.'**
  String get noLateDaysThisMonth;

  /// No description provided for @locVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get locVoiceNote;

  /// No description provided for @voiceNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Record voice note'**
  String get voiceNoteAction;

  /// No description provided for @voiceNoteOffer.
  ///
  /// In en, this message translates to:
  /// **'Is {name} at a relative\'s house, or is your phone not at home? Record a short voice note instead and it will count as reached home.'**
  String voiceNoteOffer(String name);

  /// No description provided for @voiceNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Not at home?'**
  String get voiceNoteTitle;

  /// No description provided for @voiceNoteBody.
  ///
  /// In en, this message translates to:
  /// **'Record a short message saying where {name} is, for example \"At our relative\'s house in Anna Nagar.\" The academy will count it as reached home.'**
  String voiceNoteBody(String name);

  /// No description provided for @voiceNoteTapToRecord.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic to start recording'**
  String get voiceNoteTapToRecord;

  /// No description provided for @voiceNoteTapToStop.
  ///
  /// In en, this message translates to:
  /// **'Tap to stop'**
  String get voiceNoteTapToStop;

  /// No description provided for @voiceNoteSend.
  ///
  /// In en, this message translates to:
  /// **'Send as Reached Home'**
  String get voiceNoteSend;

  /// No description provided for @voiceNoteRecordAgain.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get voiceNoteRecordAgain;

  /// No description provided for @voiceNotePlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get voiceNotePlay;

  /// No description provided for @voiceNotePause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get voiceNotePause;

  /// No description provided for @voiceNoteTooShort.
  ///
  /// In en, this message translates to:
  /// **'That was too short. Tap the mic and speak for a few seconds.'**
  String get voiceNoteTooShort;

  /// No description provided for @voiceNoteRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t record. Please try again.'**
  String get voiceNoteRecordFailed;

  /// No description provided for @voiceNoteMicNeeded.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access for this app to record a voice note.'**
  String get voiceNoteMicNeeded;

  /// No description provided for @voiceNoteSentSnack.
  ///
  /// In en, this message translates to:
  /// **'Voice note sent. {name} is marked as reached home.'**
  String voiceNoteSentSnack(String name);

  /// No description provided for @exploreHomework.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get exploreHomework;

  /// No description provided for @homeworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get homeworkTitle;

  /// No description provided for @homeworkPendingFor.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 homework to do for {name}} other{{count} homework to do for {name}}}'**
  String homeworkPendingFor(int count, String name);

  /// No description provided for @homeworkMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+1 more} other{+{count} more}}'**
  String homeworkMore(int count);

  /// No description provided for @homeworkToDo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get homeworkToDo;

  /// No description provided for @homeworkNonePending.
  ///
  /// In en, this message translates to:
  /// **'No homework pending 🎉'**
  String get homeworkNonePending;

  /// No description provided for @homeworkGiven.
  ///
  /// In en, this message translates to:
  /// **'Homework given'**
  String get homeworkGiven;

  /// No description provided for @homeworkNoneThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No homework given this month'**
  String get homeworkNoneThisMonth;

  /// No description provided for @homeworkDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get homeworkDueToday;

  /// No description provided for @homeworkDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get homeworkDueTomorrow;

  /// No description provided for @homeworkPastDue.
  ///
  /// In en, this message translates to:
  /// **'Past due date'**
  String get homeworkPastDue;

  /// No description provided for @homeworkDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String homeworkDueOn(String date);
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
