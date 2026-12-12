// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get continueLabel => 'Continue';

  @override
  String get notNow => 'Not now';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get open => 'Open';

  @override
  String get share => 'Share';

  @override
  String get seeAll => 'See all';

  @override
  String get history => 'History';

  @override
  String get today => 'Today';

  @override
  String get update => 'Update';

  @override
  String get settings => 'Settings';

  @override
  String get help => 'Help';

  @override
  String get details => 'Details';

  @override
  String get remarks => 'Remarks';

  @override
  String get reason => 'Reason';

  @override
  String get pending => 'Pending';

  @override
  String get yourChild => 'your child';

  @override
  String updatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String get offlineBanner => 'You\'re offline: showing saved data';

  @override
  String get errorGeneric => 'Something went wrong. Pull to retry.';

  @override
  String get errorOffline =>
      'No internet connection. Check your connection and try again.';

  @override
  String get errorSignedOut => 'Please sign in again.';

  @override
  String get errorNotLinked =>
      'This student is not linked to your mobile number.';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorTooMany => 'Too many attempts. Please try again later.';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredMessage =>
      'This version of the app is no longer supported. Please update to continue.';

  @override
  String get openPlayStore => 'Open Play Store';

  @override
  String get openAppStore => 'Open App Store';

  @override
  String get maintenanceTitle => 'Back shortly';

  @override
  String get maintenanceMessage =>
      'The app is under maintenance. Please try again in a few minutes.';

  @override
  String get updateAvailable => 'A new version of the app is available.';

  @override
  String get loginTitle => 'Welcome';

  @override
  String get loginSubtitle =>
      'Parents and students sign in with the mobile number and password the academy gave you.';

  @override
  String get loginTagline =>
      'Attendance, tests, marks, fees and Reached Home for your family, in one place.';

  @override
  String get loginSceneFamilyTitle => 'Together with BB Academy';

  @override
  String get loginSceneStudyTitle => 'Tests, Marks & Progress';

  @override
  String get loginSceneStudyBody =>
      'Follow daily class work, test scores and monthly study remarks.';

  @override
  String get loginSceneSafetyTitle => 'Evening Reached Home';

  @override
  String get loginSceneSafetyBody =>
      'One tap confirms your child reached home safely after tuition.';

  @override
  String get loginTapToExplore => 'Tap icons or swipe to explore';

  @override
  String get loginSecureNote =>
      'Private to your family. Only you can see your children\'s details.';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get mobileInvalid => 'Enter a valid 10 digit mobile number.';

  @override
  String get password => 'Password';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get sendCode => 'Send code';

  @override
  String get otpComingSoon => 'Sign-in with a code is coming soon.';

  @override
  String tryAgainIn(int seconds) {
    return 'Try again in ${seconds}s';
  }

  @override
  String get callAcademy => 'Call the academy';

  @override
  String get setYourPassword => 'Set your password';

  @override
  String get mustChangePasswordMessage =>
      'For your security, please replace the password the academy gave you with one only you know.';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm new password';

  @override
  String get passwordHint => 'At least 6 characters. Use letters and numbers.';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters.';

  @override
  String get passwordMismatch => 'Passwords don\'t match.';

  @override
  String get passwordSameAsOld =>
      'New password must be different from the current one.';

  @override
  String get savePassword => 'Save password';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String passwordChangedOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Password changed. $count other phones were signed out.',
      one: 'Password changed. 1 other phone was signed out.',
    );
    return '$_temp0';
  }

  @override
  String get tabHome => 'Home';

  @override
  String get tabAcademics => 'Academics';

  @override
  String get tabFees => 'Fees';

  @override
  String get tabProfile => 'Profile';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get noChildren =>
      'No students are linked to this number. Please contact the academy.';

  @override
  String childChipSemantics(String name, String standard) {
    return '$name, $standard';
  }

  @override
  String childHeaderSemantics(String name, String classLine) {
    return '$name, $classLine';
  }

  @override
  String setHomeBanner(String name) {
    return 'Set your home location so Reached Home can confirm $name is home';
  }

  @override
  String mistakesThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes this month: see details',
      one: '1 mistake this month: see details',
    );
    return '$_temp0';
  }

  @override
  String get attendance => 'Attendance';

  @override
  String get performance => 'Performance';

  @override
  String get tests => 'Tests';

  @override
  String get test => 'Test';

  @override
  String get behaviour => 'Behaviour';

  @override
  String get discipline => 'Discipline';

  @override
  String get study => 'Study';

  @override
  String get feesDueNow => 'Fees due now';

  @override
  String get allPaid => 'All paid';

  @override
  String monthsOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months overdue',
      one: '1 month overdue',
    );
    return '$_temp0';
  }

  @override
  String nextDueLine(String label, String amount) {
    return 'Next: $label · $amount';
  }

  @override
  String get latestTest => 'Latest test';

  @override
  String latestTestSubject(String subject) {
    return 'Latest test · $subject';
  }

  @override
  String get noTestsYet => 'No tests yet';

  @override
  String daysPresentOf(int present, int total) {
    return '$present of $total days';
  }

  @override
  String get feesDue => 'Fees due';

  @override
  String monthsOverdueNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months overdue.',
      one: '1 month overdue.',
    );
    return '$_temp0';
  }

  @override
  String nextDueOn(String amount, String date) {
    return '$amount next due on $date.';
  }

  @override
  String statusToday(String status) {
    return '$status today.';
  }

  @override
  String daysOfTotal(int present, int total) {
    return '$present of $total days.';
  }

  @override
  String subjectTest(String subject) {
    return '$subject test';
  }

  @override
  String remarksFromTeachers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Good days this month. $count remarks from teachers.',
      one: 'Good days this month. 1 remark from teachers.',
      zero: 'Good days this month. No remarks.',
    );
    return '$_temp0';
  }

  @override
  String disciplineNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mistakes this month. Open to see what happened.',
      one: 'Mistake this month. Open to see what happened.',
    );
    return '$_temp0';
  }

  @override
  String goodDaysRemarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'good days · $count remarks',
      one: 'good days · 1 remark',
      zero: 'good days · no remarks',
    );
    return '$_temp0';
  }

  @override
  String get resultFullMark => 'Full mark';

  @override
  String get resultPass => 'Pass';

  @override
  String get resultFail => 'Fail';

  @override
  String get resultNotTaken => 'Not taken';

  @override
  String get statusPresent => 'Present';

  @override
  String get statusAbsent => 'Absent';

  @override
  String get statusLate => 'Late';

  @override
  String get statusEarlyOut => 'Early out';

  @override
  String get statusHoliday => 'Holiday';

  @override
  String get statusDiscontinued => 'Discontinued';

  @override
  String get reachedHomeLabel => 'Reached Home';

  @override
  String get reachedHomeButton => 'Reached Home';

  @override
  String hasReachedHome(String name) {
    return 'Has $name reached home?';
  }

  @override
  String tuitionEndedAt(String time) {
    return 'Tuition ended at $time';
  }

  @override
  String earlyOutAt(String time) {
    return 'Left early at $time';
  }

  @override
  String get pastUsualTime => 'It\'s past the usual time';

  @override
  String reachedHomeNotYet(String name) {
    return 'You can confirm once $name\'s class is over.';
  }

  @override
  String opensInMinutes(int minutes) {
    return 'Opens in $minutes min';
  }

  @override
  String opensInHoursMinutes(int hours, int minutes) {
    return 'Opens in $hours h $minutes min';
  }

  @override
  String get opensInLessThanMinute => 'Opens in less than a minute';

  @override
  String reachedHomeAt(String time) {
    return 'Reached home at $time';
  }

  @override
  String get reachedHomeNothingToday => 'Nothing to confirm today.';

  @override
  String confirmedSnack(String name) {
    return 'Thank you. The academy knows $name is home.';
  }

  @override
  String get couldNotConfirm => 'Could not confirm';

  @override
  String get locAtHome => 'At home';

  @override
  String get locAway => 'Away from home';

  @override
  String get locNoPhone => 'No phone location';

  @override
  String get locHomeNotSet => 'Home not set';

  @override
  String get reachedHomeHistory => 'Reached Home report';

  @override
  String historyFor(String name) {
    return '$name\'s Reached Home';
  }

  @override
  String get daysConfirmed => 'Days confirmed';

  @override
  String get averageTimeToHome => 'Average time to get home';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get noConfirmationsThisMonth =>
      'No Reached Home confirmations this month.';

  @override
  String classEndedAt(String time) {
    return 'Class ended $time';
  }

  @override
  String minutesAfterClass(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes min after class',
      one: '1 min after class',
      zero: 'right after class',
    );
    return '$_temp0';
  }

  @override
  String byRelation(String relation) {
    return 'by $relation';
  }

  @override
  String reminderTitle(String name) {
    return 'Has $name reached home?';
  }

  @override
  String get reminderBody => 'Tap to confirm.';

  @override
  String get reminderChannelName => 'Reached Home reminders';

  @override
  String get reminderChannelDescription =>
      'An evening reminder to confirm your child reached home after tuition.';

  @override
  String get notifExplainerTitle => 'Evening reminder';

  @override
  String get notifExplainerBody =>
      'We can remind you each evening, after tuition ends, to tap Reached Home. Nothing else is sent.';

  @override
  String get turnOnReminders => 'Turn on reminders';

  @override
  String get locationExplainerTitle => 'Use your location';

  @override
  String get locationExplainerReachedHome =>
      'Your phone\'s location is checked once, right now, against the home location saved for your child. It is never tracked in the background.';

  @override
  String get locationExplainerHome =>
      'We use your phone\'s location once, right now, to save where your house is.';

  @override
  String get confirmWithoutLocation => 'Confirm without location';

  @override
  String get locationNeededTitle => 'Location needed';

  @override
  String get locationNeededBody =>
      'The academy asks for your phone\'s location to confirm Reached Home. Allow location for this app in Settings.';

  @override
  String get locationServiceOff =>
      'Location is turned off on this phone. Turn it on and try again.';

  @override
  String get locationDeniedDrag =>
      'Location permission is off. Allow location for this app in Settings.';

  @override
  String get locationTimeout =>
      'Could not get your location. Move near a window and try again.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get homeLocation => 'Home location';

  @override
  String homeLocationFor(String name) {
    return '$name\'s home';
  }

  @override
  String get useMyLocation => 'Use my current location';

  @override
  String get placePinHint =>
      'Stand inside your house and tap \"Use my current location\". Reached Home is only accepted near this point.';

  @override
  String get locationNotAccurate =>
      'Location not accurate enough. Move near a window and try again.';

  @override
  String accuracyMetres(int metres) {
    return 'Accurate to about $metres m';
  }

  @override
  String get addressOnFile => 'Address on file';

  @override
  String alsoUseFor(String name) {
    return 'Also use this home for $name';
  }

  @override
  String get saveHome => 'Save home location';

  @override
  String get homeSaved => 'Home location saved.';

  @override
  String get savedHome => 'Saved home location';

  @override
  String get homeNotSetYet => 'Not set yet';

  @override
  String get newHomeReading => 'Your current location';

  @override
  String get homeNotMappedTitle => 'Home location not set';

  @override
  String homeNotMappedBody(String name) {
    return '$name\'s home location is not saved yet. Set it while you are at home, then tap Reached Home.';
  }

  @override
  String get setHomeNow => 'Set home location';

  @override
  String get awayFromHomeTitle => 'Not at home yet';

  @override
  String awayFromHomeBody(String distance, String name) {
    return 'Your phone is $distance from $name\'s saved home location. Tap Reached Home once you are home.';
  }

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String chooseMonth(String month) {
    return 'Month: $month. Tap to choose another.';
  }

  @override
  String get noAttendanceThisMonth => 'No attendance marked this month yet.';

  @override
  String attendancePercentSemantics(String percent) {
    return 'Attendance $percent';
  }

  @override
  String get currentStreak => 'current streak';

  @override
  String get bestStreak => 'best streak';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get earlyOuts => 'Early outs';

  @override
  String get earlyOutTime => 'Early out time';

  @override
  String get attendanceTrend => 'Last few months';

  @override
  String trendSemantics(String summary) {
    return 'Attendance by month: $summary';
  }

  @override
  String get overallScore => 'Overall score';

  @override
  String get overallScoreHint => 'Study, class work and home work this month';

  @override
  String get noPerformanceThisMonth => 'No class work recorded this month yet.';

  @override
  String get dayByDay => 'Day by day';

  @override
  String get noTestsThisMonth => 'No tests this month yet.';

  @override
  String get testsTaken => 'Tests taken';

  @override
  String get passRate => 'Pass rate';

  @override
  String get average => 'Average';

  @override
  String get fullMarks => 'Full marks';

  @override
  String get bySubject => 'By subject';

  @override
  String testsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tests',
      one: '1 test',
    );
    return '$_temp0';
  }

  @override
  String failedCount(int count) {
    return '$count failed';
  }

  @override
  String get testDetails => 'Test details';

  @override
  String get passMarks => 'Pass marks';

  @override
  String get lessonsCovered => 'Lessons covered';

  @override
  String get goodDays => 'Good days';

  @override
  String get good => 'Good';

  @override
  String get disciplineRemark => 'Discipline';

  @override
  String get critical => 'Critical';

  @override
  String get mostCommonRemarks => 'Most common remarks';

  @override
  String get noBehaviourRemarks => 'No behaviour remarks this month 🎉';

  @override
  String get noBehaviourGraded => 'No behaviour recorded this month yet.';

  @override
  String get thisMonth => 'This month';

  @override
  String get pastMonths => 'Past months';

  @override
  String mistakesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mistakes',
      one: 'mistake',
    );
    return '$_temp0';
  }

  @override
  String get noMistakesMessage => 'No mistakes this month. Keep it up!';

  @override
  String get thresholdCall => 'Call';

  @override
  String get thresholdMeeting => 'Meeting';

  @override
  String thresholdAt(String label, int count) {
    return '$label at $count';
  }

  @override
  String get thresholdReview => 'Review';

  @override
  String thresholdSemantics(int value, int call, int meeting, int review) {
    return '$value mistakes. The academy calls at $call, meets you at $meeting and reviews at $review.';
  }

  @override
  String stepDone(String step) {
    return '$step done';
  }

  @override
  String stepDoneOn(String step, String date) {
    return '$step done on $date';
  }

  @override
  String stepPending(String step) {
    return '$step pending';
  }

  @override
  String get latePermissions => 'Late permissions';

  @override
  String get disciplinePermissions => 'Permissions';

  @override
  String get disciplineFooter =>
      'The academy counts test, study and behaviour mistakes each month so that we can help early, together.';

  @override
  String get dueNow => 'Due now';

  @override
  String get scholarship => 'Scholarship';

  @override
  String get payAtOffice => 'Pay at the academy office';

  @override
  String get nextDue => 'Next due';

  @override
  String onDate(String date) {
    return 'on $date';
  }

  @override
  String get totalPaid => 'Total paid';

  @override
  String get monthlyFee => 'Monthly fee';

  @override
  String get dueDay => 'Due date';

  @override
  String dueOnDay(String day) {
    return 'Due on the $day of every month';
  }

  @override
  String get academicYear => 'Academic year';

  @override
  String get yearlyPlan => 'Yearly plan';

  @override
  String get planAmount => 'Plan amount';

  @override
  String get feesGroupDue => 'Due';

  @override
  String get feesGroupPaid => 'Paid';

  @override
  String get feesGroupUpcoming => 'Upcoming';

  @override
  String get noFeeMonths => 'No fee months for this academic year yet.';

  @override
  String get feePaid => 'Paid';

  @override
  String get feeCoveredByStart => 'Covered by starting payment';

  @override
  String get feeRefunded => 'Refunded';

  @override
  String get feeNoFee => 'No fee';

  @override
  String get feeUpcoming => 'Upcoming';

  @override
  String get feePartial => 'Partially paid';

  @override
  String get feeOverdue => 'Overdue';

  @override
  String get feeDueToday => 'Due today';

  @override
  String paidOn(String date) {
    return 'Paid on $date';
  }

  @override
  String dueOn(String date) {
    return 'Due on $date';
  }

  @override
  String paidAmount(String amount) {
    return '$amount paid';
  }

  @override
  String discountAmount(String amount) {
    return '$amount discount';
  }

  @override
  String ofAmount(String amount) {
    return 'of $amount';
  }

  @override
  String get receipts => 'Receipts';

  @override
  String receiptsFor(String name) {
    return '$name\'s receipts';
  }

  @override
  String get noReceipts => 'No receipts yet.';

  @override
  String receiptNo(String number) {
    return 'Receipt $number';
  }

  @override
  String forMonths(String months) {
    return 'For $months';
  }

  @override
  String get downloadReceipt => 'Download receipt';

  @override
  String get receiptSaved => 'Receipt downloaded';

  @override
  String get receiptNotAvailable => 'Receipt not available.';

  @override
  String get noPdfViewer =>
      'No app on this phone can open PDFs. Use Share instead.';

  @override
  String get temporaryBatch => 'Temporary batch';

  @override
  String get classTimings => 'Class timings';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String ageYears(String age) {
    return '$age years';
  }

  @override
  String get bloodGroup => 'Blood group';

  @override
  String get school => 'School';

  @override
  String get group => 'Group';

  @override
  String get admissionDate => 'Admission date';

  @override
  String get address => 'Address';

  @override
  String get skills => 'Skills';

  @override
  String get achievements => 'Achievements';

  @override
  String get contactsOnFile => 'Contacts on file';

  @override
  String signedInAs(String mobile) {
    return 'Signed in as $mobile';
  }

  @override
  String get linkedChildren => 'Linked children';

  @override
  String get language => 'Language';

  @override
  String get notifications => 'Notifications';

  @override
  String get reachedHomeReminder => 'Reached Home reminder';

  @override
  String get reachedHomeReminderHint =>
      'A reminder each evening after tuition ends';

  @override
  String get signedInDevices => 'Signed-in devices';

  @override
  String get thisDevice => 'This device';

  @override
  String get unknownDevice => 'Unknown device';

  @override
  String lastActive(String when) {
    return 'Last active $when';
  }

  @override
  String get signOutAllDevices => 'Sign out of all devices';

  @override
  String get signOutAll => 'Sign out all';

  @override
  String get signOutAllConfirm =>
      'Every phone signed in with this number, including this one, will be signed out. Use this if a phone is lost.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get appVersion => 'App version';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmBody =>
      'You will need your mobile number and password to sign in again.';

  @override
  String gradeLabel(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'excellent': 'Winning Mode',
      'veryGood': 'Hardworking Mode',
      'good': 'Improving Mode',
      'needsImprovement': 'Distraction Mode',
      'critical': 'Danger Mode',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String gradeRange(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'excellent': '91% to 100%',
      'veryGood': '81% to 90%',
      'good': '71% to 80%',
      'needsImprovement': '61% to 70%',
      'critical': '60% & below',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String disciplineHeadline(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'excellent': 'Excellent Discipline!',
      'veryGood': 'Good Discipline!',
      'good': 'More Discipline Required!',
      'needsImprovement': 'Focus on Discipline and Studies!',
      'critical': 'Immediate Parent Attention Needed!',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String feedbackAttendance(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'excellent': 'Your child\'s attendance is excellent. Keep it up!',
      'veryGood':
          'Your child has good attendance. Encourage them to maintain 100%.',
      'good': 'Your child\'s attendance needs some improvement. Kindly ensure regular attendance.',
      'needsImprovement': 'Your child is missing several classes. Please ensure regular attendance without unnecessary leave.',
      'critical': 'Your child\'s attendance is very low. Kindly take immediate steps to improve attendance.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String feedbackStudy(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'excellent': 'Your child is studying very well. If they continue the same effort, they can score excellent marks in the exams. Keep it up!',
      'veryGood': 'Your child is studying well and has the ability to score even higher marks. With a little more hard work, they can become a top scorer.',
      'good': 'Your child needs to work harder. Many portions are still not completed. Daily revision is very important. Please encourage your child to study regularly from the beginning of next month.',
      'needsImprovement': 'Your child is studying at an average level. They need to concentrate more on studies, practise spellings and revise lessons properly at home. Regular hard work and avoiding unnecessary distractions will help them score better marks.',
      'critical': 'Your child needs more attention in studies. Please focus on one-mark questions and regular practice. Following a proper daily study schedule can help your child improve and pass the exams.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String feedbackTests(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'excellent': 'All tests are performed extremely well. Keep maintaining the same hard work and consistency. Also, focus on neat handwriting and answer presentation.',
      'veryGood': 'Tests are performed well, but marks are low in a few tests. Revise well before every test to score full marks. Avoid writing short answers and write answers according to the marks given.',
      'good': 'Full marks are not scored in all subjects. Only a limited number of questions are prepared for the tests. Study the complete test portions properly. This will help to perform better in tests and score good marks in exams.',
      'needsImprovement': 'Your child is just managing to pass the tests. Practise difficult words by writing them. Study and practise all the questions given in the daily schedule. Consistent hard work is necessary to improve marks.',
      'critical': 'Better use of study time can help to score much higher marks. Read the questions, learn the answers, revise them thoroughly and practise writing them at least once. Daily hard work and regular practice are essential for improvement.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String feedbackDiscipline(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'excellent': 'Your child is maintaining good discipline. With this positive behaviour and continued focus on studies, there is a great opportunity to score high marks in the exams. Keep it up!',
      'veryGood': 'A few discipline mistakes are affecting your child\'s overall performance. Maintaining 100% discipline will help your child concentrate better on studies and achieve higher marks.',
      'good': 'Discipline mistakes are affecting your child\'s marks. If your child maintains 100% discipline, they can focus completely on studies and improve their academic performance.',
      'needsImprovement': 'Discipline mistakes are affecting your child\'s concentration. Kindly monitor whether your child is studying properly at home or spending time on unnecessary activities. Avoiding discipline mistakes and focusing on studies are important to score better marks.',
      'critical': 'Your child is getting distracted, which is leading to frequent discipline mistakes. Kindly monitor your child at home and encourage them to concentrate more on studies. Reducing discipline mistakes is very important to improve study performance. If these mistakes continue, exam marks may be seriously affected.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get attendanceFeedbackTitle => 'Attendance';

  @override
  String get studyFeedbackTitle => 'Study performance';

  @override
  String get testsFeedbackTitle => 'Test performance';

  @override
  String get disciplineFeedbackTitle => 'Discipline';

  @override
  String get gradeScaleButton => 'How is this rated?';

  @override
  String gradeScaleTitle(String area) {
    return '$area feedback';
  }

  @override
  String get gradeScaleFooter =>
      'BB Academy – Together, let\'s help every child succeed!';

  @override
  String get gradeYourChild => 'Your child';

  @override
  String get gradeNoData => 'Not enough records this month to rate.';

  @override
  String get averageMarks => 'Average marks';

  @override
  String get goodDaysShare => 'Well-behaved days';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get todayOverview => 'Today at a glance';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get pickDay => 'Pick a day';

  @override
  String get quickLinks => 'Shortcuts';

  @override
  String callContact(String name) {
    return 'Call $name';
  }

  @override
  String get aboutStudent => 'About';

  @override
  String heroSubtitle(String name) {
    return 'Here is $name\'s day at the academy.';
  }

  @override
  String get heroSubtitleAll => 'Here is your children\'s day at the academy.';

  @override
  String get exploreSections => 'Explore';

  @override
  String get exploreAttendance => 'Attendance Performance';

  @override
  String get exploreStudy => 'Study Performance';

  @override
  String get exploreTests => 'Test Performance';

  @override
  String get exploreBehaviour => 'Discipline';

  @override
  String get exploreDiscipline => 'Critical Mistakes';

  @override
  String get journeyStarted => 'Class started';

  @override
  String get journeyEnded => 'Class ended';

  @override
  String get journeyHome => 'Home';

  @override
  String journeySemantics(String start, String end, String home) {
    return 'Class started $start, class ended $end, home $home.';
  }

  @override
  String get journeyNotYet => 'not yet';

  @override
  String get feesYearPaid => 'Year paid';

  @override
  String feesYearPaidSemantics(String percent) {
    return '$percent of this year\'s fees paid';
  }

  @override
  String get feesAllPaidNote => 'Nothing to pay right now. Thank you!';

  @override
  String get gpsSettling => 'Improving accuracy…';

  @override
  String get gpsAccuracyLabel => 'GPS accuracy';

  @override
  String feesNextDueNote(String date) {
    return 'Nothing to pay now. Next due on $date.';
  }

  @override
  String get rhStatusWaiting => 'Waiting for you';

  @override
  String get rhStatusOverdue => 'Running late';

  @override
  String get rhStatusLocked => 'Opens after class';

  @override
  String get rhStatusSafe => 'Home safe';

  @override
  String get rhStatusQuiet => 'No check today';

  @override
  String get classRank => 'Class rank';

  @override
  String get rankThisMonth => 'This month';

  @override
  String rankOutOf(int count) {
    return 'of $count students';
  }

  @override
  String rankGroup(String standard, String batch) {
    return '$standard · Batch $batch';
  }

  @override
  String rankAmongBoys(int rank, int count) {
    return 'Rank $rank of $count among boys';
  }

  @override
  String rankAmongGirls(int rank, int count) {
    return 'Rank $rank of $count among girls';
  }

  @override
  String get rankMarks => 'Test marks';

  @override
  String rankNextGoal(String points, int rank) {
    return 'Only $points more points to reach rank $rank';
  }

  @override
  String rankNextGoalBody(String name) {
    return 'A little more effort in the next tests can move $name up.';
  }

  @override
  String get rankTopOfClass => 'Top of the class!';

  @override
  String rankTopOfClassBody(String name) {
    return '$name has the most points in the batch. Keep it up!';
  }

  @override
  String rankBehindTopper(String points) {
    return '$points points behind the first rank';
  }

  @override
  String get rankFirst => 'First rank';

  @override
  String get rankTopBoy => 'Top boy';

  @override
  String get rankTopGirl => 'Top girl';

  @override
  String get rankToppers => 'Class toppers';

  @override
  String get rankYourChild => 'Your child';

  @override
  String get rankNotRanked => 'Not ranked yet';

  @override
  String get rankNoToppers => 'No toppers yet for this period.';

  @override
  String get rankHowItWorks =>
      'Points = Study (Excellent 10, Completed 5) + test marks − 10 for each discipline mistake (−1 when parents were informed) − 100 for each critical mistake. Students who skipped a test or study, or studied other portions, still get a rank but can\'t be the winner.';

  @override
  String rankTeaser(int rank, int count) {
    return 'Rank $rank of $count';
  }

  @override
  String get rankTeaserHint =>
      'See where your child stands and who tops the class';

  @override
  String get rankThisWeek => 'This week';

  @override
  String get rankPoints => 'Points';

  @override
  String rankPointsValue(String points) {
    return '$points pts';
  }

  @override
  String get rankShowingLastWeek =>
      'Nothing is graded yet this week, so this is last week\'s rank.';

  @override
  String get rankPreviousWeek => 'Previous week';

  @override
  String get rankNextWeek => 'Next week';

  @override
  String rankChooseWeek(String label) {
    return 'Week of $label. Choose another week';
  }

  @override
  String rankBreakdownTitle(String name) {
    return 'How $name\'s points add up';
  }

  @override
  String get rankStudyRow => 'Study';

  @override
  String rankStudyDetail(int excellent, int completed) {
    return '$excellent excellent × 10 · $completed completed × 5';
  }

  @override
  String get rankTestRow => 'Test marks';

  @override
  String get rankDisciplineRow => 'Discipline mistakes';

  @override
  String rankDisciplineDetail(int count) {
    return '$count × −10';
  }

  @override
  String rankDisciplineInformedDetail(int count, int informed) {
    return '$count × −10 · $informed parents informed × −1';
  }

  @override
  String get rankCriticalRow => 'Critical mistakes';

  @override
  String rankCriticalDetail(int count) {
    return '$count × −100';
  }

  @override
  String get rankTotalPoints => 'Total points';

  @override
  String get rankNotEligibleTitle => 'Can\'t be the winner this time';

  @override
  String rankDisciplineInformedOnly(int informed) {
    return '$informed parents informed × −1';
  }

  @override
  String get happyBirthday => 'Happy Birthday!';

  @override
  String birthdayGreetingTitle(String name) {
    return 'Happy Birthday, $name!';
  }

  @override
  String birthdayGreetingBody(String name) {
    return 'Wishing $name a joyful year full of learning, laughter and success. From all of us at the academy.';
  }

  @override
  String birthdayBannerNote(String name) {
    return '$name turns a year wiser today. Tap to celebrate again.';
  }

  @override
  String get birthdayThanks => 'Thank you!';

  @override
  String get birthdayToday => 'Birthday today';

  @override
  String get birthdayTomorrow => 'Birthday tomorrow';

  @override
  String birthdayInDays(int days) {
    return 'Birthday in $days days';
  }

  @override
  String get parentMeetingTitle => 'Please meet the staff';

  @override
  String parentMeetingBody(String name) {
    return 'The academy has asked to meet you about $name. This stays on Home until you have met the staff.';
  }

  @override
  String parentMeetingMistakes(String month, String list) {
    return '$month: $list mistakes';
  }

  @override
  String parentMeetingCategoryCount(int count, String category) {
    return '$count $category';
  }

  @override
  String parentMeetingAttendance(String month, int count) {
    return '$month: absent or late on $count days';
  }

  @override
  String parentMeetingInformed(String date) {
    return 'Informed on $date';
  }

  @override
  String paidLateDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Paid $count days late',
      one: 'Paid 1 day late',
    );
    return '$_temp0';
  }

  @override
  String overdueByDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Overdue by $count days',
      one: 'Overdue by 1 day',
    );
    return '$_temp0';
  }

  @override
  String feeDueBannerTitle(String name) {
    return '$name\'s fees need to be paid';
  }

  @override
  String get feeDueTodayNote => 'Due today.';

  @override
  String feesWasDueOn(String date) {
    return 'Was due on $date.';
  }

  @override
  String get payNow => 'Pay now';

  @override
  String get payInAdvance => 'Pay in advance';

  @override
  String get payFeesTitle => 'Pay fees';

  @override
  String get payChooseMonths => 'Months are paid in order, oldest first.';

  @override
  String get payYearlyBalance => 'Yearly plan balance';

  @override
  String get payTotal => 'Total';

  @override
  String payAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get paySecureNote =>
      'Secured by Razorpay: UPI, cards and net banking. Your receipt is issued as soon as the payment goes through.';

  @override
  String get payOrAtOffice => 'Pay online, or at the academy office.';

  @override
  String get paySuccessTitle => 'Payment successful';

  @override
  String paySuccessBody(String amount) {
    return '$amount paid. Your receipt is ready.';
  }

  @override
  String get payReceivedTitle => 'Payment received';

  @override
  String payReceivedBody(String amount) {
    return '$amount has reached us. Your receipt will appear under Receipts shortly. Please do not pay again.';
  }

  @override
  String payReceivedOfficeBody(String amount) {
    return '$amount has reached us. The academy office will issue your receipt. Please do not pay again.';
  }

  @override
  String get payFailed => 'The payment did not go through. Please try again.';

  @override
  String get payCancelled => 'Payment cancelled.';

  @override
  String get payAdvanceTag => 'Advance';

  @override
  String get holidaysTitle => 'Holidays announced';

  @override
  String holidaysBody(String name) {
    return 'No class for $name on these days.';
  }

  @override
  String get holidayToday => 'Today';

  @override
  String get holidayTomorrow => 'Tomorrow';

  @override
  String holidayInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String holidayDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String holidayLeave(String name) {
    return 'Leave for $name';
  }

  @override
  String get holidayTypeRain => 'Rain holiday';

  @override
  String get holidayTypeGovernment => 'Government holiday';

  @override
  String get holidayTypeSchool => 'School holiday';

  @override
  String get holidayTypeEmergency => 'Emergency holiday';

  @override
  String get holidayTypeMeeting => 'Staff meeting';

  @override
  String get holidayTypeOther => 'Holiday';

  @override
  String get awayEyebrow => 'A note from the academy';

  @override
  String awayDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days away',
      one: '1 day away',
    );
    return '$_temp0';
  }

  @override
  String get awayYourChild => 'your child';

  @override
  String awayTitle(String name) {
    return 'You missed caring for $name';
  }

  @override
  String awayBody(String name) {
    return 'You have not opened the app for over a week. Check on $name every day: attendance, tests, behaviour and whether they reached home safely.';
  }

  @override
  String get awayCheckNow => 'See today\'s update';

  @override
  String get awayLater => 'Later';

  @override
  String get lateDaysLabel => 'Late days';

  @override
  String get longestTimeToHome => 'Longest time to get home';

  @override
  String lateRule(int minutes) {
    return 'Late means home more than $minutes min after class ended.';
  }

  @override
  String get onTimeLabel => 'On time';

  @override
  String get timeToHomeChartTitle => 'Minutes to get home after class';

  @override
  String timeToHomeChartSemantics(int late, int total) {
    return '$late of $total days were late.';
  }

  @override
  String filterAllDays(int count) {
    return 'All days ($count)';
  }

  @override
  String filterLateDays(int count) {
    return 'Late ($count)';
  }

  @override
  String get noLateDaysThisMonth => 'No late days this month.';

  @override
  String get locVoiceNote => 'Voice note';

  @override
  String get voiceNoteAction => 'Record voice note';

  @override
  String voiceNoteOffer(String name) {
    return 'Is $name at a relative\'s house, or is your phone not at home? Record a short voice note instead and it will count as reached home.';
  }

  @override
  String get voiceNoteTitle => 'Not at home?';

  @override
  String voiceNoteBody(String name) {
    return 'Record a short message saying where $name is, for example \"At our relative\'s house in Anna Nagar.\" The academy will count it as reached home.';
  }

  @override
  String get voiceNoteTapToRecord => 'Tap the mic to start recording';

  @override
  String get voiceNoteTapToStop => 'Tap to stop';

  @override
  String get voiceNoteSend => 'Send as Reached Home';

  @override
  String get voiceNoteRecordAgain => 'Record again';

  @override
  String get voiceNotePlay => 'Play';

  @override
  String get voiceNotePause => 'Pause';

  @override
  String get voiceNoteTooShort =>
      'That was too short. Tap the mic and speak for a few seconds.';

  @override
  String get voiceNoteRecordFailed => 'Couldn\'t record. Please try again.';

  @override
  String get voiceNoteMicNeeded =>
      'Allow microphone access for this app to record a voice note.';

  @override
  String voiceNoteSentSnack(String name) {
    return 'Voice note sent. $name is marked as reached home.';
  }

  @override
  String get exploreHomework => 'Homework';

  @override
  String get homeworkTitle => 'Homework';

  @override
  String homeworkPendingFor(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count homework to do for $name',
      one: '1 homework to do for $name',
    );
    return '$_temp0';
  }

  @override
  String homeworkMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more',
      one: '+1 more',
    );
    return '$_temp0';
  }

  @override
  String get homeworkToDo => 'To do';

  @override
  String get homeworkNonePending => 'No homework pending 🎉';

  @override
  String get homeworkGiven => 'Homework given';

  @override
  String get homeworkNoneThisMonth => 'No homework given this month';

  @override
  String get homeworkDueToday => 'Due today';

  @override
  String get homeworkDueTomorrow => 'Due tomorrow';

  @override
  String get homeworkPastDue => 'Past due date';

  @override
  String homeworkDueOn(String date) {
    return 'Due $date';
  }
}
