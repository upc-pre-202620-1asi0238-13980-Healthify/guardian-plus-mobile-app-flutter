// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Guardian+';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profilePersonalData => 'My information';

  @override
  String get profileCareRecipient => 'Person under my care';

  @override
  String get profileCareCircle => 'Care circle';

  @override
  String get profileWearable => 'Wearable';

  @override
  String get profileMyPlan => 'My plan';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileLogout => 'Sign out';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Application preferences';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAccessibility => 'Accessibility';

  @override
  String get settingsAccessibilitySubtitle => 'Text, contrast and assistance';

  @override
  String get settingsApplication => 'Application';

  @override
  String get settingsTerms => 'Terms and conditions';

  @override
  String get settingsTermsSubtitle => 'Guardian+ terms of use';

  @override
  String get settingsAbout => 'About Guardian+';

  @override
  String get settingsAboutSubtitle => 'Application information';

  @override
  String get settingsInfo => 'You can adjust these preferences at any time.';

  @override
  String get settingsVersion => 'Version 1.0';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSubtitle => 'Choose the application language';

  @override
  String get languageSpanishLatam => 'Spanish (Latin America)';

  @override
  String get languageEnglishUs => 'English (United States)';

  @override
  String get languageUpdated => 'Language updated successfully.';

  @override
  String get languageUpdateError => 'The language could not be updated.';

  @override
  String get languageLoadError =>
      'The language preference could not be loaded.';

  @override
  String get accessibilityTitle => 'Accessibility';

  @override
  String get accessibilitySubtitle => 'Customize your Guardian+ experience';

  @override
  String get accessibilityFontSize => 'Text size';

  @override
  String get accessibilitySmall => 'Small';

  @override
  String get accessibilityDefault => 'Default';

  @override
  String get accessibilityLarge => 'Large';

  @override
  String get accessibilityHighContrast => 'High contrast';

  @override
  String get accessibilityHighContrastDescription =>
      'Increase contrast between text and backgrounds';

  @override
  String get accessibilityReduceMotion => 'Reduce motion';

  @override
  String get accessibilityReduceMotionDescription =>
      'Reduce interface animations and transitions';

  @override
  String get accessibilityReset => 'Restore defaults';

  @override
  String get accessibilityUpdated =>
      'Accessibility preferences updated successfully.';

  @override
  String get accessibilityUpdateError =>
      'Accessibility preferences could not be saved.';

  @override
  String get accessibilityLoadError =>
      'Accessibility preferences could not be loaded.';

  @override
  String get authWelcome => 'Welcome';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authLogin => 'Sign in';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authForgotPassword => 'Forgot your password?';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authAlreadyAccount => 'Already have an account?';

  @override
  String get authLogoutTitle => 'Sign out';

  @override
  String get authLogoutQuestion => 'Are you sure you want to sign out?';

  @override
  String get authLogoutCancel => 'Cancel';

  @override
  String get authLogoutConfirm => 'Sign out';

  @override
  String get settingsNotificationsTitle => 'Guardian+ notifications';

  @override
  String get settingsNotificationsQuestion =>
      'Would you like to receive Guardian+ notifications?';

  @override
  String get settingsNotificationsNo => 'Do not receive';

  @override
  String get settingsNotificationsYes => 'Receive';

  @override
  String get settingsInitialized => 'Preferences configured successfully.';

  @override
  String get settingsInitializationError =>
      'Preferences could not be configured.';

  @override
  String get languageSection => 'Application language';

  @override
  String get languageSave => 'Save language';

  @override
  String get languageInfo =>
      'The selected preference is saved to your Guardian+ profile.';

  @override
  String get accessibilityVisual => 'Visual';

  @override
  String get accessibilityMovement => 'Motion';

  @override
  String get accessibilityTextSize => 'Text size';

  @override
  String get accessibilityPreview => 'Preview';

  @override
  String get accessibilitySave => 'Save preferences';

  @override
  String get accessibilityInfo =>
      'These preferences are saved to your profile to maintain a consistent experience.';

  @override
  String get accessibilityPreviewTitle => 'Text example';

  @override
  String get accessibilityPreviewBody =>
      'This is how some Guardian+ content will look with the selected text size.';

  @override
  String get authHealthPlatform => 'HEALTH PLATFORM';

  @override
  String get authConnectedCare => 'Connected\ncare.';

  @override
  String get authMonitoringSubtitle =>
      'Real-time monitoring for the people who matter';

  @override
  String get authMonitoringStat => 'Monitoring';

  @override
  String get authUpdateStat => 'Update';

  @override
  String get authAvailabilityStat => 'Availability';

  @override
  String get authLoginSubtitle => 'Access your caregiver account';

  @override
  String get authEmailHint => 'name@email.com';

  @override
  String get authPasswordHint => 'Enter your password';

  @override
  String get authSecureLogin => 'Sign in securely';

  @override
  String get authContinueWith => 'or continue with';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authTermsNotice =>
      'By signing in, you accept the Terms of Use and Privacy Policy';

  @override
  String get authAccountVerified => 'Account verified. You can now sign in.';

  @override
  String get authGoogleSignInFailed =>
      'Could not sign in with Google. Try again.';

  @override
  String get registerFullName => 'Full name';

  @override
  String get registerFullNameHint => 'John Smith';

  @override
  String get registerPasswordHint => 'Minimum 8 characters';

  @override
  String get registerConfirmPassword => 'Confirm password';

  @override
  String get registerConfirmPasswordHint => 'Repeat your password';

  @override
  String get otpCodeSentPrefix => 'We sent a 6-digit code to';

  @override
  String get otpVerifyCode => 'Verify code';

  @override
  String get otpResendCode => 'Resend code';

  @override
  String get authLogoutQuestionPrefix =>
      'Do you want to sign out of Guardian+? You will stop seeing information about';

  @override
  String get authLogoutQuestionSuffix => 'until you sign in again.';

  @override
  String get profileRoleFamily => 'Family member';

  @override
  String get profileCaresFor => 'Cares for';

  @override
  String get profileAccountSection => 'Account';

  @override
  String get profileCareSection => 'Care';

  @override
  String get profileDevicePlanSection => 'Device and plan';

  @override
  String get profilePreferencesSection => 'Preferences';

  @override
  String get profilePersonalDataSubtitle => 'Personal and contact information';

  @override
  String get profileCareRecipientSubtitle => 'Information about';

  @override
  String get profileCareCircleSubtitle => 'People involved in their care';

  @override
  String get profileWearableSubtitle => 'Device status and preferences';

  @override
  String get profileMyPlanSubtitle => 'Current subscription and benefits';

  @override
  String get profilePersonalInfoSection => 'Personal information';

  @override
  String get profileFirstNames => 'First name';

  @override
  String get profileLastNames => 'Last name';

  @override
  String get profileContactSection => 'Contact';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profileSaveChanges => 'Save changes';

  @override
  String get profilePersonalInfoBanner =>
      'Keep your information up to date to make communication easier within Guardian+.';

  @override
  String get profileDataError =>
      'Your personal information could not be processed.';

  @override
  String get profileDataSuccess =>
      'Your personal information was updated successfully.';

  @override
  String get careRecipientSubtitle =>
      'Information about the person you care for';

  @override
  String get careRecipientBirthDate => 'Date of birth';

  @override
  String get careRecipientSelectDate => 'Select date';

  @override
  String get careRecipientInfoBanner =>
      'This information helps correctly identify the person under care within Guardian+.';

  @override
  String get careRecipientError =>
      'The care recipient information could not be processed.';

  @override
  String get careRecipientSuccess =>
      'The care recipient information was updated successfully.';

  @override
  String get careCircleSubtitle => 'People involved in care';

  @override
  String get careCircleInfo =>
      'Here you can view the people currently linked to the care circle.';

  @override
  String get careCircleMembers => 'Members';

  @override
  String get careCircleLoadError => 'The care circle could not be loaded.';

  @override
  String get careCircleEmpty =>
      'There are no active members in the care circle.';

  @override
  String get careCirclePrivacy =>
      'Care circle members may access information needed to support care according to their relationship.';

  @override
  String get careCircleActive => 'Active';

  @override
  String get relationshipFamily => 'Family member';

  @override
  String get relationshipCaregiver => 'Caregiver';

  @override
  String get termsSubtitle => 'Using Guardian+';

  @override
  String get termsLastUpdate => 'LAST UPDATED: 2026';

  @override
  String get terms1Title => '1. Use of the service';

  @override
  String get terms1Body =>
      'Guardian+ provides support tools for the care and remote monitoring of people under care.';

  @override
  String get terms2Title => '2. User responsibilities';

  @override
  String get terms2Body =>
      'Users must keep their registered information up to date and use the application responsibly.';

  @override
  String get terms3Title => '3. Use of information';

  @override
  String get terms3Body =>
      'The information provided is used to offer and personalize the features available in Guardian+.';

  @override
  String get terms4Title => '4. Service availability';

  @override
  String get terms4Body =>
      'Some features depend on connectivity, the linked device and available services.';

  @override
  String get terms5Title => '5. Changes to these terms';

  @override
  String get terms5Body =>
      'Guardian+ may update these terms and communicate the corresponding changes.';

  @override
  String get termsInfo =>
      'Check this section periodically to review the current version of the terms of use.';

  @override
  String get aboutTagline => 'Remote care and monitoring';

  @override
  String get aboutSection => 'About Guardian+';

  @override
  String get aboutDescription =>
      'Guardian+ helps family members and caregivers remotely support people under care through a centralized and accessible experience.';

  @override
  String get aboutInformation => 'Information';

  @override
  String get aboutAppVersion => 'Application version';

  @override
  String get aboutDevelopedBy => 'Developed by';

  @override
  String get aboutLegalInformation => 'Legal information';

  @override
  String get aboutTermsSubtitle => 'Review the Guardian+ terms of use';

  @override
  String get aboutThanks =>
      'Thank you for using Guardian+ to support the care of the people who matter most.';

  @override
  String get aboutVersion => 'Version 1.0';

  @override
  String get onboardingCompleteProfile => 'Complete your\nprofile.';

  @override
  String get onboardingHeroSubtitle =>
      'We only need a few details to prepare Guardian+.';

  @override
  String get onboardingConfigureAccount => 'Set up your account';

  @override
  String get onboardingExperienceInfo =>
      'This information will be used to personalize your experience.';

  @override
  String get onboardingYourData => 'Your information';

  @override
  String get onboardingRelationship => 'Relationship';

  @override
  String get onboardingFirstNameHint => 'John';

  @override
  String get onboardingLastNameHint => 'Smith';

  @override
  String get onboardingRecipientFirstNameHint => 'Mary';

  @override
  String get onboardingRecipientLastNameHint => 'Smith';

  @override
  String get myPlanCurrent => 'Current subscription';

  @override
  String get myPlanGuardianPlan => 'Guardian+ plan';

  @override
  String get myPlanStatus => 'Status';

  @override
  String get myPlanPeriod => 'Current period';

  @override
  String get myPlanPlanId => 'Plan ID';

  @override
  String get myPlanBenefits => 'Included benefits';

  @override
  String get myPlanNoBenefits => 'No benefits are currently available.';

  @override
  String get myPlanNoSubscription =>
      'You do not currently have an active subscription.';

  @override
  String get myPlanLoadError => 'Your subscription could not be loaded.';

  @override
  String get myPlanStatusActive => 'Active';

  @override
  String get myPlanStatusPending => 'Pending';

  @override
  String get myPlanStatusCancelled => 'Cancelled';

  @override
  String get myPlanStatusExpired => 'Expired';

  @override
  String get myPlanCancelAction => 'Cancel subscription';

  @override
  String get myPlanCancelTitle => 'Cancel subscription?';

  @override
  String get myPlanCancelBody =>
      'Your subscription will remain active until the end of the current billing period.';

  @override
  String get myPlanKeepPlan => 'Keep subscription';

  @override
  String get myPlanConfirmCancel => 'Schedule cancellation';

  @override
  String get myPlanCancellationScheduled => 'Cancellation is scheduled for';

  @override
  String get myPlanCancellationSuccess =>
      'Cancellation was scheduled successfully.';

  @override
  String get myPlanCancellationError =>
      'The cancellation request could not be completed.';

  @override
  String get sessionLoadingAccount => 'Loading your account...';

  @override
  String get sessionLoadError => 'Your account could not be loaded.';

  @override
  String get sessionPrepareError => 'Your account could not be prepared.';

  @override
  String get authCompleteFields => 'Complete all fields to continue.';

  @override
  String get otpNewCodeSent => 'We sent you a new code.';

  @override
  String get authBack => 'Back';

  @override
  String get authBackToLogin => 'Back to sign in';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authInvalidEmail => 'Enter a valid email address.';

  @override
  String get authPasswordTooShort =>
      'The password must have at least 8 characters.';

  @override
  String get authPasswordsMismatch => 'The passwords do not match.';

  @override
  String get authEmailTaken => 'An account with this email already exists.';

  @override
  String get authTermsPrefix => 'By signing up, you accept the ';

  @override
  String get authTermsOfUse => 'Terms of Use';

  @override
  String get authTermsAnd => ' and the ';

  @override
  String get authPrivacyPolicy => 'Privacy Policy';

  @override
  String get registerHeaderTitle => 'Your first\nwatch.';

  @override
  String get registerHeaderSubtitle =>
      'Join thousands of caregivers who trust Guardian+.';

  @override
  String get registerRoleSubtitle => 'Sign up as the main caregiver';

  @override
  String get registerSubmit => 'Create caregiver account';

  @override
  String get registerDivider => 'or sign up with';

  @override
  String get registerWithGoogle => 'Sign up with Google';

  @override
  String get registerHaveAccount => 'Already have an account? ';

  @override
  String get otpHeaderTitle => 'Verify\nyour identity.';

  @override
  String get otpHeaderSubtitle =>
      'We confirm it is you before giving you access.';

  @override
  String get otpTitle => 'Verification code';

  @override
  String get otpResendCodeIn => 'Resend code in ';

  @override
  String otpExpiry(String time) {
    return 'The code expires in $time. Never share it with anyone, including Guardian+ support.';
  }

  @override
  String get otpExpiryTime => '10 minutes';

  @override
  String get forgotHeaderTitle => 'Recover\nyour access.';

  @override
  String get forgotHeaderSubtitle =>
      'We will send you a code to reset your password.';

  @override
  String get forgotTitle => 'Recover password';

  @override
  String get forgotSubtitle => 'Enter the email linked to your account';

  @override
  String get forgotSubmit => 'Send recovery code';

  @override
  String get resetHeaderTitle => 'Create a\nnew password.';

  @override
  String get resetHeaderSubtitle => 'Choose a password only you know.';

  @override
  String get resetTitle => 'New password';

  @override
  String get resetSubtitle =>
      'Enter the code from the recovery email and your new password';

  @override
  String get resetCodeLabel => 'Verification code';

  @override
  String get resetCodeHint => '000000';

  @override
  String get resetSubmit => 'Save new password';

  @override
  String get resetDone => 'Your password was updated. You can now sign in.';

  @override
  String get alertSeverityCritical => 'Critical';

  @override
  String get alertSeverityHigh => 'High';

  @override
  String get alertSeverityMedium => 'Medium';

  @override
  String get alertStatusPendingConfirmation => 'Confirming';

  @override
  String get alertStatusTriggered => 'New';

  @override
  String get alertStatusEscalated => 'Escalated';

  @override
  String get alertStatusAcknowledged => 'Acknowledged';

  @override
  String get alertStatusDismissed => 'Dismissed';

  @override
  String get alertStatusResolved => 'Resolved';

  @override
  String get incidentStatusInAttention => 'In attention';

  @override
  String get incidentStatusStabilized => 'Stabilized';

  @override
  String get incidentStatusClosed => 'Closed';

  @override
  String get alertSourceFall => 'Fall';

  @override
  String get alertSourceSos => 'SOS';

  @override
  String get alertSourceVitalSigns => 'Vital signs';

  @override
  String get alertSourceSafeZone => 'Safe zone';

  @override
  String get alertSourceInactivity => 'Inactivity';

  @override
  String get alertSourceReminder => 'Reminder';

  @override
  String get alertSourceMedication => 'Medication';

  @override
  String get alertTitleFall => 'Possible fall detected';

  @override
  String get alertTitleVitalSign => 'Vital sign out of range';

  @override
  String get alertTitleSafeZone => 'Left the safe zone';

  @override
  String get alertTitleInactivity => 'Prolonged inactivity';

  @override
  String get alertTitleReminder => 'Unconfirmed reminder';

  @override
  String get alertTitleMedication => 'Medication running out';

  @override
  String get alertTimeNow => 'Now';

  @override
  String alertTitleSos(String name) {
    return '$name pressed the SOS button';
  }

  @override
  String alertTimeSecondsAgo(int seconds) {
    return '$seconds s ago';
  }

  @override
  String alertTimeMinutesAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String alertTimeHoursAgo(int hours) {
    return '$hours h ago';
  }

  @override
  String alertTimeDaysAgo(int days) {
    return '$days d ago';
  }

  @override
  String alertCallFailed(String phoneNumber) {
    return 'Couldn\'t open the phone to call $phoneNumber';
  }

  @override
  String get alertCallNeedsContact =>
      'Add an emergency contact to be able to call';

  @override
  String get alertsTitle => 'Alerts';

  @override
  String alertsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active',
      one: '1 active',
    );
    return '$_temp0';
  }

  @override
  String get alertsSettingsTooltip => 'Alert settings';

  @override
  String get alertsTabActive => 'Active';

  @override
  String get alertsTabHistory => 'History';

  @override
  String get alertsOtherActive => 'Other active alerts';

  @override
  String get alertsActive => 'Active alerts';

  @override
  String alertsAllGoodTitle(String name) {
    return '$name is fine';
  }

  @override
  String get alertsAllGoodMessage =>
      'No active alerts. We\'ll let you know right away if anything changes.';

  @override
  String alertsMetaUnacknowledged(String elapsed) {
    return '$elapsed · Unacknowledged';
  }

  @override
  String alertsMetaConfirming(String elapsed) {
    return '$elapsed · Confirming';
  }

  @override
  String alertsMetaAcknowledged(String elapsed) {
    return '$elapsed · Acknowledged';
  }

  @override
  String get alertsViewDetail => 'View alert details';

  @override
  String get alertsAcknowledge => 'Acknowledge';

  @override
  String alertsCall(String name) {
    return 'Call $name';
  }

  @override
  String alertsWaitingConfirmation(String name) {
    return 'Waiting for $name to confirm they are okay';
  }

  @override
  String alertsFallNoResponse(String name) {
    return '$name did not respond within 20 s';
  }

  @override
  String get alertsSosHeld => 'Long press on the wristband';

  @override
  String get alertsSentToEveryone => 'Sent to the whole care circle';

  @override
  String get alertsEscalatingNow =>
      'Unacknowledged · sending to the next contacts…';

  @override
  String get alertsEscalatesToSecondary =>
      'Unacknowledged · goes to your secondary contacts in';

  @override
  String get alertsEscalatesToEveryone =>
      'Unacknowledged · goes to the whole care circle in';

  @override
  String alertsEscalationNotice(int seconds) {
    return 'If nobody acknowledges a critical alert within $seconds s, it will be sent automatically to your secondary contacts.';
  }

  @override
  String get alertsManageContacts => 'Manage emergency contacts';

  @override
  String get alertDetailTopPriority => 'Top priority';

  @override
  String get alertDetailSosHeld =>
      '3 s long press on the wristband · Their location was sent to your contacts';

  @override
  String alertDetailDismissedBy(String name) {
    return 'False alarm dismissed by $name';
  }

  @override
  String get alertDetailIncidentClosed => 'Incident closed';

  @override
  String get alertDetailIncidentStabilized => 'Incident stabilized';

  @override
  String alertDetailFallNoResponse(String name) {
    return '$name did not respond after a fall';
  }

  @override
  String get alertDetailImpactDetected => 'Impact detected by the wristband';

  @override
  String get alertDetailDetected => 'Detected';

  @override
  String get alertDetailStabilizedAt => 'Stabilized';

  @override
  String get alertDetailClosedAt => 'Closed';

  @override
  String get alertDetailDuration => 'Duration';

  @override
  String get alertDetailCancelWindow => 'Cancellation window';

  @override
  String alertDetailSecondsLeft(int seconds) {
    return '$seconds s left';
  }

  @override
  String alertDetailWindowExpired(int seconds) {
    return 'Expired · $seconds s';
  }

  @override
  String get alertDetailSinceDetection => 'Since detection';

  @override
  String get alertDetailEscalationWatching =>
      'When someone acknowledges it or is on the way, everyone else will see it here.';

  @override
  String get alertDetailEscalationToSecondary =>
      'If you don\'t acknowledge the alert, it will be sent to your secondary contacts.';

  @override
  String get alertDetailEscalationToEveryone =>
      'If nobody acknowledges it, it will be sent to the whole care circle.';

  @override
  String get alertDetailAutoEscalation => 'Automatic escalation';

  @override
  String get alertDetailSentToContacts => 'Notice sent to your contacts';

  @override
  String get contactStatusWaiting => 'Waiting';

  @override
  String get contactStatusSending => 'Sending';

  @override
  String get contactStatusSent => 'Notified';

  @override
  String get contactStatusDelivered => 'Delivered';

  @override
  String get contactStatusFailed => 'Failed';

  @override
  String get contactStatusAcknowledged => 'Acknowledged';

  @override
  String get contactStatusOnTheWay => 'On the way';

  @override
  String get contactStatusArrived => 'Arrived';

  @override
  String get contactStatusNotNeeded => 'Not needed';

  @override
  String get contactPrimary => 'Primary';

  @override
  String get contactSecondary => 'Secondary';

  @override
  String get alertDetailTimelineTitle => 'Incident follow-up';

  @override
  String get alertDetailSomeMember => 'A circle member';

  @override
  String get timelineFallDetected => 'Fall detected by the wristband';

  @override
  String timelineNotCancelled(String name, int seconds) {
    return '$name didn\'t cancel the alert within $seconds s';
  }

  @override
  String timelineDismissed(String name) {
    return '$name confirmed from the wristband that they are okay';
  }

  @override
  String timelineSentTo(String names) {
    return 'Alert sent to $names';
  }

  @override
  String timelineAcknowledged(String names) {
    return '$names acknowledged the alert';
  }

  @override
  String timelineOnTheWay(String names) {
    return '$names is on the way';
  }

  @override
  String timelineArrived(String names, String name) {
    return '$names arrived with $name';
  }

  @override
  String get timelineNextEscalation => 'Sending to the next contacts (pending)';

  @override
  String get alertDetailAcknowledge => 'Acknowledge alert';

  @override
  String get alertDetailArrived => 'I\'ve arrived';

  @override
  String get alertDetailCloseIncident => 'Close incident';

  @override
  String get alertDetailOnMyWay => 'I\'m on my way';

  @override
  String get alertDetailMarkStabilized => 'Mark stabilized';

  @override
  String get alertDetailCallEmergency => 'Call emergency services (SAMU 106)';

  @override
  String get notesLabel => 'Notes (optional)';

  @override
  String get notesHint => 'E.g. Fall without injuries, she is lying down now.';

  @override
  String get summaryTitle => 'Incident summary';

  @override
  String get summaryType => 'Type';

  @override
  String get summaryStart => 'Start';

  @override
  String get summaryAcknowledgedBy => 'Acknowledged by';

  @override
  String summaryAcknowledgedIn(String name, String duration) {
    return '$name · in $duration';
  }

  @override
  String get summaryNotes => 'Notes';

  @override
  String get vitalsHeartRate => 'Heart rate';

  @override
  String get vitalsOxygen => 'O₂ saturation';

  @override
  String get vitalsUnitBpm => 'bpm';

  @override
  String get readingHigh => 'High';

  @override
  String get readingLow => 'Low';

  @override
  String get readingNormal => 'Normal';

  @override
  String locationUpdated(String ago) {
    return 'Location updated $ago';
  }

  @override
  String get locationViewMap => 'View on map';

  @override
  String get alertDetailStabilizeTitle => 'Mark as stabilized';

  @override
  String alertDetailStabilizeMessage(String name) {
    return '$name is no longer in danger. The incident stays open until you close it.';
  }

  @override
  String get alertDetailCloseMessage =>
      'The alert will be resolved and moved to the history.';

  @override
  String get alertDetailSosTitle => 'SOS alert';

  @override
  String get alertDetailTitle => 'Alert details';

  @override
  String get historyEmptyTitle => 'No alerts in the history';

  @override
  String get historyEmptyMessage =>
      'When an alert happens, it will be recorded here with its whole follow-up.';

  @override
  String historyEmptyFiltered(String severity) {
    return 'There are no $severity severity alerts.';
  }

  @override
  String historyWeekday(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      '1': 'Monday',
      '2': 'Tuesday',
      '3': 'Wednesday',
      '4': 'Thursday',
      '5': 'Friday',
      '6': 'Saturday',
      '7': 'Sunday',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String historyMonth(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      '12': 'Dec',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get historyToday => 'Today';

  @override
  String get historyYesterday => 'Yesterday';

  @override
  String historyDay(String weekday, int day, String month) {
    return '$weekday $day $month';
  }

  @override
  String historyAcknowledgedIn(String duration) {
    return 'Acknowledged in $duration';
  }

  @override
  String historyWaitingConfirmation(String name) {
    return 'Waiting for $name to confirm';
  }

  @override
  String get historyUnacknowledged => 'Unacknowledged';

  @override
  String get historySummaryAlerts => 'Alerts · 7 days';

  @override
  String get historySummaryResponse => 'Average response';

  @override
  String get historySummaryEscalated => 'Escalated';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyFilterCritical => 'Critical';

  @override
  String get historyFilterHigh => 'High';

  @override
  String get historyFilterMedium => 'Medium';

  @override
  String get alertSettingsTitle => 'Alert settings';

  @override
  String get alertSettingsSoundSection => 'Alert sound';

  @override
  String get alertSettingsSilentTitle => 'Silence non-critical alerts';

  @override
  String alertSettingsSilentDetail(String name) {
    return '$name\'s non-critical alerts reach the care circle\'s phones without sound. Falls and SOS always ring.';
  }

  @override
  String get alertSettingsEscalationSection => 'Escalation';

  @override
  String get alertSettingsEscalationTitle => 'Notify the next contacts';

  @override
  String get alertSettingsEscalationDetail =>
      'If the primary contact doesn\'t acknowledge a critical or high alert, it is sent to the others.';

  @override
  String get alertSettingsBroadcastTitle => 'Notify everyone on falls and SOS';

  @override
  String get alertSettingsBroadcastDetail =>
      'Critical alerts reach the whole care circle at the same time.';

  @override
  String get alertSettingsChannelPush => 'Push notification';

  @override
  String get alertSettingsChannelSms => 'Text message (SMS)';

  @override
  String get alertSettingsChannelInApp => 'In the app';

  @override
  String get alertSettingsChannelsSection => 'How we notify you';

  @override
  String get alertSettingsChannelsNote =>
      'Critical alerts are always backed up by SMS. At least one channel must stay on.';

  @override
  String get alertSettingsAckTimeout => 'Wait time before escalating';

  @override
  String get contactsSummaryNone => 'No contacts yet';

  @override
  String contactsSummaryOne(String name) {
    return '1 contact · $name';
  }

  @override
  String contactsSummaryMany(int count, String name) {
    return '$count contacts · $name is the primary one';
  }

  @override
  String get emergencyContactsTitle => 'Emergency contacts';

  @override
  String contactsIntroEmpty(String name) {
    return '$name has no emergency contacts yet. Add at least one so the alerts reach someone.';
  }

  @override
  String contactsIntro(String name, int seconds) {
    return 'They receive $name\'s alerts in this order. If the first one doesn\'t answer within $seconds s, the next ones are notified.';
  }

  @override
  String get contactsKeepOne =>
      'At least one contact must remain: they receive the alerts first.';

  @override
  String get contactsAdd => 'Add contact';

  @override
  String get addContactTitle => 'New emergency contact';

  @override
  String addContactSubtitle(String name) {
    return 'They will be added at the end of $name\'s list.';
  }

  @override
  String get addContactName => 'Full name';

  @override
  String addContactNameError(int max) {
    return 'Enter the name (up to $max characters)';
  }

  @override
  String get addContactRelationship => 'Relationship';

  @override
  String get addContactRelationshipHint => 'E.g. Daughter, neighbor, caregiver';

  @override
  String addContactRelationshipError(int max) {
    return 'Enter the relationship (up to $max characters)';
  }

  @override
  String get addContactPhone => 'Phone with country code';

  @override
  String get addContactPhoneError =>
      'Use the international format, for example +51987654321';

  @override
  String get addContactSave => 'Save contact';

  @override
  String get contactPrimaryChip => 'Primary';

  @override
  String contactSecondaryChip(int position) {
    return 'Secondary $position';
  }

  @override
  String contactMoveUp(String name) {
    return 'Move $name up';
  }

  @override
  String contactMoveDown(String name) {
    return 'Move $name down';
  }

  @override
  String contactRemoveTooltip(String name) {
    return 'Remove $name';
  }

  @override
  String removeContactTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String removeContactMessage(String name) {
    return 'They will stop receiving $name\'s alerts. The rest of the list moves up one place.';
  }

  @override
  String get removeContactConfirm => 'Remove';

  @override
  String get errorLoadAlerts => 'Couldn\'t load the alerts';

  @override
  String get errorLoadAlert => 'Couldn\'t load the alert';

  @override
  String get errorLoadHistory => 'Couldn\'t load the history';

  @override
  String get errorLoadSettings => 'Couldn\'t load the settings';

  @override
  String get errorLoadContacts => 'Couldn\'t load the contacts';

  @override
  String get errorAcknowledge => 'Couldn\'t acknowledge the alert';

  @override
  String get errorRunAction => 'Couldn\'t complete the action';

  @override
  String get errorChangeChannel => 'Couldn\'t change the channel';

  @override
  String get errorKeepOneChannel =>
      'At least one channel must stay on to receive the alerts';

  @override
  String get errorSaveSettings => 'Couldn\'t save the settings';

  @override
  String get errorReorderContacts => 'Couldn\'t change the order';

  @override
  String get errorRemoveContact => 'Couldn\'t remove the contact';

  @override
  String get errorAddContact => 'Couldn\'t add the contact';

  @override
  String get routineNoticeDoseConfirmed => 'Dose recorded as taken';

  @override
  String get routineNoticeDoseReviewed => 'Missed dose reviewed';

  @override
  String routineNoticeDoseScheduled(String time) {
    return 'Reminder scheduled for $time';
  }

  @override
  String get routineNoticeAppointmentScheduled => 'Appointment scheduled';

  @override
  String get routineNoticeAppointmentCancelled =>
      'Appointment cancelled and its reminders removed';

  @override
  String get routineNoticeActivityAdded => 'Activity added to today\'s plan';

  @override
  String get routineNoticeActivityCompleted =>
      'Activity completed. Adherence updated';

  @override
  String routineNoticeMedicationRestocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stock updated: $count units added',
      one: 'Stock updated: 1 unit added',
    );
    return '$_temp0';
  }

  @override
  String get routineErrorLoadRoutines => 'Couldn\'t load the routines';

  @override
  String get routineErrorLoadMedication => 'Couldn\'t load the medication';

  @override
  String get routineErrorUpdateDose => 'Couldn\'t update the dose';

  @override
  String get routineErrorScheduleDose => 'Couldn\'t schedule the dose';

  @override
  String get routineErrorLoadAppointments => 'Couldn\'t load the appointments';

  @override
  String get routineErrorScheduleAppointment =>
      'Couldn\'t schedule the appointment';

  @override
  String get routineErrorCancelAppointment =>
      'Couldn\'t cancel the appointment';

  @override
  String get routineErrorLoadActivity => 'Couldn\'t load the activity';

  @override
  String get routineErrorAddActivity => 'Couldn\'t add the activity';

  @override
  String get routineErrorCompleteActivity => 'Couldn\'t record the activity';

  @override
  String get routineErrorLoadHydration => 'Couldn\'t load the hydration plan';

  @override
  String get routineErrorSaveHydration => 'Couldn\'t save the hydration plan';

  @override
  String get routineErrorLoadSleep => 'Couldn\'t load the sleep records';

  @override
  String get routineErrorLoadInactivity =>
      'Couldn\'t load the inactivity monitor';

  @override
  String get routineErrorSaveInactivity =>
      'Couldn\'t save the inactivity settings';

  @override
  String get routineErrorLoadStock => 'Couldn\'t load the stock';

  @override
  String get routineErrorRestockMedication => 'Couldn\'t add the package';

  @override
  String get routineNoticeReminderDeleted => 'Reminder deleted';

  @override
  String get routineErrorDeleteReminder => 'Couldn\'t delete the reminder';

  @override
  String get routineNoticeGlassRegistered => 'Glass logged';

  @override
  String get routineErrorRegisterGlass => 'Couldn\'t log the glass';

  @override
  String get hydrationRegisterGlass => 'Log glass taken';

  @override
  String hydrationGlassDue(String time) {
    return 'The $time reminder is waiting for confirmation';
  }

  @override
  String get routineDeleteReminder => 'Delete reminder';

  @override
  String routineDeleteDialogTitle(String title) {
    return 'Delete $title?';
  }

  @override
  String get routineDeleteDialogMessage =>
      'This reminder will be cancelled and, if it repeats, the following ones too.';

  @override
  String get routineDeleteConfirm => 'Delete';

  @override
  String get routineMedicationTitle => 'Medication';

  @override
  String get routineAppointmentsTitle => 'Medical appointments';

  @override
  String get routineActivityTitle => 'Light activity';

  @override
  String get routineHydrationTitle => 'Hydration';

  @override
  String get routineSleepTitle => 'Sleep';

  @override
  String get routineInactivityTitle => 'Inactivity';

  @override
  String get routineStockTitle => 'Medication stock';

  @override
  String routineMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get routineTimeUntilNow => 'NOW';

  @override
  String routineTimeUntilMinutes(int minutes) {
    return 'IN $minutes MIN';
  }

  @override
  String routineTimeUntilHours(int hours) {
    return 'IN $hours H';
  }

  @override
  String routineTimeUntilHoursMinutes(int hours, int minutes) {
    return 'IN $hours H $minutes MIN';
  }

  @override
  String get routineToday => 'today';

  @override
  String get routineTomorrow => 'tomorrow';

  @override
  String get routineTimeNow => 'Now';

  @override
  String routineTimeSecondsAgo(int seconds) {
    return '$seconds s ago';
  }

  @override
  String routineTimeMinutesAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String routineTimeHoursAgo(int hours) {
    return '$hours h ago';
  }

  @override
  String routineTimeDaysAgo(int days) {
    return '$days d ago';
  }

  @override
  String get routineLeadTimeNone => 'No advance notice';

  @override
  String routineLeadTimeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Notice $days days before',
      one: 'Notice 1 day before',
    );
    return '$_temp0';
  }

  @override
  String routineLeadTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Notice $hours hours before',
      one: 'Notice 1 hour before',
    );
    return '$_temp0';
  }

  @override
  String routineLeadTimeMinutes(int minutes) {
    return 'Notice $minutes min before';
  }

  @override
  String routineHydrationEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Every $hours hours',
      one: 'Every hour',
    );
    return '$_temp0';
  }

  @override
  String get routineAdherenceGood => 'Good progress';

  @override
  String get routineAdherenceFair => 'Fair';

  @override
  String get routineAdherenceNeedsAttention => 'Needs attention';

  @override
  String get routinesTitle => 'Routines';

  @override
  String routinesWellbeingOf(String name) {
    return '$name\'s wellbeing';
  }

  @override
  String routinesWristbandSynced(String elapsed) {
    return 'Wristband synced · $elapsed';
  }

  @override
  String get routinesNext => 'Next';

  @override
  String get routinesAll => 'All routines';

  @override
  String routinesTodayLabel(String date) {
    return 'TODAY · $date';
  }

  @override
  String get routinesTodayEmpty => 'No routines for today';

  @override
  String get routinesTodayDone => 'Today\'s routines completed';

  @override
  String get routinesTodayInProgress => 'Your day is underway';

  @override
  String get homeUpcomingTitle => 'Up next';

  @override
  String get homeSeeSchedule => 'See schedule';

  @override
  String get homeNoPendingRoutines => 'No pending routines left today';

  @override
  String routinesCompletedOfTotal(int completed, int total) {
    return '$completed of $total routines completed';
  }

  @override
  String routinesCompletedCount(int count) {
    return '$count completed';
  }

  @override
  String routinesMissedCount(int count) {
    return '$count missed';
  }

  @override
  String routinesPendingCount(int count) {
    return '$count pending';
  }

  @override
  String get routinesMedicationNone => 'No doses today';

  @override
  String routinesMedicationDoses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doses today',
      one: '1 dose today',
    );
    return '$_temp0';
  }

  @override
  String get routinesAppointmentsNone => 'No upcoming appointments';

  @override
  String routinesAppointmentsNext(String day, String time) {
    return 'Next: $day, $time';
  }

  @override
  String get routineActivityNoneToday => 'No activities today';

  @override
  String routineActivityCompletedOfTotal(int completed, int total) {
    return '$completed of $total completed';
  }

  @override
  String get routinesHydrationNotConfigured => 'Not set up';

  @override
  String get routinesHydrationActive => 'Active';

  @override
  String get routinesHydrationPaused => 'Paused';

  @override
  String get routinesSleepNone => 'No sleep records';

  @override
  String routinesSleepLastNight(String duration) {
    return '$duration last night';
  }

  @override
  String routinesSleepOnDate(String duration, String date) {
    return '$duration on $date';
  }

  @override
  String get routineSleepFragmented => 'Fragmented';

  @override
  String get routineSleepRegular => 'Regular';

  @override
  String get routineInactivityNoData => 'No wristband data';

  @override
  String routinesInactivitySince(String time) {
    return 'No movement since $time';
  }

  @override
  String get routinesInactivityWatchOn => 'Daytime watch on';

  @override
  String get routinesInactivityWatchOff => 'Watch off';

  @override
  String get routineStockNone => 'No medications registered';

  @override
  String routinesStockDays(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name for $count days',
      one: '$name for 1 day',
    );
    return '$_temp0';
  }

  @override
  String get routinesStockRestock => 'Restock';

  @override
  String get medicationSubtitle => 'Treatment and adherence';

  @override
  String get medicationNewDose => 'New dose';

  @override
  String medicationMissDialogTitle(String name) {
    return 'Mark $name as missed?';
  }

  @override
  String medicationMissDialogMessage(String name) {
    return 'Do it if you already checked that $name did not take this dose. It will not be deducted from the stock.';
  }

  @override
  String get medicationMissDialogConfirm => 'Mark as missed';

  @override
  String get medicationToday => 'Today';

  @override
  String medicationTakenOfTotal(int taken, int total) {
    return '$taken of $total taken';
  }

  @override
  String get medicationEmptyTitle => 'No doses for today';

  @override
  String get medicationEmptyMessage =>
      'Schedule a medication so the wristband reminds at the time of each dose.';

  @override
  String medicationUnconfirmedTitle(String name) {
    return 'Pending dose: $name';
  }

  @override
  String medicationUnconfirmedMessage(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other:
          'Not confirmed within $minutes minutes. A second alert was sent to the wristband.',
      one: 'Not confirmed within 1 minute. A second alert was sent to the wristband.',
    );
    return '$_temp0';
  }

  @override
  String get medicationReview => 'Review';

  @override
  String get medicationWeeklyAdherence => 'Weekly adherence';

  @override
  String medicationTimeFor(String name) {
    return 'Time for $name';
  }

  @override
  String medicationNextDoseIn(String duration) {
    return 'Next dose in $duration';
  }

  @override
  String medicationWaitingConfirmation(String name) {
    return 'Waiting for $name to confirm the dose on the wristband.';
  }

  @override
  String get medicationWristbandWillNotify =>
      'The wristband will remind at the time of the dose.';

  @override
  String get medicationStatusTaken => 'Taken';

  @override
  String get medicationStatusMissed => 'Missed';

  @override
  String get medicationStatusReissued => 'Resent';

  @override
  String get routineStatusPending => 'Pending';

  @override
  String get routineStatusNext => 'Next';

  @override
  String get routineStatusScheduled => 'Scheduled';

  @override
  String medicationConfirmedAt(String time) {
    return 'Confirmed · $time';
  }

  @override
  String get medicationConfirmDose => 'Confirm dose';

  @override
  String get routineAdherenceUnavailable =>
      'Adherence can\'t be calculated right now.';

  @override
  String get medicationAdherenceNoDoses =>
      'No doses reminded in the last 7 days.';

  @override
  String medicationAdherenceConfirmed(int confirmed, int due) {
    return '$confirmed of $due doses confirmed';
  }

  @override
  String get medicationFormSubtitle => 'Schedule a medication';

  @override
  String get medicationFormSave => 'Save reminder';

  @override
  String get medicationFormMedicationSection => 'Medication';

  @override
  String get medicationFormName => 'Name';

  @override
  String get medicationFormNameHint => 'E.g. Losartan';

  @override
  String get medicationFormNameError => 'Enter the medication name';

  @override
  String get medicationFormDosage => 'Dose';

  @override
  String get medicationFormDosageHint => 'E.g. 50 mg';

  @override
  String get medicationFormFrequency => 'Frequency';

  @override
  String get medicationFormFrequencyDaily => 'Every day';

  @override
  String get medicationFormFrequencyWeekly => 'Specific days';

  @override
  String get medicationFormFrequencyOnce => 'Only once';

  @override
  String get medicationFormDaysError => 'Choose at least one day';

  @override
  String get medicationFormScheduleSection => 'Schedule';

  @override
  String get medicationFormTime => 'Dose time';

  @override
  String get medicationFormInstructions => 'Instructions';

  @override
  String get medicationFormInstructionAfterLunch => 'After lunch';

  @override
  String get medicationFormInstructionBeforeMeals => 'Before meals';

  @override
  String get medicationFormInstructionWithFood => 'With food';

  @override
  String get medicationFormInstructionFasting => 'On an empty stomach';

  @override
  String get medicationFormInstructionNone => 'No instructions';

  @override
  String get medicationFormWristbandSection => 'Wristband notice';

  @override
  String medicationFormReissueInfo(int minutes) {
    return 'If it is not confirmed within $minutes min, the notice repeats and you get a notification.';
  }

  @override
  String get activitySubtitle => 'Mobility and active breaks';

  @override
  String get activityNew => 'New activity';

  @override
  String get activityTodayPlan => 'Today\'s plan';

  @override
  String get activityEmptyMessage =>
      'Add an active break so the wristband reminds it.';

  @override
  String get activityWeeklySection => 'Light activity adherence';

  @override
  String get activityTodayProgress => 'TODAY\'S PROGRESS';

  @override
  String get activityWristbandWillNotify =>
      'The wristband will notify at the start of each block.';

  @override
  String get activityDailyAdherence => 'Daily adherence';

  @override
  String get activityStatusDone => 'Done';

  @override
  String get activityStatusMissed => 'Not done';

  @override
  String activityConfirmedAt(String time) {
    return 'Confirmed $time';
  }

  @override
  String get activityHapticNotice => 'Haptic notice';

  @override
  String get activityMarkCompleted => 'Mark as completed';

  @override
  String get activityMobilitySessions => 'Mobility sessions';

  @override
  String get routineLastSevenDays => 'Last 7 days';

  @override
  String activityWeeklySummary(int completed, int percentage) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed mobility exercises completed · $percentage% adherence',
      one: '1 mobility exercise completed · $percentage% adherence',
    );
    return '$_temp0';
  }

  @override
  String get activityWeeklyNone => 'No activities reminded in the last 7 days';

  @override
  String get activityFormName => 'Activity';

  @override
  String get activityFormNameHint => 'E.g. Gentle walk';

  @override
  String get activityFormNameError => 'Enter the activity name';

  @override
  String get activityFormTime => 'Notice time';

  @override
  String get activityFormTimeError => 'Choose a time that hasn\'t passed yet';

  @override
  String get activityFormDuration => 'Duration';

  @override
  String get activityFormAdd => 'Add to plan';

  @override
  String get appointmentsSubtitle => 'Check-ups and visits';

  @override
  String get appointmentsNew => 'New appointment';

  @override
  String appointmentsEmptyMessage(String name) {
    return 'Schedule a check-up so $name gets the notice in time.';
  }

  @override
  String get appointmentsSchedule => 'Schedule appointment';

  @override
  String get appointmentsUpcoming => 'Upcoming';

  @override
  String get appointmentsStatusScheduled => 'Scheduled';

  @override
  String get appointmentsStatusNotified => 'Notice sent';

  @override
  String get appointmentsCancel => 'Cancel appointment';

  @override
  String get appointmentFormSubtitle => 'Schedule a medical check-up';

  @override
  String get appointmentFormSpecialty => 'Specialty or reason';

  @override
  String get appointmentFormSpecialtyHint => 'E.g. Cardiology';

  @override
  String get appointmentFormSpecialtyError => 'Enter the specialty or reason';

  @override
  String get appointmentFormDate => 'Date';

  @override
  String get appointmentFormTime => 'Time';

  @override
  String get appointmentFormTimeError => 'Choose a future time';

  @override
  String get appointmentFormLocation => 'Medical center';

  @override
  String get appointmentFormLocationHint => 'E.g. San Gabriel Clinic';

  @override
  String get appointmentFormLeadTime => 'Remind';

  @override
  String get appointmentFormNoticeTitle => 'Advance notice';

  @override
  String appointmentFormNoticeMessage(String name) {
    return '$name will get the notice on the wristband before the appointment.';
  }

  @override
  String get hydrationSubtitle => 'Periodic reminders';

  @override
  String get hydrationSettings => 'Settings';

  @override
  String get hydrationRestModeTitle => 'Rest mode set';

  @override
  String get hydrationRestModeMessage =>
      'Cycles due during the night will be skipped automatically.';

  @override
  String get hydrationStatusNoPlan => 'Set up the plan to start the reminders';

  @override
  String get hydrationStatusPaused => 'Reminders paused';

  @override
  String hydrationStatusNextAt(String time) {
    return 'Next reminder at $time';
  }

  @override
  String get hydrationStatusNoneLeft => 'No pending reminders today';

  @override
  String get hydrationTodayGoal => 'TODAY\'S GOAL';

  @override
  String hydrationGlassesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count glasses to go',
      one: '1 glass to go',
    );
    return '$_temp0';
  }

  @override
  String get hydrationGoalReached => 'Goal reached';

  @override
  String hydrationOfGoal(int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: 'of $goal glasses',
      one: 'of 1 glass',
    );
    return '$_temp0';
  }

  @override
  String get hydrationRemindersActive => 'Reminders on';

  @override
  String hydrationNotifyEvery(int minutes) {
    return 'Notify every $minutes min';
  }

  @override
  String get hydrationDailyGoal => 'Daily water goal';

  @override
  String hydrationGlasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count glasses',
      one: '1 glass',
    );
    return '$_temp0';
  }

  @override
  String get hydrationInterval => 'Interval';

  @override
  String get hydrationRespectSleep => 'Respect sleep hours';

  @override
  String hydrationSleepWindow(String start, String end) {
    return 'No notices from $start to $end';
  }

  @override
  String get hydrationSleepWindowUnknown => 'No notices during the night';

  @override
  String get sleepSubtitle => 'Night rest';

  @override
  String get sleepEmptyMessage =>
      'The wristband will record the first full night of sleep.';

  @override
  String get sleepContinuity => 'Continuity';

  @override
  String get sleepContinuous => 'Continuous sleep';

  @override
  String get sleepWithInterruptions => 'With interruptions';

  @override
  String get sleepAwakenings => 'Awakenings';

  @override
  String get sleepDuringTheNight => 'During the night';

  @override
  String get sleepFragmentedTitle => 'Fragmented sleep detected';

  @override
  String sleepFragmentedMessage(int count, int limit) {
    return '$count interruptions were recorded, more than $limit. Watch whether this pattern continues.';
  }

  @override
  String get sleepDataSource =>
      'Data estimated from micro-movements and heart rate.';

  @override
  String sleepLastNightLabel(String range) {
    return 'LAST NIGHT · $range';
  }

  @override
  String get sleepTotalTime => 'Total sleep time';

  @override
  String get inactivitySubtitle => 'Immobility detection';

  @override
  String get inactivityDaytimeWatch => 'Daytime watch';

  @override
  String inactivityThresholdTitle(int minutes) {
    return 'What happens at $minutes min?';
  }

  @override
  String inactivityThresholdMessage(String name) {
    return 'You will get an advance notice to check on $name.';
  }

  @override
  String get inactivityAutoResetTitle => 'Automatic reset';

  @override
  String get inactivityAutoResetMessage =>
      'When walking or moving around is detected, the counter goes back to zero without an alarm.';

  @override
  String get inactivityRecentActivity => 'Recent activity';

  @override
  String get inactivityProlonged => 'Prolonged inactivity';

  @override
  String get inactivityNormal => 'Normal activity';

  @override
  String get inactivityNoDataDetail =>
      'The watch will start with the first activity data.';

  @override
  String inactivitySinceDetail(String time) {
    return 'No movement since $time.';
  }

  @override
  String inactivityLastMovement(String elapsed) {
    return 'Last movement detected $elapsed.';
  }

  @override
  String get inactivityNoMovementYet => 'No movement detected yet.';

  @override
  String get inactivityChipStill => 'Not moving';

  @override
  String get inactivityChipMoving => 'Moving';

  @override
  String get inactivityDetectionOn => 'Detection on';

  @override
  String inactivityWatchHours(String start, String end) {
    return 'During the day from $start to $end';
  }

  @override
  String get inactivityWatchOutsideSleep => 'Outside sleep hours';

  @override
  String get inactivityAlertAfter => 'Alert after';

  @override
  String get inactivityCounterLabel => 'CURRENT COUNTER';

  @override
  String get inactivityCounterUnit => 'minutes without movement';

  @override
  String get inactivityNoActivityYet => 'No activity recorded yet.';

  @override
  String get inactivityEventMovement => 'Movement detected';

  @override
  String inactivityEventMovementDetail(String time) {
    return '$time · Counter reset to zero';
  }

  @override
  String get inactivityEventWalk => 'Walk detected';

  @override
  String inactivityEventWalkDetail(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$time · $minutes minutes of activity',
      one: '$time · 1 minute of activity',
    );
    return '$_temp0';
  }

  @override
  String inactivityEventInactivityDetail(String time, int minutes) {
    return '$time · $minutes minutes without movement';
  }

  @override
  String get stockSubtitle => 'Treatment inventory';

  @override
  String get stockEmptyMessage =>
      'Add a medication with + to keep track of its doses.';

  @override
  String get routineNoticeStockRegistered => 'Medication added to the stock';

  @override
  String get routineErrorRegisterStock => 'Couldn\'t register the medication';

  @override
  String get stockNewMedication => 'New medication';

  @override
  String get stockFormSubtitle => 'Track the doses left';

  @override
  String get stockFormSave => 'Save medication';

  @override
  String get stockFormStockSection => 'Stock';

  @override
  String get stockFormDailyConsumption => 'Doses per day';

  @override
  String get stockFormDailyConsumptionHint => 'E.g. 2';

  @override
  String get stockFormDailyConsumptionError => 'Enter a number greater than 0';

  @override
  String get stockFormPackageSize => 'Doses per package';

  @override
  String get stockFormPackageSizeHint => 'E.g. 30';

  @override
  String get stockFormPackageSizeError => 'Enter a whole number greater than 0';

  @override
  String get stockFormInitialDoses => 'Doses at hand today';

  @override
  String get stockFormInitialDosesHint =>
      'Leave it empty to count one full package';

  @override
  String get stockFormInitialDosesError => 'Enter a whole number, 0 or more';

  @override
  String medicationFormStockLinked(String name) {
    return 'Confirmed doses are discounted from the stock of $name';
  }

  @override
  String get stockRestockTitle => 'Restock recommended';

  @override
  String stockRestockMessage(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$name has supply for $days days or less.',
      one: '$name has supply for 1 day or less.',
    );
    return '$_temp0';
  }

  @override
  String get stockMedications => 'Medications';

  @override
  String get stockHowCalculated => 'How it is calculated';

  @override
  String get stockHowCalculatedInfo =>
      'The balance updates with every confirmed dose and every new purchase.';

  @override
  String stockRunsOutIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Runs out in about $days days',
      one: 'Runs out in about 1 day',
    );
    return '$_temp0';
  }

  @override
  String get stockLow => 'Low stock';

  @override
  String get stockAvailable => 'Available';

  @override
  String stockConsumption(String dailyDoses, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$dailyDoses doses a day · $remaining units left',
      one: '$dailyDoses doses a day · 1 unit left',
    );
    return '$_temp0';
  }

  @override
  String stockNextPurchase(String date) {
    return 'Estimated next purchase: $date';
  }

  @override
  String get stockAddPackage => 'Add package';

  @override
  String get subscriptionCatalogTitle => 'Available plans';

  @override
  String get subscriptionCatalogEmpty => 'No plans available.';

  @override
  String get subscriptionSelect => 'Subscribe';

  @override
  String get subscriptionSelected => 'Current plan';

  @override
  String get subscriptionResumePayment => 'Resume payment';

  @override
  String get subscriptionRenew => 'Renew subscription';

  @override
  String get subscriptionRefresh => 'Refresh status';

  @override
  String get subscriptionFree => 'Free';

  @override
  String get subscriptionMonthly => 'per month';

  @override
  String get subscriptionAnnual => 'per year';

  @override
  String get subscriptionConfirmSelection => 'Confirm plan';

  @override
  String get subscriptionConfirmRenewal => 'Confirm renewal';

  @override
  String get subscriptionConfirmPaidBody =>
      'Review the amount before continuing to Stripe.';

  @override
  String get subscriptionConfirmFreeBody =>
      'Confirm that you want to select this free plan.';

  @override
  String get subscriptionRenewalBody =>
      'You will make a manual payment to extend your subscription.';

  @override
  String get subscriptionPaymentCancelled =>
      'Payment cancelled. You can try again.';

  @override
  String get subscriptionAwaitingConfirmation =>
      'We are confirming your payment. Please do not make another payment until confirmation is complete.';

  @override
  String get subscriptionUpdated =>
      'Your subscription has been updated successfully.';

  @override
  String get subscriptionOperationFailed =>
      'Unable to complete the operation. Refresh your subscription status and try again.';

  @override
  String get subscriptionStripeNotConfigured =>
      'Payments are currently unavailable.';

  @override
  String get subscriptionStateChanged =>
      'Your subscription changed. Review its updated status.';

  @override
  String get subscriptionPendingNotice =>
      'You have a pending subscription. Complete the payment for the same plan.';

  @override
  String get subscriptionScheduled => 'Cancellation scheduled';

  @override
  String get subscriptionContinue => 'Continue';

  @override
  String get subscriptionBack => 'Back';

  @override
  String get subscriptionBenefitReminders => 'Basic reminders';

  @override
  String get subscriptionBenefitEmergency => 'Emergency alerts';

  @override
  String get subscriptionBenefitFall => 'Fall detection';

  @override
  String get subscriptionBenefitGeofence => 'Safe zones';

  @override
  String get subscriptionBenefitHealth => 'Health monitoring';

  @override
  String get subscriptionBenefitLocation => 'Real-time location';

  @override
  String get subscriptionBenefitLocationHistory => 'Location history';

  @override
  String get subscriptionBenefitSleep => 'Sleep monitoring';

  @override
  String get subscriptionBenefitTreatment => 'Treatment adherence';

  @override
  String get subscriptionBenefitVitals => 'Vital signs history';

  @override
  String get planGateLockedTitle => 'Feature not included in your plan';

  @override
  String get planGateAvailableFromGuardianPlus => 'Available from Guardian+';

  @override
  String get planGateAvailableInCuidadoPro => 'Available in Cuidado Pro';

  @override
  String get planGateUpgrade => 'Upgrade plan';

  @override
  String get subscriptionUpgrade => 'Upgrade to this plan';

  @override
  String get subscriptionDowngrade => 'Switch when the period ends';

  @override
  String get subscriptionChangeScheduled => 'Change scheduled';

  @override
  String get subscriptionConfirmUpgrade => 'Upgrade plan';

  @override
  String subscriptionUpgradeBody(String date) {
    return 'Today you only pay the difference for the days left in your period. Your renewal stays on $date.';
  }

  @override
  String get subscriptionUpgradeFromFreeBody =>
      'You pay the whole plan and your new period starts today.';

  @override
  String subscriptionAmountToday(String amount) {
    return '$amount today';
  }

  @override
  String get subscriptionConfirmDowngrade => 'Change plan';

  @override
  String subscriptionDowngradeBody(String currentPlan, String date) {
    return 'You keep $currentPlan until $date, the period you already paid for. Then you move to this plan; nothing you paid is lost.';
  }

  @override
  String get subscriptionScheduleChange => 'Schedule change';

  @override
  String subscriptionScheduledChangeNotice(String plan, String date) {
    return 'Your plan will change to $plan on $date.';
  }

  @override
  String get subscriptionKeepCurrentPlan => 'Keep my current plan';

  @override
  String get subscriptionDowngradeScheduled =>
      'Done: the change applies when your current period ends.';

  @override
  String get subscriptionScheduledChangeCancelled =>
      'You will keep your current plan.';
}
