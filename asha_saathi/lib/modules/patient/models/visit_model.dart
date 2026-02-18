// lib/modules/patient/models/visit_model.dart

import 'package:asha_saathi/modules/risk_engine/engine/risk_calculator.dart'; // For RiskLevel enum

/// Represents a single visit record for a patient.
/// This model maps directly to the 'visits' table in the SQLite database.
class Visit {
  final String id; // UUID
  final String patientId;
  final DateTime visitDate;
  final double? hemoglobin;
  final int? systolicBp;
  final int? diastolicBp;
  final double? weight;
  final bool? fetalMovement;
  final bool? gestationalDiabetes;
  final int pregnancyWeek;
  final String? encryptedNotes; // Notes are ALWAYS stored encrypted
  final RiskLevel riskLevel;
  final String inputMethod; // 'voice' or 'tap'
  final bool ashaChallenged;
  final String? challengeReason;
  final DateTime createdAt;
  final bool isDeleted;

  Visit({
    required this.id,
    required this.patientId,
    required this.visitDate,
    this.hemoglobin,
    this.systolicBp,
    this.diastolicBp,
    this.weight,
    this.fetalMovement,
    this.gestationalDiabetes,
    required this.pregnancyWeek,
    this.encryptedNotes,
    required this.riskLevel,
    required this.inputMethod,
    this.ashaChallenged = false,
    this.challengeReason,
    required this.createdAt,
    this.isDeleted = false,
  });

  /// Converts a Visit object into a Map for database insertion.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patient_id': patientId,
      'visit_date': visitDate.millisecondsSinceEpoch,
      'hemoglobin': hemoglobin,
      'systolic_bp': systolicBp,
      'diastolic_bp': diastolicBp,
      'weight': weight,
      'fetal_movement': fetalMovement == null ? null : (fetalMovement! ? 1 : 0),
      'gestational_diabetes': gestationalDiabetes == null ? null : (gestationalDiabetes! ? 1 : 0),
      'pregnancy_week': pregnancyWeek,
      'encrypted_notes': encryptedNotes,
      'risk_level': riskLevel.toString().split('.').last,
      'input_method': inputMethod,
      'asha_challenged': ashaChallenged ? 1 : 0,
      'challenge_reason': challengeReason,
      'created_at': createdAt.millisecondsSinceEpoch,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  /// Creates a Visit object from a Map retrieved from the database.
  factory Visit.fromMap(Map<String, dynamic> map) {
    return Visit(
      id: map['id'],
      patientId: map['patient_id'],
      visitDate: DateTime.fromMillisecondsSinceEpoch(map['visit_date']),
      hemoglobin: map['hemoglobin'],
      systolicBp: map['systolic_bp'],
      diastolicBp: map['diastolic_bp'],
      weight: map['weight'],
      fetalMovement: map['fetal_movement'] == null ? null : map['fetal_movement'] == 1,
      gestationalDiabetes: map['gestational_diabetes'] == null ? null : map['gestational_diabetes'] == 1,
      pregnancyWeek: map['pregnancy_week'],
      encryptedNotes: map['encrypted_notes'],
      riskLevel: RiskLevel.values.firstWhere((e) => e.toString() == 'RiskLevel.${map['risk_level']}'),
      inputMethod: map['input_method'],
      ashaChallenged: map['asha_challenged'] == 1,
      challengeReason: map['challenge_reason'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      isDeleted: map['is_deleted'] == 1,
    );
  }
}