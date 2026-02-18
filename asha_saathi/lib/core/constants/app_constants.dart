// lib/core/constants/risk_thresholds.dart

/// This file contains the clinical thresholds for risk detection based on
/// World Health Organization (WHO) BPCR and National Health Mission (NHM) India criteria.
/// These values are the single source of truth for the risk engine and must only be
/// changed after clinical review and approval.
///
/// ZERO AI/ML is used. This is a deterministic, rule-based system.

class RiskThresholds {
  // Private constructor to prevent instantiation.
  RiskThresholds._();

  // === Criterion 1: Anemia based on Hemoglobin levels ===
  /// Below this value (g/dL), patient is considered to have Severe Anemia.
  /// RESULT: RED FLAG
  static const double hemoglobinRedThreshold = 8.0;

  /// Below this value (g/dL) but above the RED threshold, patient has Mild Anemia.
  /// RESULT: YELLOW FLAG
  static const double hemoglobinYellowThreshold = 10.0;

  // === Criterion 2: Hypertension / Preeclampsia based on Blood Pressure ===
  /// A systolic BP (mmHg) at or above this value indicates high risk.
  /// RESULT: RED FLAG
  static const int systolicRedThreshold = 140;

  /// A diastolic BP (mmHg) at or above this value indicates high risk.
  /// RESULT: RED FLAG
  static const int diastolicRedThreshold = 90;

  /// A systolic BP (mmHg) at or above this value but below RED is a warning.
  /// RESULT: YELLOW FLAG
  static const int systolicYellowThreshold = 130;

  /// A diastolic BP (mmHg) at or above this value but below RED is a warning.
  /// RESULT: YELLOW FLAG
  static const int diastolicYellowThreshold = 85;

  // === Criterion 3: Maternal Age ===
  /// Age below this value is considered high risk.
  /// RESULT: RED FLAG
  static const int ageLowRiskThreshold = 18;

  /// Age above this value is considered high risk.
  /// RESULT: RED FLAG
  static const int ageHighRiskThreshold = 35;

  // === Criterion 4: Gestational Weight Gain ===
  /// Minimum recommended weekly weight gain (in Kg) during 2nd and 3rd trimesters.
  /// Below this may indicate fetal growth issues.
  /// RESULT: YELLOW FLAG
  static const double minWeeklyGainKg = 0.3;

  /// Maximum recommended weekly weight gain (in Kg). Sudden gain above this
  /// could indicate fluid retention, a sign of preeclampsia.
  /// RESULT: YELLOW FLAG
  static const double maxWeeklyGainKg = 0.5;

  // === Criterion 5: Previous Obstetric Complications ===
  /// This is a boolean check. If a patient has a history of complications
  /// (e.g., eclampsia, stillbirth, hemorrhage), they are flagged.
  /// RESULT: RED FLAG

  // === Criterion 6: Fetal Movement (after week 28) ===
  /// The week from which fetal movement should be consistently monitored.
  static const int fetalMovementMonitoringStartWeek = 28;
  /// Absent fetal movement from this week onwards is an emergency.
  /// RESULT: RED FLAG

  // === Criterion 7: Gestational Diabetes ===
  /// A positive diagnosis for gestational diabetes.
  /// RESULT: RED FLAG
}