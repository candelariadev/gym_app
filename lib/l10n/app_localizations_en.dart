// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get bodySummaryWeight => 'Body weight';

  @override
  String get bodySummaryTab => 'Summary';

  @override
  String get bodyMetricsTab => 'Metrics';

  @override
  String get bodyMonthChange => 'Monthly change';

  @override
  String get bodyFirstRecord =>
      'First measurement this month. Add another to compare changes.';

  @override
  String get bodyFatShort => 'Estimated body fat';

  @override
  String bodyPoints(String value) {
    return '$value pp';
  }

  @override
  String get bodyRecords => 'Monthly records';

  @override
  String get bodyOpenMetrics => 'Go to Metrics';

  @override
  String bodyComparisonDates(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String get bodyRecorded => 'Measurement recorded';

  @override
  String get bodyTitle => 'Body measurements';

  @override
  String get bodyDescription => 'Weight, skinfolds and changes by date';

  @override
  String get bodyLoadError => 'Could not load your measurement calendar.';

  @override
  String get bodyEmptyDay => 'No measurement for this day yet.';

  @override
  String get bodyEmptyMonth => 'No measurements this month yet.';

  @override
  String get bodyNoEstimate => 'No body fat estimate';

  @override
  String get bodyOutside =>
      'Measurements saved. Outside the estimation range for this method.';

  @override
  String bodyEstimated(String value) {
    return 'Estimated body fat · $value%';
  }

  @override
  String get bodyMethodNote =>
      'Jackson–Pollock three-site estimate with Siri conversion. Ages 18–61 for men or 18–55 for women, with a skinfold sum up to 120 mm.';

  @override
  String bodySite(String site) {
    String _temp0 = intl.Intl.selectLogic(site, {
      'CHEST': 'Chest',
      'ABDOMEN': 'Abdomen',
      'THIGH': 'Anterior thigh',
      'TRICEPS': 'Triceps',
      'SUPRAILIAC': 'Suprailiac',
      'GLUTEAL': 'Gluteal',
      'FLANK': 'Flank',
      'ADDUCTOR': 'Adductor',
      'other': 'Skinfold',
    });
    return '$_temp0';
  }

  @override
  String get bodyAdd => 'Add measurement';

  @override
  String get bodyEdit => 'Edit measurement';

  @override
  String get bodySave => 'Save measurement';

  @override
  String get bodyWeight => 'Weight (kg)';

  @override
  String get bodyAge => 'Age on measurement date (years)';

  @override
  String get bodyProtocol => 'Recording method';

  @override
  String bodyProtocolName(String protocol) {
    String _temp0 = intl.Intl.selectLogic(protocol, {
      'JP3_MEN': 'Three sites · men',
      'JP3_WOMEN': 'Three sites · women',
      'other': 'Track only',
    });
    return '$_temp0';
  }

  @override
  String get bodyOptional => 'Other skinfolds (optional)';

  @override
  String bodyInvalid(int max) {
    return 'Enter a value greater than zero and up to $max.';
  }

  @override
  String get bodyConflict =>
      'This measurement changed on another device. Reload it to edit the current version.';

  @override
  String get bodyReload => 'Reload current version';

  @override
  String get bodyMonthlyLimitReached =>
      'The measurement limit for that month has been reached. You can edit an existing entry.';

  @override
  String get bodyRetryAccess => 'Retry access to measurements';

  @override
  String get bodySaveError =>
      'Could not save. Check your connection and try again.';

  @override
  String get trainingTourTitle => 'Routine walkthrough';

  @override
  String tourStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String tourPrescription(int sets, String reps) {
    return '$sets sets · $reps reps';
  }

  @override
  String get tourYourRoutine => 'In your routine';

  @override
  String get tourPrevious => 'Previous';

  @override
  String get tourNext => 'Next';

  @override
  String get tourFinish => 'Return to routine';

  @override
  String get tourEmpty => 'The walkthrough is not available yet.';

  @override
  String get tourLoadError =>
      'The walkthrough could not load. You can return to your routine or try again.';

  @override
  String get routineCalcReference => 'Reference 1RM';

  @override
  String get routineCalcVolume => 'Weekly volume';

  @override
  String get routineCalcVolumeHint =>
      'Equivalent sets per muscle, with one session per scheduled day.';

  @override
  String routineCalcUnknown(int count) {
    return '$count sets have no coefficient and are excluded from the breakdown.';
  }

  @override
  String get routineCalcLoadError =>
      'Unable to load. Check your connection and try again.';

  @override
  String get routineCalcRetry => 'Retry';

  @override
  String routineCalcMuscle(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'quads': 'Quads',
      'hamstrings': 'Hamstrings',
      'glutes': 'Glutes',
      'chest': 'Chest',
      'shoulders': 'Shoulders',
      'back': 'Back',
      'rearDelts': 'Rear delts',
      'traps': 'Traps',
      'biceps': 'Biceps',
      'triceps': 'Triceps',
      'calves': 'Calves',
      'abs': 'Abs',
      'forearms': 'Forearms',
      'adductors': 'Adductors',
      'abductors': 'Abductors',
      'neck': 'Neck',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get routineMusclesSubtitle => 'Weekly sets by primary muscle';

  @override
  String get routineMusclesFront => 'Front of the body';

  @override
  String get routineMusclesBack => 'Back of the body';

  @override
  String get routineMusclesLoading => 'Loading the routine\'s muscles…';

  @override
  String get routineMusclesUnavailable =>
      'Couldn\'t load this routine\'s muscles. Check your connection and try again.';

  @override
  String get routineMusclesUnclassified =>
      'The catalog doesn\'t say which muscles these exercises work.';

  @override
  String routineMusclesPartial(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count exercises aren\'t shown here because their primary muscle is missing.',
      one:
          '1 exercise isn\'t shown here because its primary muscle is missing.',
    );
    return '$_temp0';
  }

  @override
  String routineMuscleSets(String muscle, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$muscle: $_temp0';
  }

  @override
  String routineMusclesRange(int min, int max) {
    return '$min–$max sets';
  }

  @override
  String routineMusclesRangeFrom(int min) {
    return '$min or more sets';
  }

  @override
  String get routineCalcLoad => 'Calculate loads';

  @override
  String get routineCalcPercent => 'Starting percentage of 1RM';

  @override
  String get routineCalcStep => 'Change per set (percentage points)';

  @override
  String get routineCalcHint =>
      'Use 0 to repeat the load or a negative number to reduce it.';

  @override
  String get routineCalcRange =>
      'Check the reference and the percentages for the sets.';

  @override
  String get routineCalcSubmit => 'Calculate';

  @override
  String get exercisePeriodRecords => 'Exercise records for this period';

  @override
  String get kilogramSymbol => 'kg';

  @override
  String formattedKilograms(String weight) {
    return '$weight kg';
  }

  @override
  String get weightUnitLabel => 'Weight unit';

  @override
  String currentTrainingStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Current streak: $count days',
      one: 'Current streak: 1 day',
    );
    return '$_temp0';
  }

  @override
  String get plannedRestDay => 'Scheduled rest';

  @override
  String get periodSummary => 'Period summary';

  @override
  String get periodBest => 'Heaviest lift in this period';

  @override
  String calendarMonthSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count training days this month',
      one: '1 training day this month',
      zero: 'No training days this month',
    );
    return '$_temp0';
  }

  @override
  String setsProgressCount(int done, int total) {
    return '$done of $total sets';
  }

  @override
  String inboxUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread notifications',
      one: '1 unread notification',
      zero: 'All caught up',
    );
    return '$_temp0';
  }

  @override
  String get inboxMarkAll => 'Mark all as read';

  @override
  String get inboxEarlier => 'Earlier';

  @override
  String get inboxThisWeek => 'This week';

  @override
  String get inboxToday => 'Today';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceSystem => 'Use system theme';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get recentTrainingWeek => 'Last 7 days';

  @override
  String get trainNavigation => 'Train';

  @override
  String get progressNavigation => 'Progress';

  @override
  String get activityDayEmpty => 'No workout recorded';

  @override
  String get activityDayCompleted => 'Workout completed';

  @override
  String get accountUsername => 'GymSAS username';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyOpenError => 'The privacy policy could not be opened.';

  @override
  String get accountDeletionTitle => 'Delete my account';

  @override
  String get accountDeletionExplanation =>
      'Request deletion of your Gymzas account and data. It may take up to 30 days. If you have a subscription, cancel it in the store where you purchased it.';

  @override
  String get accountDeletionConfirm => 'Request deletion';

  @override
  String accountDeletionSent(String reference) {
    return 'Request received. Reference: $reference.';
  }

  @override
  String get accountDeletionError =>
      'Your request could not be received. Try again.';

  @override
  String get requiredPasswordTitle => 'Update your password';

  @override
  String get requiredPasswordIntro =>
      'Choose a new password to continue to Gymzas.';

  @override
  String get requiredPasswordNew => 'New password';

  @override
  String get requiredPasswordConfirm => 'Confirm your password';

  @override
  String get requiredPasswordSave => 'Save password';

  @override
  String get requiredPasswordBack => 'Back to sign in';

  @override
  String get requiredPasswordPolicy =>
      'Use at least 8 characters, a number and a symbol. The limit is 72 bytes.';

  @override
  String get requiredPasswordMismatch => 'The passwords do not match.';

  @override
  String get requiredPasswordSaved =>
      'Password updated. Sign in with your new password.';

  @override
  String get requiredPasswordExpired =>
      'Your temporary access expired. Sign in again.';

  @override
  String get requiredPasswordInvalid =>
      'Choose a different password that meets the requirements.';

  @override
  String get requiredPasswordSaveError =>
      'We could not save your password. Try again.';

  @override
  String get ownPasswordTitle => 'Change my password';

  @override
  String get ownPasswordIntro =>
      'After saving, sign in with your new password.';

  @override
  String get ownPasswordCurrent => 'Current password';

  @override
  String get ownPasswordInvalid =>
      'Check your current password and choose a different new password.';

  @override
  String get ownPasswordSessionExpired =>
      'Your session expired. Sign in again to change your password.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get routineAssignmentInvalid =>
      'Could not save the routine. Try again.';

  @override
  String routinePlanDayLimit(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: 'Your plan allows up to $limit days per week in each routine.',
      one: 'Your plan allows up to 1 day per week in each routine.',
    );
    return '$_temp0';
  }

  @override
  String get routineStartDateInPast =>
      'Choose a start date that is today or later.';

  @override
  String get routineStartDateRequired => 'Choose a start date for the routine.';

  @override
  String get routineTrainingDayRequired => 'Select at least one training day.';

  @override
  String get routineExercisePerDayRequired =>
      'Add an exercise to each training day that is empty.';

  @override
  String routineExercisePerDayMaximum(int maximum) {
    return 'Each day allows up to $maximum exercises. Remove the extra exercises.';
  }

  @override
  String get routineExerciseUnavailable =>
      'An exercise is no longer available. Replace it from the exercise library.';

  @override
  String get routineSelectedMethodUnavailable =>
      'A selected method is no longer available. Change or remove it to save the routine.';

  @override
  String get routineSelectedMethodSettingsInvalid =>
      'Check the method settings and linked exercises, or remove the method to save the routine.';

  @override
  String get routineSetTargetsInvalid =>
      'Check the reps, loads and order in the set configuration.';

  @override
  String get routineAssignmentAuth => 'Your session expired. Sign in again.';

  @override
  String get routineAssignmentForbidden =>
      'You do not have permission to assign this routine.';

  @override
  String get routineAssignmentConflict =>
      'The routine changed or already exists. Refresh and try again.';

  @override
  String get routineAssignmentQuota =>
      'You reached your plan\'s routine limit.';

  @override
  String get routineAssignmentNetwork =>
      'Could not connect to the service. Try again.';

  @override
  String get routineAssignmentError => 'Could not assign the routine.';

  @override
  String get routineAssignmentMissing =>
      'Create a routine before assigning it.';

  @override
  String get routineAssignmentNoClients =>
      'There are no active clients to assign.';

  @override
  String routineTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count training days',
      one: '1 training day',
    );
    return '$_temp0';
  }

  @override
  String get pushRemovalPending =>
      'Server deactivation pending. It will retry when this account is connected.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsDescription =>
      'Device permissions and request status';

  @override
  String get notificationQuotaTitle => 'Notification quota';

  @override
  String get notificationQuotaLoading => 'Checking quota…';

  @override
  String get notificationQuotaUnavailable =>
      'Quota could not be checked. Refresh before confirming.';

  @override
  String get notificationQuotaDisabled =>
      'Notifications are not enabled for this plan.';

  @override
  String get notificationQuotaUnlimited =>
      'Unlimited notifications. The server will revalidate access.';

  @override
  String notificationQuotaRemaining(int remaining, int reserved) {
    return 'Available: $remaining. Reserved: $reserved.';
  }

  @override
  String get notificationQuotaStale =>
      'Saved quota, not checked now. It will be revalidated when connected.';

  @override
  String notificationQuotaReset(String date) {
    return 'Quota resets: $date UTC';
  }

  @override
  String get notificationQuotaExhausted =>
      'No notifications remain for this period.';

  @override
  String get notificationRefresh => 'Refresh status and quota';

  @override
  String get notificationNotifyClient => 'Notify the client';

  @override
  String get notificationConfirmTitle => 'Notify the client?';

  @override
  String get notificationConfirmBody =>
      'The routine is already confirmed on the server. If offline, we will save your decision and submit it when connected, revalidating access and quota.';

  @override
  String get notificationConfirm => 'Confirm notification';

  @override
  String get notificationCancel => 'Not now';

  @override
  String get notificationReady =>
      'Routine confirmed on the server. No notification has been requested.';

  @override
  String get notificationQueued =>
      'Decision saved on this device; waiting for server confirmation.';

  @override
  String notificationPending(String brandName) {
    return 'Request accepted by $brandName; push pending.';
  }

  @override
  String get notificationProcessing => 'The server is processing the push.';

  @override
  String get notificationAccepted =>
      'Accepted by the push provider. This does not confirm delivery or reading.';

  @override
  String get notificationFailed =>
      'The push definitively failed. The routine remains available.';

  @override
  String get notificationUncertain =>
      'Uncertain result. Quota stays reserved; it will not be resent automatically.';

  @override
  String get notificationNoDevices =>
      'The client has no devices registered to receive notifications.';

  @override
  String get notificationRetry => 'Retry the same request';

  @override
  String get notificationRiskTitle => 'The client could receive a duplicate';

  @override
  String get notificationRiskBody =>
      'The provider may have accepted the previous push. This retry requires your confirmation and keeps the same request and quota reservation.';

  @override
  String get notificationHistoryEmpty =>
      'Confirmed routines and their notifications will appear here.';

  @override
  String get notificationErrorNetwork =>
      'Cannot connect to the service. Your decision remains saved.';

  @override
  String get notificationErrorAuth =>
      'Sign in again to send or check notifications.';

  @override
  String get notificationErrorForbidden =>
      'You cannot access this request or the subscription is inactive.';

  @override
  String get notificationErrorConflict =>
      'The server does not allow this retry. Refresh and review the request.';

  @override
  String get notificationErrorStorage =>
      'Could not save on the device. No new push has been confirmed.';

  @override
  String get notificationErrorContentBlocked =>
      'The notification was blocked because it contains offensive language. If this happens again, your subscription will be cancelled.';

  @override
  String get notificationErrorGeneric =>
      'The notification operation could not be completed. The routine is unchanged.';

  @override
  String get pushDeviceTitle => 'Receive notifications on this device';

  @override
  String get pushEnable => 'Enable notifications';

  @override
  String get pushDisable => 'Disable on this device';

  @override
  String get pushDisabled =>
      'Disabled. You can still use your routines offline.';

  @override
  String get pushRegistered => 'Device registered for this account.';

  @override
  String get pushRegistering => 'Registering device…';

  @override
  String get pushWaiting =>
      'Permission granted. Registration pending; it will retry when connected.';

  @override
  String get pushDenied =>
      'Permission denied. Enable it in device settings and check again.';

  @override
  String get pushUnsupported =>
      'Push notifications are available on Android and iOS.';

  @override
  String get pushVerifying => 'Checking access to the routine on the server…';

  @override
  String get pushAccessUnavailable =>
      'Access could not be verified. Connect and try again. Your downloaded routines remain available from Home.';

  @override
  String routineAssignmentPartial(int count) {
    return 'Confirmed routines: $count. You can retry pending assignments without repeating completed ones.';
  }

  @override
  String offlinePending(int count) {
    return '$count changes saved on this device, waiting to sync.';
  }

  @override
  String get noInternetLabel => 'No internet connection';

  @override
  String get offlineDisconnected =>
      'Cannot reach the server. Local changes will sync when it reconnects.';

  @override
  String get offlineSyncing => 'Syncing your routines and workouts…';

  @override
  String get offlineAuthRequired =>
      'You can use local data. Sign in again to sync.';

  @override
  String get offlineConflict =>
      'The server rejected a change. It is saved locally; review before retrying.';

  @override
  String get offlineStorageError =>
      'Could not save on this device. Keep the app open and retry.';

  @override
  String get offlineRetry => 'Retry';

  @override
  String get offlineSignIn => 'Sign in';

  @override
  String get emailAccountOpen => 'Continue with email';

  @override
  String get emailAccountCreate => 'Create an individual account';

  @override
  String get emailAccountHaveAccount => 'I already have an account';

  @override
  String get emailAccountAddress => 'Email address';

  @override
  String get emailAccountInvalidAddress =>
      'Enter a complete email address, such as name@gmail.com.';

  @override
  String emailAccountSuggestion(String email) {
    return 'Did you mean $email?';
  }

  @override
  String get emailAccountNotAccepted =>
      'That address cannot receive messages. Check the spelling and do not use temporary addresses.';

  @override
  String get emailAccountLimitReached =>
      'You reached the email limit. You can request 2 password changes every 30 days and 3 verification emails a day. Check your spam folder or write to soporte@gymzas.com.';

  @override
  String get emailAccountPasswordHint => 'Use at least 8 characters.';

  @override
  String get emailAccountWeakPassword =>
      'Choose a stronger password and try again.';

  @override
  String get emailAccountAlreadyInUse =>
      'An account already uses this email. Sign in with your original method.';

  @override
  String get emailAccountVerify =>
      'Open the verification link in your email, then return here to continue.';

  @override
  String get emailAccountVerifyContinue => 'I verified my email';

  @override
  String get emailAccountResendVerification => 'Resend verification';

  @override
  String get emailAccountVerificationSent =>
      'If your email still needs verification, you will receive another link.';

  @override
  String get emailAccountForgotPassword => 'Forgot password';

  @override
  String get emailAccountResetSent =>
      'If an account exists, you will receive a password reset link.';

  @override
  String get emailAccountDeletePending => 'Delete my pending registration';

  @override
  String get emailAccountDeletePendingConfirm =>
      'Your unverified registration will be deleted. You can sign up again later.';

  @override
  String get emailAccountPendingDeleted =>
      'Your pending registration was deleted.';

  @override
  String get emailAccountCompleteProfile => 'Complete your individual account';

  @override
  String get onboardingBackupPasswordLabel => 'GymSAS backup password';

  @override
  String get onboardingBackupPasswordHelp =>
      'Use this for GymSAS username sign-in and the account deletion portal. Choose a password different from your email sign-in password.';

  @override
  String get loginGoogleButton => 'Continue with Google';

  @override
  String get loginLoading => 'Signing in…';

  @override
  String get loginGoogleLoading => 'Connecting to Google…';

  @override
  String get authLoadingMessage =>
      'We are verifying your access. This may take a few moments.';

  @override
  String get onboardingLoading => 'Creating your account…';

  @override
  String get onboardingCreateButton => 'Create individual account';

  @override
  String get sessionRestoring => 'Restoring your session…';

  @override
  String get loadingData => 'Loading information…';

  @override
  String get progressRangeTooLong =>
      'Select at most one year per query; you can select earlier periods covered by your plan.';

  @override
  String get progressSets => 'Completed sets';

  @override
  String get progressRepetitions => 'Repetitions';

  @override
  String get progressWeight => 'Maximum weight (kg)';

  @override
  String get progressVolume => 'Load volume (kg × reps)';

  @override
  String get progressSessions => 'Sessions';

  @override
  String get progressTrainingDays => 'Training days';

  @override
  String get progressDaily => 'Daily';

  @override
  String get progressWeekly => 'Weekly';

  @override
  String get progressMonthly => 'Monthly';

  @override
  String get progressMetric => 'Metric';

  @override
  String get progressExercise => 'Exercise';

  @override
  String get progressAllExercises => 'All exercises';

  @override
  String get progressNoMeasurement => 'No load measurement';

  @override
  String get progressHistoryDenied =>
      'Your subscription does not allow access to this period.';

  @override
  String get progressLoadError =>
      'We could not load your progress. Please try again.';

  @override
  String get progressRetry => 'Retry';

  @override
  String get progressEmpty =>
      'There are no completed sessions in this period yet.';

  @override
  String get progressLegacyWarning =>
      'Some sessions have no recorded sets. They count toward frequency, but their weight and repetitions cannot be recovered.';

  @override
  String get progressDetails => 'View values by period';

  @override
  String get progressUnlimited =>
      'Your plan has unlimited history. Query up to one year at a time.';

  @override
  String progressHistoryMonths(int months) {
    return 'Your plan includes the last $months months of history.';
  }

  @override
  String get progressMetricHelp =>
      'Includes sets marked complete in completed sessions. Volume sums kg × repetitions with a recorded load. Weeks start on Monday; the device\'s current time zone offset is used.';

  @override
  String get progressInvalidSet =>
      'Enter repetitions greater than zero and a valid weight (kg). Leave weight blank if not applicable.';

  @override
  String get progressSaveError =>
      'Could not save on this device. Retry before leaving.';

  @override
  String get progressSaving => 'Saving on this device…';

  @override
  String get appTitle => 'Gymzas';

  @override
  String get loginSubtitle => 'Sign in with your gym credentials.';

  @override
  String get loginSubtitleWithGoogle =>
      'Sign in with your gym credentials or with Google.';

  @override
  String get loginSubtitleWithEmail =>
      'Sign in with your gym credentials or with your email.';

  @override
  String get usernameLabel => 'Username';

  @override
  String get usernameHint => 'your_username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Your password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get roleAutoDetected => 'Your access type is detected automatically.';

  @override
  String get validationUserRequired => 'Enter your username';

  @override
  String validationUserMinLength(int min) {
    return 'The username must contain at least $min characters';
  }

  @override
  String get validationPasswordRequired => 'Enter your password';

  @override
  String validationPasswordMinLength(int min) {
    return 'The password must contain at least $min characters';
  }

  @override
  String get errorConfigMissing => 'The gym configuration is incomplete';

  @override
  String get errorInvalidCredentials => 'Incorrect username or password';

  @override
  String get errorAuthUnavailable => 'The sign-in service is unavailable';

  @override
  String get errorServer => 'The server could not complete the request';

  @override
  String get errorInvalidResponse => 'The server response is invalid';

  @override
  String get errorTimeout => 'The server took too long to respond';

  @override
  String get errorNetwork =>
      'Could not connect to the server. Check your connection.';

  @override
  String get errorInvalidSession => 'The server returned an invalid session';

  @override
  String get errorTenantAccessExpired =>
      'Your gym’s subscription has expired. Contact your gym.';

  @override
  String get errorIncompleteSession =>
      'The server returned an incomplete session';

  @override
  String get errorUnexpected => 'An unexpected error occurred';

  @override
  String get logoutTooltip => 'Sign out';

  @override
  String get trainerRole => 'Trainer';

  @override
  String get advisedRole => 'Client';

  @override
  String get onboardingBirthdateLabel => 'Birthdate';

  @override
  String get onboardingBirthdateRequired => 'Select your birthdate';

  @override
  String get onboardingGenderLabel => 'Sex';

  @override
  String get onboardingGenderRequired => 'Select your sex';

  @override
  String get onboardingGenderMale => 'Male';

  @override
  String get onboardingGenderFemale => 'Female';

  @override
  String get onboardingGenderOther => 'Other';

  @override
  String greeting(String user) {
    return 'Hello, $user';
  }

  @override
  String get quickActionsTitle => 'Quick actions';

  @override
  String get metricUnavailable => '--';

  @override
  String get trainerHeadline =>
      'Manage your clients and prepare their upcoming workouts.';

  @override
  String get trainerActiveClients => 'Active clients';

  @override
  String get trainerAssignedWorkouts => 'Assigned workouts';

  @override
  String get trainerPending => 'Pending';

  @override
  String get trainerClientsAction => 'My clients';

  @override
  String get trainerClientsActionDescription => 'View profiles and progress';

  @override
  String get trainerCreateWorkoutAction => 'Create workout';

  @override
  String get trainerCreateWorkoutActionDescription =>
      'Build and assign a new workout';

  @override
  String get exerciseCatalogAction => 'Exercise catalog';

  @override
  String get exerciseCatalogActionDescription =>
      'Browse exercises by muscle and level';

  @override
  String get advisedHeadline => 'Your workouts and progress in one place.';

  @override
  String get advisedWorkouts => 'Workouts';

  @override
  String get advisedWeeklyStreak => 'Weekly streak';

  @override
  String get advisedProgress => 'Completed sets';

  @override
  String get advisedProgressLatestSession =>
      'Completed sets from your latest logged workout';

  @override
  String get advisedProgressNoData => 'No data';

  @override
  String get todayWorkoutAction => 'Today\'s workout';

  @override
  String get todayWorkoutActionDescription =>
      'View exercises, sets, and repetitions';

  @override
  String get selfCreateRoutineAction => 'Create my routine';

  @override
  String get selfCreateRoutineActionDescription =>
      'Build and save a personal routine to train on your own';

  @override
  String get selfRoutineSaved =>
      'Your personal routine was saved successfully.';

  @override
  String get homeTabLabel => 'Home';

  @override
  String get calendarTabLabel => 'Calendar';

  @override
  String get myGymTabLabel => 'My gym';

  @override
  String get plansTabLabel => 'Plans';

  @override
  String get myGymTitle => 'About my gym';

  @override
  String get myGymDescription =>
      'View your gym identity and membership expiration date.';

  @override
  String get gymMembershipTenantLabel => 'Gym linked to your account';

  @override
  String get gymMembershipTitle => 'Membership expiration';

  @override
  String get gymMembershipDescription =>
      'This date is managed by your gym from its dashboard.';

  @override
  String get gymMembershipLoading => 'Checking your membership…';

  @override
  String get gymMembershipLoadError =>
      'We could not load your membership expiration date.';

  @override
  String get gymMembershipRetry => 'Retry';

  @override
  String get gymMembershipNotConfigured => 'No date configured';

  @override
  String get gymMembershipAskGym =>
      'Ask your gym to configure your expiration date.';

  @override
  String get gymMembershipExpired =>
      'The recorded date has expired. Contact your gym.';

  @override
  String get gymMembershipActive =>
      'Your membership is active through this date.';

  @override
  String get gymMembershipReminderTitle => 'Your membership is about to expire';

  @override
  String gymMembershipReminderBody(int days, String date, String brandName) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'expires in $days days',
      one: 'expires tomorrow',
      zero: 'expires today',
    );
    return 'Your $brandName membership $_temp0, on $date. Renew with your gym to keep your access.';
  }

  @override
  String get gymMembershipReminderDismiss => 'Got it';

  @override
  String get gymMembershipReminderViewGym => 'View my gym';

  @override
  String completedWorkoutsStat(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completed workouts',
      one: '1 completed workout',
      zero: '0 completed workouts',
    );
    return '$_temp0';
  }

  @override
  String get myProgressAction => 'My progress';

  @override
  String get myProgressActionDescription => 'Review your progress and records';

  @override
  String get myTrainerAction => 'My trainer';

  @override
  String get myTrainerActionDescription => 'View your trainer\'s information';

  @override
  String get trainerSummaryNotFound => 'The trainer information was not found.';

  @override
  String get myTrainersEmpty => 'You do not have any assigned trainers.';

  @override
  String get trainerSummaryAboutTitle => 'About the trainer';

  @override
  String get trainerSummaryDetailsTitle => 'Professional information';

  @override
  String get trainerSummaryPlanLabel => 'Plan';

  @override
  String get trainerSummaryStatusLabel => 'Status';

  @override
  String get trainerSummaryExperienceLabel => 'Experience';

  @override
  String trainerSummaryExperienceYears(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get trainerSummaryCertificationsTitle => 'Certifications';

  @override
  String get commonBack => 'Back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonFinish => 'Finish';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonUse => 'Use';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get searchExercisesHint => 'Search exercises...';

  @override
  String get muscleGroupLabel => 'Muscle group';

  @override
  String get equipmentLabel => 'Equipment';

  @override
  String get noExercisesFound => 'No exercises match those filters.';

  @override
  String get clientNotFound => 'The client was not found.';

  @override
  String get assignRoutineAction => 'Assign routine';

  @override
  String clientSince(Object date) {
    return 'Client since: $date';
  }

  @override
  String get ageLabel => 'Age';

  @override
  String get currentWeightLabel => 'Current weight';

  @override
  String get goalLabel => 'Goal';

  @override
  String get currentRoutineTitle => 'Current routine';

  @override
  String get routineHistoryTitle => 'Routine history';

  @override
  String get routineHistorySubtitle => 'Previously completed routines';

  @override
  String get activeStatus => 'In progress';

  @override
  String get startLabel => 'Start';

  @override
  String get daysPerWeekLabel => 'Days/week';

  @override
  String get progressLabel => 'Progress';

  @override
  String get endLabel => 'Ends';

  @override
  String exerciseCount(Object count) {
    return '$count exercises';
  }

  @override
  String levelValue(Object level) {
    return 'Level: $level';
  }

  @override
  String routineHistoryEntry(Object date, Object duration) {
    return '$duration - Completed: $date';
  }

  @override
  String get assignRoutineTitle => 'Assign routine';

  @override
  String get selectSavedRoutine => 'Select a previously created routine';

  @override
  String get startDateLabel => 'Start date';

  @override
  String get durationWeeksLabel => 'Duration (weeks)';

  @override
  String get availableRoutinesTitle => 'Available routines';

  @override
  String get selectClientsTitle => 'Select client(s)';

  @override
  String selectedClientsCount(Object count) {
    return '$count client(s) selected';
  }

  @override
  String get sendNotificationTitle => 'Send notification';

  @override
  String get sendNotificationDescription =>
      'Clients will receive a notification about the new routine';

  @override
  String get summaryTitle => 'Summary';

  @override
  String get routineLabel => 'Routine';

  @override
  String get noSelection => 'Not selected';

  @override
  String get durationLabel => 'Duration';

  @override
  String get exercisesLabel => 'Exercises';

  @override
  String get clientsLabel => 'Clients';

  @override
  String weeksValue(Object count) {
    return '$count weeks';
  }

  @override
  String routinePublished(Object count) {
    return 'Routine published for $count client(s).';
  }

  @override
  String get publishRoutineAction => 'Publish routine';

  @override
  String get selectedAction => 'Selected';

  @override
  String routineMetadata(Object exercises, Object weeks) {
    return '$weeks weeks - $exercises exercises';
  }

  @override
  String get createRoutineNameRequired =>
      'Add a name before saving the routine.';

  @override
  String createRoutineDurationRange(int minimum, int maximum) {
    return 'Enter a duration from $minimum to $maximum weeks.';
  }

  @override
  String createRoutineIncompleteDays(Object days) {
    return 'Add at least one exercise for $days.';
  }

  @override
  String createRoutineTooManyExercises(String day, int maximum) {
    return '$day allows up to $maximum exercises. Remove the extra exercises.';
  }

  @override
  String createRoutineExerciseValueRange(
    String day,
    String exercise,
    String field,
    int maximum,
  ) {
    return '$day · $exercise. $field must be between 1 and $maximum.';
  }

  @override
  String createRoutineNumberRange(int maximum) {
    return '1 to $maximum';
  }

  @override
  String get createRoutineFieldRequired => 'Complete this field.';

  @override
  String get saveRoutineAction => 'Save routine';

  @override
  String get routineNameLabel => 'Routine name';

  @override
  String get newRoutineHint => 'New routine';

  @override
  String weeklyRoutineRules(Object weeks) {
    return 'The routine must last at least $weeks weeks and include at least one exercise per training day.';
  }

  @override
  String get addExerciseAction => 'Add exercise';

  @override
  String get searchExerciseAction => 'Search exercise';

  @override
  String get selectExercisesAction => 'Select exercises';

  @override
  String selectedExercisesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
      zero: 'No exercises selected',
    );
    return '$_temp0';
  }

  @override
  String addSelectedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count exercises',
      one: 'Add 1 exercise',
      zero: 'Add exercises',
    );
    return '$_temp0';
  }

  @override
  String exercisesAddedToDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count exercises to the day.',
      one: 'Added 1 exercise to the day.',
    );
    return '$_temp0';
  }

  @override
  String get selectedExercisesAlreadyAdded =>
      'The selected exercises are already included in this day.';

  @override
  String get removeSelectionAction => 'Remove selection';

  @override
  String get emptyRoutineDay => 'Select at least one exercise for this day.';

  @override
  String get exerciseLabel => 'Exercise';

  @override
  String get nameLabel => 'Name';

  @override
  String get setsLabel => 'Sets';

  @override
  String get trainingChooseMethod => 'Choose training method';

  @override
  String get trainingOptionalMethod => 'Training method (optional)';

  @override
  String get trainingMethodHowTo => 'How to do it';

  @override
  String get trainingChangeMethod => 'Change method';

  @override
  String get trainingAddMethod => 'Add method';

  @override
  String get trainingEditMethod => 'Edit method';

  @override
  String get trainingCustomizeMethod => 'Customize method';

  @override
  String get trainingCustomizeMethodHint =>
      'Your gym will use this adaptation in its routines.';

  @override
  String get trainingMethodSpanish => 'Spanish';

  @override
  String get trainingMethodEnglish => 'English';

  @override
  String get trainingMethodName => 'Name';

  @override
  String get trainingMethodDescription => 'Description';

  @override
  String get trainingMethodFieldRequired => 'Complete this field.';

  @override
  String get trainingMethodSaveAndUse => 'Save and use';

  @override
  String get trainingMethodSaving => 'Saving…';

  @override
  String get trainingMethodSaveFailed =>
      'Could not save the method. Check your connection and try again.';

  @override
  String get trainingMethodEditConflict =>
      'This method changed. Return to the picker and open the latest version.';

  @override
  String get trainingSearchMethods => 'Search methods';

  @override
  String get trainingRemoveMethod => 'Remove method';

  @override
  String get trainingMethodUnavailable => 'The training method is unavailable.';

  @override
  String get trainingRetryMethods => 'Try again';

  @override
  String get trainingMethodsNoResults => 'No methods match that name.';

  @override
  String get repsLabel => 'Reps';

  @override
  String get weightLabel => 'Weight';

  @override
  String get restLabel => 'Rest';

  @override
  String get todayRoutineTitle => 'Today\'s routine';

  @override
  String exerciseProgress(Object completed, Object total) {
    return '$completed of $total exercises';
  }

  @override
  String get completedStatus => 'Completed';

  @override
  String get estimatedDurationLabel => 'Estimated duration';

  @override
  String minutesValue(Object count) {
    return '$count minutes';
  }

  @override
  String get totalSetsLabel => 'Total sets';

  @override
  String setsValue(Object count) {
    return '$count sets';
  }

  @override
  String exercisePosition(Object current, Object total) {
    return 'Exercise $current of $total';
  }

  @override
  String setLabel(Object number) {
    return 'Set $number';
  }

  @override
  String get completeSetAction => 'Mark set as finished';

  @override
  String get setCompletedStatus => 'Set finished';

  @override
  String get completeAndContinue => 'Complete and continue';

  @override
  String get restBetweenSets => 'Rest between sets';

  @override
  String get restBlockedMessage =>
      'Continue whenever you are ready or skip the rest period.';

  @override
  String get skipRestLabel => 'Skip rest';

  @override
  String previousSetReps(int reps) {
    return 'Previous: $reps reps';
  }

  @override
  String previousSetWeightAndReps(String weight, int reps) {
    return 'Previous: $weight kg × $reps reps';
  }

  @override
  String get usePreviousSet => 'Use previous values';

  @override
  String sessionElapsedValue(String time) {
    return '$time elapsed';
  }

  @override
  String sessionSetsValue(int completed, int total) {
    return '$completed of $total sets';
  }

  @override
  String get finishWorkoutShortAction => 'Finish';

  @override
  String get weightUnitShort => 'kg';

  @override
  String get repsUnitShort => 'reps';

  @override
  String setLoadValue(String weight, int reps) {
    return '$weight kg × $reps';
  }

  @override
  String finishSetAction(int number) {
    return 'Set $number done';
  }

  @override
  String startSetAction(int number) {
    return 'Start set $number';
  }

  @override
  String restUpcoming(String time) {
    return 'A $time rest starts when you finish';
  }

  @override
  String restNextSet(int number) {
    return 'Next: set $number';
  }

  @override
  String restGoToSet(int number) {
    return 'On to set $number';
  }

  @override
  String restEndedAgo(String time) {
    return 'Rest ended $time ago';
  }

  @override
  String get restLessLabel => '−15 s';

  @override
  String get restMoreLabel => '+15 s';

  @override
  String get restLessSemantics => 'Remove 15 seconds of rest';

  @override
  String get restMoreSemantics => 'Add 15 seconds of rest';

  @override
  String get skipRestShortLabel => 'Skip';

  @override
  String restRemainingSemantics(String time) {
    return '$time of rest left';
  }

  @override
  String get restAlertMute => 'Mute the rest alert';

  @override
  String get restAlertUnmute => 'Turn on the rest alert';

  @override
  String get restAlertTitle => 'Rest is over';

  @override
  String restAlertBody(int number, String exercise) {
    return 'Time for set $number of $exercise';
  }

  @override
  String get restAlertDelayedMessage =>
      'With the phone locked, the alert may arrive late.';

  @override
  String get restAlertDelayedAction => 'Allow alarms';

  @override
  String get restAlertBlockedMessage =>
      'You won\'t get the alert with the phone locked. Turn on notifications.';

  @override
  String get restAlertBlockedAction => 'Settings';

  @override
  String get upcomingExercisesLabel => 'Up next';

  @override
  String get finishedExercisesLabel => 'Finished';

  @override
  String previousSetLabel(String value) {
    return 'Previous: $value';
  }

  @override
  String get sessionDurationLabel => 'Session time';

  @override
  String get workoutCompleted => 'You completed today\'s routine';

  @override
  String get workoutCompletedDescription =>
      'Great work. You can return to the exercise list.';

  @override
  String get workoutSessionEmpty =>
      'This session does not contain exercises yet.';

  @override
  String get workoutDayFallback => 'Workout day';

  @override
  String exerciseForceMetadata(Object value) {
    return 'Type: $value';
  }

  @override
  String exerciseLevelMetadata(Object value) {
    return 'Level: $value';
  }

  @override
  String exerciseMechanicMetadata(Object value) {
    return 'Mechanic: $value';
  }

  @override
  String exerciseEquipmentMetadata(Object value) {
    return 'Equipment: $value';
  }

  @override
  String exerciseCategoryMetadata(Object value) {
    return 'Category: $value';
  }

  @override
  String exercisePrimaryMusclesMetadata(Object value) {
    return 'Muscles: $value';
  }

  @override
  String exerciseSecondaryMusclesMetadata(Object value) {
    return 'Secondary: $value';
  }

  @override
  String get pauseSessionAction => 'Pause session';

  @override
  String get finishWorkoutAction => 'Finish workout';

  @override
  String get sessionActionsNoProgress =>
      'Complete at least one set before finishing.';

  @override
  String sessionActionsIncomplete(Object completed, Object total) {
    return '$completed of $total sets completed. You can finish or continue.';
  }

  @override
  String get sessionActionsReady =>
      'All sets are complete. You can finish now.';

  @override
  String get finishWorkoutConfirmationTitle => 'Finish this workout?';

  @override
  String get finishWorkoutConfirmationDescription =>
      'The session will be marked as completed and you will not be able to record more sets.';

  @override
  String get finishPartialWorkoutConfirmationTitle =>
      'Finish the incomplete workout?';

  @override
  String finishPartialWorkoutConfirmationDescription(
    Object completed,
    Object remaining,
    Object total,
  ) {
    return '$completed of $total sets will be saved as completed. The remaining sets ($remaining) will stay not completed.';
  }

  @override
  String get continueWorkoutAction => 'Keep training';

  @override
  String get startWorkoutAction => 'Start workout';

  @override
  String get chooseWorkoutDay => 'Choose the day you want to train.';

  @override
  String get finishPartialWorkoutAction => 'Finish anyway';

  @override
  String get nextLabel => 'Next:';

  @override
  String nextExerciseSummary(Object reps, Object sets) {
    return '$sets sets x $reps reps';
  }

  @override
  String selectedClientLabel(Object name) {
    return 'Selected client: $name';
  }

  @override
  String get exerciseCatalogTitle => 'Exercise catalog';

  @override
  String get exerciseSearchHint => 'Search by name or identifier...';

  @override
  String exerciseResultsCount(Object count) {
    return '$count exercises';
  }

  @override
  String get exerciseFiltersAction => 'Filter';

  @override
  String get exerciseApplyFilters => 'Apply filters';

  @override
  String get exerciseClearFilters => 'Clear filters';

  @override
  String get exerciseLoadMore => 'Load more';

  @override
  String get exerciseEmptyTitle => 'No exercises found';

  @override
  String get exerciseEmptyDescription =>
      'Try another search or remove some filters.';

  @override
  String get exerciseRetry => 'Retry';

  @override
  String get exerciseDetailsTitle => 'Exercise details';

  @override
  String get exerciseInstructionsTitle => 'Instructions';

  @override
  String get exerciseNoInstructions =>
      'No instructions are available in this language.';

  @override
  String exerciseImagePosition(int position, int total) {
    return 'Image $position of $total';
  }

  @override
  String get exerciseImagePrevious => 'Previous image';

  @override
  String get exerciseImageNext => 'Next image';

  @override
  String get exerciseVideoTitle => 'Execution video';

  @override
  String get exerciseVideoPlay => 'Watch execution video';

  @override
  String get exerciseVideoAssign => 'Assign YouTube video';

  @override
  String get exerciseVideoEdit => 'Edit YouTube video';

  @override
  String get exerciseVideoUrlLabel => 'YouTube link';

  @override
  String get exerciseVideoUrlHelp =>
      'Paste a YouTube, Shorts, or youtu.be link. Leave it empty to remove it.';

  @override
  String get exerciseVideoInvalid => 'Enter a valid HTTPS YouTube link.';

  @override
  String get exerciseVideoSave => 'Save video';

  @override
  String get exerciseVideoSaved => 'The video was assigned for this gym.';

  @override
  String get exerciseVideoRemoved =>
      'The video was removed from this exercise.';

  @override
  String get exerciseVideoSaveError => 'The video could not be saved.';

  @override
  String get exerciseVideoOpenError => 'The video could not be opened.';

  @override
  String get exerciseLevelLabel => 'Level';

  @override
  String get exerciseCategoryLabel => 'Category';

  @override
  String get exerciseMuscleLabel => 'Primary muscle';

  @override
  String get exerciseAllFilter => 'All';

  @override
  String get exerciseErrorUnauthorized =>
      'Your session can no longer access the catalog.';

  @override
  String get exerciseErrorUnavailable =>
      'The catalog is currently unavailable.';

  @override
  String get exerciseErrorServer => 'The catalog could not be loaded.';

  @override
  String get exerciseErrorInvalidResponse =>
      'The catalog returned an invalid response.';

  @override
  String get exerciseErrorTimeout => 'The catalog took too long to respond.';

  @override
  String get exerciseErrorNetwork => 'Could not connect to the catalog.';

  @override
  String get exerciseErrorUnexpected =>
      'An unexpected error occurred while loading exercises.';

  @override
  String get exerciseFilterBeginner => 'Beginner';

  @override
  String get exerciseFilterIntermediate => 'Intermediate';

  @override
  String get exerciseFilterExpert => 'Expert';

  @override
  String get exerciseFilterStrength => 'Strength';

  @override
  String get exerciseFilterStretching => 'Stretching';

  @override
  String get exerciseFilterCardio => 'Cardio';

  @override
  String get exerciseFilterPowerlifting => 'Powerlifting';

  @override
  String get exerciseFilterPlyometrics => 'Plyometrics';

  @override
  String get exerciseFilterOlympicWeightlifting => 'Olympic weightlifting';

  @override
  String get exerciseFilterStrongman => 'Strongman';

  @override
  String get exerciseFilterBands => 'Bands';

  @override
  String get exerciseFilterBarbell => 'Barbell';

  @override
  String get exerciseFilterBodyOnly => 'Body only';

  @override
  String get exerciseFilterCable => 'Cable';

  @override
  String get exerciseFilterDumbbell => 'Dumbbell';

  @override
  String get exerciseFilterEzCurlBar => 'E-Z curl bar';

  @override
  String get exerciseFilterExerciseBall => 'Exercise ball';

  @override
  String get exerciseFilterFoamRoll => 'Foam roll';

  @override
  String get exerciseFilterKettlebells => 'Kettlebells';

  @override
  String get exerciseFilterMachine => 'Machine';

  @override
  String get exerciseFilterMedicineBall => 'Medicine ball';

  @override
  String get exerciseFilterOther => 'Other';

  @override
  String get exerciseFilterAbdominals => 'Abdominals';

  @override
  String get exerciseFilterAbductors => 'Abductors';

  @override
  String get exerciseFilterAdductors => 'Adductors';

  @override
  String get exerciseFilterBiceps => 'Biceps';

  @override
  String get exerciseFilterCalves => 'Calves';

  @override
  String get exerciseFilterChest => 'Chest';

  @override
  String get exerciseFilterForearms => 'Forearms';

  @override
  String get exerciseFilterGlutes => 'Glutes';

  @override
  String get exerciseFilterHamstrings => 'Hamstrings';

  @override
  String get exerciseFilterLats => 'Lats';

  @override
  String get exerciseFilterLowerBack => 'Lower back';

  @override
  String get exerciseFilterMiddleBack => 'Middle back';

  @override
  String get exerciseFilterNeck => 'Neck';

  @override
  String get exerciseFilterQuadriceps => 'Quadriceps';

  @override
  String get exerciseFilterShoulders => 'Shoulders';

  @override
  String get exerciseFilterTraps => 'Traps';

  @override
  String get exerciseFilterTriceps => 'Triceps';

  @override
  String get clientsEmptyTitle => 'No clients assigned';

  @override
  String get clientsEmptyDescription =>
      'Your assigned clients will appear here.';

  @override
  String assignedWorkoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assigned workouts',
      one: '1 assigned workout',
      zero: 'No assigned workouts',
    );
    return '$_temp0';
  }

  @override
  String get clientDetailsTitle => 'Client details';

  @override
  String get assignedRoutinesTitle => 'Assigned routines';

  @override
  String get assignedRoutinesSubtitle => 'Workouts assigned by this trainer';

  @override
  String get assignedRoutinesEmpty =>
      'This client has no assigned routines yet.';

  @override
  String get myAssignedRoutinesEmpty =>
      'You do not have any assigned routines yet.';

  @override
  String get birthdateLabel => 'Birthdate';

  @override
  String get clientCreatedAtLabel => 'Registered';

  @override
  String get goalsTitle => 'Goals';

  @override
  String get goalsEmpty => 'No goals have been registered.';

  @override
  String get valueNotAvailable => 'Not available';

  @override
  String weightKilograms(double weight) {
    return '$weight kg';
  }

  @override
  String workoutMetadata(int count, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$day · $count exercises',
      one: '$day · 1 exercise',
    );
    return '$_temp0';
  }

  @override
  String workoutPlannedMetadata(int count, String date, String day, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$day · $count exercises',
      one: '$day · 1 exercise',
    );
    String _temp1 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: '1 week',
    );
    return '$_temp0 · $_temp1 · Starts $date';
  }

  @override
  String workoutWeeklyMetadata(
    int days,
    String date,
    int exercises,
    int weeks,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      exercises,
      locale: localeName,
      other: '$exercises exercises',
      one: '1 exercise',
    );
    String _temp2 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: '1 week',
    );
    return '$_temp0 · $_temp1 · $_temp2 · Starts $date';
  }

  @override
  String workoutDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String workoutExerciseDay(String day, String exerciseId) {
    return '$day: $exerciseId';
  }

  @override
  String workoutExerciseDaySetsReps(
    String day,
    String exerciseId,
    int sets,
    int reps,
  ) {
    return '$day: $exerciseId · $sets × $reps';
  }

  @override
  String workoutExerciseSetsReps(String exerciseId, int sets, int reps) {
    return '$exerciseId: $sets × $reps';
  }

  @override
  String get viewRoutineDetails => 'View details';

  @override
  String get pauseLabel => 'Pause';

  @override
  String get routineDetailTitle => 'Routine details';

  @override
  String get routineNotFound => 'The routine could not be found.';

  @override
  String routineAssignedTo(String name) {
    return 'Assigned to $name';
  }

  @override
  String get weeklyPlanTitle => 'Weekly plan';

  @override
  String get weeklyPlanSubtitle =>
      'Open each day to view exercises, sets, repetitions, and rest.';

  @override
  String routineDayExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scheduled exercises',
      one: '1 scheduled exercise',
    );
    return '$_temp0';
  }

  @override
  String restSecondsValue(int count) {
    return '$count s';
  }

  @override
  String get inactiveStatus => 'Ready to start';

  @override
  String get assignedStatus => 'Assigned';

  @override
  String get pendingStatus => 'Pending';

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
  String get dayNotAssigned => 'Day not assigned';

  @override
  String get clientErrorUnauthorized =>
      'Your session can no longer access clients.';

  @override
  String get clientErrorUnavailable =>
      'The client service is currently unavailable.';

  @override
  String get clientErrorServer => 'Clients could not be loaded.';

  @override
  String get clientErrorInvalidResponse =>
      'The client service returned an invalid response.';

  @override
  String get clientErrorTimeout =>
      'The client service took too long to respond.';

  @override
  String get clientErrorNetwork => 'Could not connect to the client service.';

  @override
  String get clientErrorUnexpected =>
      'An unexpected error occurred while loading clients.';

  @override
  String get personalPlansTitle => 'Personal plans';

  @override
  String get personalPlansCurrent => 'Current plan';

  @override
  String get personalPlansFree => 'Free';

  @override
  String get personalPlansError => 'Couldn\'t load plans.';

  @override
  String get personalPlansEmpty => 'No plans are available right now.';

  @override
  String get personalPlansRetry => 'Try again';

  @override
  String get personalPlansRefresh => 'Check current plan';

  @override
  String get personalPlansPayerEmail => 'Billing email';

  @override
  String get personalPlansInvalidEmail => 'Enter a valid email address.';

  @override
  String get personalPlansPaymentSubmitted =>
      'Payment submitted. Your plan will update when Mercado Pago confirms the charge.';

  @override
  String get personalPlansPaymentCancelled => 'You cancelled the payment.';

  @override
  String get personalPlansPaymentFailed =>
      'Couldn\'t complete the payment. Try again.';

  @override
  String get personalPlansCheckoutUnavailable =>
      'Payment is currently unavailable.';

  @override
  String get personalPlansOpeningCheckout => 'Opening checkout…';

  @override
  String get personalPlansRestore => 'Restore purchases';

  @override
  String get personalPlansSubscribe => 'Subscribe';

  @override
  String personalPlansMonthlyPrice(String price) {
    return '$price per month';
  }

  @override
  String get personalPlansAppleTerms => 'App Store terms of use';

  @override
  String get personalPlansStoreSubmitted =>
      'Check your current plan to see if your purchase was confirmed.';

  @override
  String get personalPlansPay => 'Pay with Mercado Pago';

  @override
  String get personalPlansTaxIncluded => 'Tax included';

  @override
  String get personalPlansUnlimitedRoutines => 'Unlimited personal routines';

  @override
  String personalPlansWeeklyDays(int count) {
    return 'Up to $count training days per week per routine';
  }

  @override
  String get personalPlansUnlimitedHistory => 'Unlimited progress history';

  @override
  String personalPlansRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personal routines',
      one: '1 personal routine',
    );
    return '$_temp0';
  }

  @override
  String personalPlansHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months of history',
      one: '1 month of history',
    );
    return '$_temp0';
  }

  @override
  String get editRoutineAction => 'Edit workout';

  @override
  String get deleteRoutineAction => 'Delete workout';

  @override
  String get deleteRoutineDescription =>
      'The workout will be removed from the list. Recorded sessions will be kept.';

  @override
  String get routineChangesSaved => 'Changes saved.';

  @override
  String get routineDeleted => 'Workout deleted.';

  @override
  String get routineStartDateLabel => 'Start date';

  @override
  String get routineManagementError =>
      'Could not update the workout. Try again.';

  @override
  String get settingsTabLabel => 'Settings';

  @override
  String get pushSettingsTitle => 'Push notifications';

  @override
  String get notificationInboxEmpty => 'You have no notifications yet.';

  @override
  String get notificationInboxUnavailable =>
      'Could not refresh your notifications.';

  @override
  String get notificationInboxRefresh => 'Refresh notifications';

  @override
  String get workoutWallpaperTitle => 'Workout summary';

  @override
  String get workoutWallpaperCompleted => 'Workout complete';

  @override
  String get workoutWallpaperSetsLabel => 'Completed sets';

  @override
  String get workoutWallpaperReps => 'Repetitions';

  @override
  String get workoutWallpaperVolume => 'Volume';

  @override
  String workoutWallpaperSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String workoutWallpaperMoreExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count exercises',
      one: '+1 exercise',
    );
    return '$_temp0';
  }

  @override
  String workoutWallpaperHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String workoutWallpaperMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String workoutWallpaperSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get workoutWallpaperShare => 'Share';

  @override
  String get workoutWallpaperDownload => 'Download image';

  @override
  String get workoutWallpaperFull => 'Full';

  @override
  String get workoutWallpaperCompact => 'No exercises';

  @override
  String get workoutWallpaperSaved => 'Image saved.';

  @override
  String get workoutWallpaperExportError =>
      'Could not export the image. Try again.';

  @override
  String get workoutHistoryCompleted => 'Completed workouts';

  @override
  String get workoutHistoryMonthEmpty =>
      'There are no completed workouts this month.';

  @override
  String get workoutHistoryRoutineFallback => 'Workout';

  @override
  String get workoutHistoryGenerateWallpaper => 'Generate workout image';

  @override
  String workoutWallpaperQuotaRemaining(int remaining, int limit) {
    return '$remaining of $limit images available this month';
  }

  @override
  String get workoutWallpaperQuotaExhausted =>
      'This month’s image quota has been used.';

  @override
  String workoutWallpaperQuotaResets(String date) {
    return 'Your quota resets on $date.';
  }

  @override
  String get workoutWallpaperQuotaUnavailable =>
      'Connect to the internet to check your image quota.';

  @override
  String get workoutWallpaperSyncRequired =>
      'The image will become available when the workout has synced.';

  @override
  String get seriesTargetsTitle => 'Configure sets';

  @override
  String get seriesTargetsChainsHelp =>
      'Enter the base load and total chain weight separately.';

  @override
  String get seriesTargetsWavesHelp =>
      'Set the load and reps for each set. Use Add wave to start the next group.';

  @override
  String get seriesBaseWeightLabel => 'Base load';

  @override
  String get seriesChainWeightLabel => 'Chain weight';

  @override
  String get seriesTargetInvalidLoad => 'Enter 0 to 10,000 kg.';

  @override
  String get seriesTargetInvalidReps => 'Enter 1 to 1,000.';

  @override
  String get seriesTargetAddSet => 'Add set';

  @override
  String get seriesTargetAddWave => 'Add wave';

  @override
  String get seriesTargetRemoveSet => 'Remove last set';

  @override
  String get seriesTargetApply => 'Apply sets';

  @override
  String get seriesTargetUseUniform => 'Use uniform sets';

  @override
  String get seriesTargetUse => 'Use target';

  @override
  String seriesWaveLabel(int number) {
    return 'Wave $number';
  }

  @override
  String seriesTargetsConfigured(int number) {
    return 'Edit $number sets';
  }

  @override
  String seriesTargetReps(int number) {
    return 'Target: $number reps';
  }

  @override
  String seriesTargetLoad(String weight) {
    return '$weight kg';
  }

  @override
  String seriesTargetChainLoad(String weight) {
    return '$weight kg of chains';
  }

  @override
  String get seriesFormulaTitle => 'Automatic calculation';

  @override
  String get seriesFormulaHelp =>
      'Enter the parameters to calculate the plan. You can adjust the generated values before saving.';

  @override
  String get seriesFormulaInputInvalid =>
      'Enter a valid value for this parameter.';

  @override
  String get seriesFormulaInvalidResult =>
      'Adjust the parameters. Use up to 100 sets, loads from 0 to 10,000 kg and 1 to 1,000 reps.';

  @override
  String get seriesFormulaLoadStep => 'Weight change per set';

  @override
  String get seriesFormulaWaveStep => 'Weight change between waves';

  @override
  String get seriesFormulaChains => 'Chain weight per set';

  @override
  String get seriesFormulaDrop => 'Weight reduction per drop';

  @override
  String get seriesFormulaFirstReps => 'Starting reps';

  @override
  String get seriesFormulaRepStep => 'Rep change per set';

  @override
  String get seriesFormulaRepDecrease => 'Reps to subtract';

  @override
  String get seriesFormulaWaveSize => 'Sets per wave';

  @override
  String get seriesFormulaWaves => 'Number of waves';

  @override
  String get seriesFormulaBlocks => 'Number of blocks';

  @override
  String get seriesFormulaBlockSize => 'Reps per block';

  @override
  String get seriesFormulaDropBlockReps => 'Reps per drop';

  @override
  String get seriesAscendingTitle => 'Configure ascending load';

  @override
  String get seriesWavesTitle => 'Configure waves';

  @override
  String get seriesChainsTitle => 'Configure chain loading';

  @override
  String get seriesLadderTitle => 'Configure ladder';

  @override
  String get seriesPyramidTitle => 'Configure fixed-load pyramid';

  @override
  String seriesTargetCount(int count) {
    return '$count prescribed sets';
  }

  @override
  String get seriesAscendingHint =>
      'Enter the starting weight and increment. Planned loads update as you type, and you can adjust each set.';

  @override
  String get seriesAscendingManualHint =>
      'Enter a load for each set. Each weight must be higher than the previous one.';

  @override
  String get seriesAscendingInitial => 'Starting weight';

  @override
  String get seriesAscendingIncrement => 'Increase per set';

  @override
  String get seriesPrescribedLoad => 'Prescribed load';

  @override
  String get seriesAscendingLoadRequired => 'Enter a load.';

  @override
  String get seriesAscendingOrderError => 'Use more than the previous set.';

  @override
  String get seriesAscendingIncrementError =>
      'Enter an increase greater than 0.';

  @override
  String get seriesAscendingOverflowError => 'The last set exceeds 10,000 kg.';

  @override
  String get seriesLadderHint =>
      'Use one load and prescribe the steps in reps.';

  @override
  String get seriesPyramidHint =>
      'Keep one load and prescribe the reps for each set in the pyramid.';

  @override
  String get methodSettingsConfigure => 'Configure prescription';

  @override
  String methodSettingsTitle(String method) {
    return '$method prescription';
  }

  @override
  String get methodSettingsApplied => 'Method prescription';

  @override
  String get methodSettingMinutesUnit => 'min';

  @override
  String get methodSettingSecondsUnit => 's';

  @override
  String get methodSettingListHelp => 'Separate values with semicolons.';

  @override
  String get methodSettingLineHelp => 'Enter one step per line.';

  @override
  String get methodSettingExerciseRequired =>
      'Choose a different exercise from this day.';

  @override
  String methodSettingNumberRange(int min, int max) {
    return 'Range from $min to $max';
  }

  @override
  String get methodSettingInvalidText =>
      'Use up to 20 steps of 180 characters each.';

  @override
  String get methodSettingSingleText => 'Use up to 180 characters.';

  @override
  String get methodSettingListLimit => 'Use up to 20 values.';

  @override
  String get methodSettingPairs => 'Provide the load and reps for each drop.';

  @override
  String get methodSettingZones => 'Provide the reps for each zone.';

  @override
  String get methodSettingHundred =>
      'If you split the set, the blocks must add up to 100 reps.';

  @override
  String get methodSettingReferenceSet => 'Reference set number';

  @override
  String get methodSettingBlockReps => 'Reps in each block';

  @override
  String get methodSettingIntraRest => 'Rest between blocks';

  @override
  String get methodSettingPrimerReps => 'Primer reps';

  @override
  String get methodSettingPrimerWeight => 'Primer load';

  @override
  String get methodSettingTransitionRest => 'Rest before the main block';

  @override
  String get methodSettingAssistedReps => 'Assisted reps';

  @override
  String get methodSettingAssistanceCue => 'Spotter instructions';

  @override
  String get methodSettingLoweringSeconds => 'Lowering phase';

  @override
  String get methodSettingLiftingSeconds => 'Lifting phase';

  @override
  String get methodSettingBottomPause => 'Pause at the bottom';

  @override
  String get methodSettingTopPause => 'Pause at the top';

  @override
  String get methodSettingHoldSeconds => 'Hold duration';

  @override
  String get methodSettingHoldPosition => 'Hold position';

  @override
  String get methodSettingPartialReps => 'Partial reps';

  @override
  String get methodSettingMovementRange => 'Range of motion';

  @override
  String get methodSettingDropWeight => 'Drop load';

  @override
  String get methodSettingDropReps => 'Reps in the drop';

  @override
  String get methodSettingDropLoads => 'Drop loads in order';

  @override
  String get methodSettingDropBlocks => 'Reps for each drop';

  @override
  String get methodSettingZoneOrder => 'Zones in order';

  @override
  String get methodSettingNextExercise => 'Second exercise';

  @override
  String get methodSettingThirdExercise => 'Third exercise';

  @override
  String get methodSettingRounds => 'Rounds';

  @override
  String get methodSettingAlternateRest => 'Rest between exercises';

  @override
  String get methodSettingEasierVariation => 'Variation to finish with';

  @override
  String get methodSettingVariationReps => 'Reps in the variation';

  @override
  String get methodSettingBandSetup => 'Band and anchoring point';

  @override
  String get methodSettingChainSetup => 'Chain setup';

  @override
  String get methodSettingPumpTarget => 'Target pump (1 to 10)';

  @override
  String get methodSettingStopCue => 'Stopping criterion';

  @override
  String get methodSettingMinimumReps => 'Minimum reps to continue';

  @override
  String get methodSettingRir => 'Reps in reserve (RIR)';

  @override
  String get methodSettingSupervisedProtocol =>
      'Protocol from the supervising professional';

  @override
  String get methodSettingWorkSeconds => 'Work interval';

  @override
  String get methodSettingTotalSeconds => 'Total time available';

  @override
  String get methodSettingTotalMinutes => 'Number of minutes';

  @override
  String get methodSettingPhaseOrder => 'Phases in order';

  @override
  String get methodSettingLengthenedExercise =>
      'Exercise in lengthened position';

  @override
  String get methodSettingShortenedExercise => 'Exercise in shortened position';

  @override
  String get methodSettingAccumulatedReps => 'Target accumulated reps';

  @override
  String get methodSettingLowerStop => 'Lower stop';

  @override
  String get methodSettingUpperStop => 'Upper stop';

  @override
  String get seriesPumpTitle => 'Configure muscle pump';

  @override
  String get seriesPumpHint =>
      'Set the target pump level, when to stop, and the load for each set.';

  @override
  String seriesPumpGoalValue(String level) {
    return 'Target pump $level/10';
  }

  @override
  String get seriesPumpScaleHint => '1 is mild and 10 is very intense.';

  @override
  String get seriesPumpInvalid => 'Choose a level from 1 to 10.';

  @override
  String get productsTitle => 'Products';

  @override
  String productsActionDescription(String brandName) {
    return 'See what $brandName sells';
  }

  @override
  String get productsSearchHint => 'Search';

  @override
  String get productsFilters => 'Filters';

  @override
  String get productsAll => 'All';

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String get productsCategory => 'Category';

  @override
  String get productsType => 'Type';

  @override
  String get productsMaxPrice => 'Maximum price';

  @override
  String get productsNoLimit => 'No limit';

  @override
  String productsUpTo(String price) {
    return 'Up to $price';
  }

  @override
  String get productsSort => 'Sort';

  @override
  String get productsSortRecent => 'Newest';

  @override
  String get productsSortLowest => 'Lowest price';

  @override
  String get productsSortHighest => 'Highest price';

  @override
  String get productsClear => 'Clear';

  @override
  String productsShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count products',
      one: 'Show 1 product',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get productsShowAny => 'Show products';

  @override
  String get productsEmptyTitle => 'No products match';

  @override
  String get productsEmptyDescription =>
      'Try another word or remove the filters.';

  @override
  String get productsRemoveFilters => 'Remove filters';

  @override
  String productsRemoveFilter(String filter) {
    return 'Remove filter: $filter';
  }

  @override
  String productsAskAtDesk(String brandName) {
    return 'Ask about it at the $brandName front desk.';
  }

  @override
  String get productsLoadError =>
      'Could not load the products. Check your connection.';

  @override
  String get productsRetry => 'Try again';

  @override
  String bodyFoldValue(String site, String value) {
    return '$site · $value mm';
  }

  @override
  String bodyRecordSummary(String weight, String estimate) {
    return '$weight kg · $estimate';
  }

  @override
  String productPriceMxn(String price) {
    return '$price MXN';
  }

  @override
  String bodyWeightValue(String weight) {
    return '$weight kg';
  }
}
