// lib/modules/patient/models/patient_model.dart

import 'package:asha_saathi/modules/risk_engine/engine/risk_calculator.dart'; // For RiskLevel enum

/// Represents a single patient record in the application.
/// This model maps directly to the 'patients' table in the SQLite database.
class Patient {
  final String id; // UUID
  final String displayCode; // e.g., P-0042
  final String encryptedName; // Name is ALWAYS stored encrypted
  final String ashaWorkerId;
  final String village;
  final DateTime lmpDate; // Last Menstrual Period
  final int age;
  final bool firstPregnancy;
  final bool previousComplications;
  final RiskLevel currentRisk;
  final DateTime registeredAt;
  final DateTime? lastVisitAt;
  final bool isDelivered;
  final DateTime? deliveryDate;
  final bool isDeleted; // For soft deletes

  Patient({
    required this.id,
    required this.displayCode,
    required this.encryptedName,
    required this.ashaWorkerId,
    required this.village,
    required this.lmpDate,
    required this.age,
    required this.firstPregnancy,
    this.previousComplications = false,
    this.currentRisk = RiskLevel.GREEN,
    required this.registeredAt,
    this.lastVisitAt,
    this.isDelivered = false,
    this.deliveryDate,
    this.isDeleted = false,
  });

  /// Converts a Patient object into a Map object for database insertion.
  /// Note: The name should be encrypted *before* this map is created.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'display_code': displayCode,
      'encrypted_name': encryptedName,
      'asha_worker_id': ashaWorkerId,
      'village': village,
      'lmp_date': lmpDate.millisecondsSinceEpoch,
      'age': age,
      'first_pregnancy': firstPregnancy ? 1 : 0,
      'previous_complications': previousComplications ? 1 : 0,
      'current_risk': currentRisk.toString().split('.').last, // Stores "GREEN", "YELLOW", or "RED"
      'registered_at': registeredAt.millisecondsSinceEpoch,
      'last_visit_at': lastVisitAt?.millisecondsSinceEpoch,
      'is_delivered': isDelivered ? 1 : 0,
      'delivery_date': deliveryDate?.millisecondsSinceEpoch,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  /// Creates a Patient object from a Map object retrieved from the database.
  factory Patient.fromMap(Map<String, dynamic> map) {
    return Patient(
      id: map['id'],
      displayCode: map['display_code'],
      encryptedName: map['encrypted_name'],
      ashaWorkerId: map['asha_worker_id'],
      village: map['village'],
      lmpDate: DateTime.fromMillisecondsSinceEpoch(map['lmp_date']),
      age: map['age'],
      firstPregnancy: map['first_pregnancy'] == 1,
      previousComplications: map['previous_complications'] == 1,
      currentRisk: RiskLevel.values.firstWhere((e) => e.toString() == 'RiskLevel.${map['current_risk']}'),
      registeredAt: DateTime.fromMillisecondsSinceEpoch(map['registered_at']),
      lastVisitAt: map['last_visit_at'] != null ? DateTime.fromMillisecondsSinceEpoch(map['last_visit_at']) : null,
      isDelivered: map['is_delivered'] == 1,
      deliveryDate: map['delivery_date'] != null ? DateTime.fromMillisecondsSinceEpoch(map['delivery_date']) : null,
      isDeleted: map['is_deleted'] == 1,
    );
  }
}