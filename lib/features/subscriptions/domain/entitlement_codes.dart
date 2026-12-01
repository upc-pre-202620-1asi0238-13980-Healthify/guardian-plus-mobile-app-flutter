/// The plans of the catalog, from the free one up. A gated feature names the
/// lowest plan that includes it.
enum PlanTier { esencial, guardianPlus, cuidadoPro }

/// Entitlement codes the platform grants per plan (Subscriptions BC).
abstract final class EntitlementCodes {
  // Esencial (free)
  static const emergencyAlerts = 'EMERGENCY_ALERTS';
  static const basicReminders = 'BASIC_REMINDERS';

  // Guardian+
  static const realTimeLocation = 'REAL_TIME_LOCATION';
  static const healthMonitoring = 'HEALTH_MONITORING';
  static const geofencing = 'GEOFENCING';
  static const fallDetection = 'FALL_DETECTION';

  // Cuidado Pro
  static const vitalSignsHistory = 'VITAL_SIGNS_HISTORY';
  static const locationHistory = 'LOCATION_HISTORY';
  static const treatmentAdherence = 'TREATMENT_ADHERENCE';
  static const sleepActivityMonitoring = 'SLEEP_ACTIVITY_MONITORING';

  /// What every account has, with or without a subscription.
  static const Set<String> esencial = {emergencyAlerts, basicReminders};

  static const Set<String> _guardianPlus = {
    realTimeLocation,
    healthMonitoring,
    geofencing,
    fallDetection,
  };

  /// The lowest plan that includes [code].
  static PlanTier minimumPlan(String code) {
    if (esencial.contains(code)) return PlanTier.esencial;
    if (_guardianPlus.contains(code)) return PlanTier.guardianPlus;
    return PlanTier.cuidadoPro;
  }
}
