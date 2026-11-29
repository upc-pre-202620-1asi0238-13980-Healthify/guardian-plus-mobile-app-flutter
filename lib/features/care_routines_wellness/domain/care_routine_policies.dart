/// Rules of the platform's Care Routines & Wellness that the app explains to the family. The API does not send
/// them, so they mirror the backend's policies as the report describes them (Reminder Reissue Policy and the
/// classification of the sleep cycle): if the platform changes one, change it here too.
abstract final class CareRoutinePolicies {
  /// An issued reminder that is not confirmed within this time is issued again and the family is notified.
  static const reminderReissueTolerance = Duration(minutes: 10);

  /// A night with more interruptions than this is classified as fragmented sleep.
  static const fragmentedSleepInterruptions = 4;
}
