// lib/modules/risk_engine/engine/risk_calculator.dart

import '../../../core/constants/risk_thresholds.dart';

// --- Placeholder Data Models (These would be in their own files) ---

enum RiskLevel { GREEN, YELLOW, RED }

class Patient {
  final String id;
  final int age;
  final int currentWeek;
  final bool previousComplications;
  Patient({required this.id, required this.age, required this.currentWeek, required this.previousComplications});
}

class Visit {
  final String id;
  final double? hemoglobin;
  final int? systolicBP;
  final int? diastolicBP;
  final bool? fetalMovement;
  final bool? gestationalDiabetes;
  Visit({required this.id, this.hemoglobin, this.systolicBP, this.diastolicBP, this.fetalMovement, this.gestationalDiabetes});
}

class RiskFlag {
  final String criterion;
  final RiskLevel level;
  final String hindiMessage;
  final String value;
  final String action;
  RiskFlag({required this.criterion, required this.level, required this.hindiMessage, required this.value, required this.action});
}

class RiskResult {
  final String patientId;
  final String visitId;
  final List<RiskFlag> flags;
  final RiskLevel overallRisk;
  final DateTime calculatedAt;
  final bool requiresEscalation;
  RiskResult({required this.patientId, required this.visitId, required this.flags, required this.overallRisk, required this.calculatedAt, required this.requiresEscalation});
}

// --- Core Risk Engine ---

class RiskCalculator {
  /// Calculates the risk for a given patient and visit.
  /// This is a pure, deterministic function with no side effects.
  ///
  /// @param visit The current visit data.
  /// @param patient The patient's overall data.
  /// @returns A [RiskResult] object containing all flags and the overall risk level.
  RiskResult calculate(Visit visit, Patient patient) {
    final List<RiskFlag> flags = [];

    // Rule 1: Hemoglobin
    if (visit.hemoglobin != null) {
      if (visit.hemoglobin! < RiskThresholds.hemoglobinRedThreshold) {
        flags.add(RiskFlag(
          criterion: 'Severe Anemia',
          level: RiskLevel.RED,
          hindiMessage: 'खून की कमी बहुत ज़्यादा है — तुरंत PHC भेजें',
          value: '${visit.hemoglobin} g/dL',
          action: 'Refer to PHC immediately. Iron IV may be needed.',
        ));
      } else if (visit.hemoglobin! < RiskThresholds.hemoglobinYellowThreshold) {
        flags.add(RiskFlag(
          criterion: 'Mild Anemia',
          level: RiskLevel.YELLOW,
          hindiMessage: 'खून की कमी है — आयरन की गोली ज़रूर दें',
          value: '${visit.hemoglobin} g/dL',
          action: 'Ensure iron supplementation. Monitor weekly.',
        ));
      }
    }

    // Rule 2: Blood Pressure
    if (visit.systolicBP != null && visit.diastolicBP != null) {
      if (visit.systolicBP! >= RiskThresholds.systolicRedThreshold ||
          visit.diastolicBP! >= RiskThresholds.diastolicRedThreshold) {
        flags.add(RiskFlag(
          criterion: 'Hypertension / Preeclampsia Risk',
          level: RiskLevel.RED,
          hindiMessage: 'BP बहुत ज़्यादा है — आज ही PHC भेजें',
          value: '${visit.systolicBP}/${visit.diastolicBP} mmHg',
          action: 'Refer to PHC same day. Risk of eclampsia.',
        ));
      } else if (visit.systolicBP! >= RiskThresholds.systolicYellowThreshold ||
                 visit.diastolicBP! >= RiskThresholds.diastolicYellowThreshold) {
        flags.add(RiskFlag(
          criterion: 'Borderline Hypertension',
          level: RiskLevel.YELLOW,
          hindiMessage: 'BP थोड़ा ज़्यादा है — ध्यान रखें',
          value: '${visit.systolicBP}/${visit.diastolicBP} mmHg',
          action: 'Monitor BP closely. Re-check within 3 days.',
        ));
      }
    }

    // Rule 3: Age
    if (patient.age < RiskThresholds.ageLowRiskThreshold ||
        patient.age > RiskThresholds.ageHighRiskThreshold) {
      flags.add(RiskFlag(
        criterion: 'High Risk Age',
        level: RiskLevel.RED,
        hindiMessage: 'उम्र की वजह से ज़्यादा ध्यान चाहिए',
        value: '${patient.age} years',
        action: 'Flag for additional monitoring. Monthly PHC visit recommended.',
      ));
    }

    // Rule 4: Weight Gain (Logic would be more complex, requiring visit history)
    // _checkWeightGain(visit, patient, flags); // Placeholder for a more complex check

    // Rule 5: Previous Complications
    if (patient.previousComplications) {
      flags.add(RiskFlag(
        criterion: 'Previous Obstetric Complications',
        level: RiskLevel.RED,
        hindiMessage: 'पहले भी तकलीफ़ हुई थी — अतिरिक्त ध्यान चाहिए',
        value: 'History Present',
        action: 'Consult PHC doctor for a specialized delivery plan.',
      ));
    }

    // Rule 6: Fetal Movement (only after specified week)
    if (patient.currentWeek >= RiskThresholds.fetalMovementMonitoringStartWeek &&
        visit.fetalMovement == false) {
      flags.add(RiskFlag(
        criterion: 'Absent Fetal Movement',
        level: RiskLevel.RED,
        hindiMessage: 'बच्चे की हरकत नहीं — अभी PHC जाएं!',
        value: 'Absent',
        action: 'EMERGENCY — refer to PHC or hospital immediately.',
      ));
    }

    // Rule 7: Gestational Diabetes
    if (visit.gestationalDiabetes == true) {
      flags.add(RiskFlag(
        criterion: 'Gestational Diabetes',
        level: RiskLevel.RED,
        hindiMessage: 'शुगर की समस्या है — PHC में दिखाएं',
        value: 'Present',
        action: 'Refer for glucose monitoring and dietary counseling.',
      ));
    }

    // Determine overall risk level
    final overallRisk = _calculateOverallRisk(flags);

    return RiskResult(
      patientId: patient.id,
      visitId: visit.id,
      flags: flags,
      overallRisk: overallRisk,
      calculatedAt: DateTime.now(),
      requiresEscalation: overallRisk == RiskLevel.RED,
    );
  }

  /// Determines the single highest risk level from a list of flags.
  /// The hierarchy is RED > YELLOW > GREEN.
  RiskLevel _calculateOverallRisk(List<RiskFlag> flags) {
    if (flags.any((flag) => flag.level == RiskLevel.RED)) {
      return RiskLevel.RED;
    }
    if (flags.any((flag) => flag.level == RiskLevel.YELLOW)) {
      return RiskLevel.YELLOW;
    }
    return RiskLevel.GREEN;
  }
}