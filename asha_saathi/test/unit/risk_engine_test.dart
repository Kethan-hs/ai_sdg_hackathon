// test/unit/risk_engine_test.dart

import 'package:flutter_test/flutter_test.dart';

// Import the classes to be tested
import 'package:asha_saathi/modules/risk_engine/engine/risk_calculator.dart';
import 'package:asha_saathi/modules/patient/models/patient_model.dart';
import 'package:asha_saathi/modules/patient/models/visit_model.dart';

void main() {
  group('RiskCalculator Unit Tests', () {
    late RiskCalculator riskCalculator;
    late Patient basePatient;

    setUp(() {
      riskCalculator = RiskCalculator();
      // A standard, non-high-risk patient for baseline tests
      basePatient = Patient(
        id: 'p1',
        age: 25,
        currentWeek: 30,
        previousComplications: false,
        // Other fields not relevant for these tests
        displayCode: 'P-001', lmpDate: DateTime.now(), ashaWorkerId: 'a1', village: 'v1', registeredAt: DateTime.now(),
      );
    });

    // Test cases from the prompt
    test('✅ BP 140/90 should trigger a RED flag', () {
      final visit = Visit(id: 'v1', systolicBp: 140, diastolicBp: 90, patientId: 'p1', visitDate: DateTime.now(), pregnancyWeek: 30, riskLevel: RiskLevel.GREEN, inputMethod: 'tap', createdAt: DateTime.now());
      final result = riskCalculator.calculate(visit, basePatient);
      expect(result.overallRisk, RiskLevel.RED);
      expect(result.flags.any((f) => f.criterion == 'Hypertension / Preeclampsia Risk'), isTrue);
    });

    test('✅ BP 139/89 should trigger a YELLOW flag', () {
      final visit = Visit(id: 'v1', systolicBp: 139, diastolicBp: 89, patientId: 'p1', visitDate: DateTime.now(), pregnancyWeek: 30, riskLevel: RiskLevel.GREEN, inputMethod: 'tap', createdAt: DateTime.now());
      final result = riskCalculator.calculate(visit, basePatient);
      expect(result.overallRisk, RiskLevel.YELLOW);
      expect(result.flags.any((f) => f.criterion == 'Borderline Hypertension'), isTrue);
    });

    test('✅ Hb 7.9 should trigger a RED flag', () {
      final visit = Visit(id: 'v1', hemoglobin: 7.9, patientId: 'p1', visitDate: DateTime.now(), pregnancyWeek: 30, riskLevel: RiskLevel.GREEN, inputMethod: 'tap', createdAt: DateTime.now());
      final result = riskCalculator.calculate(visit, basePatient);
      expect(result.overallRisk, RiskLevel.RED);
      expect(result.flags.any((f) => f.criterion == 'Severe Anemia'), isTrue);
    });

    test('✅ Hb 8.0 should trigger a YELLOW flag', () {
      final visit = Visit(id: 'v1', hemoglobin: 8.0, patientId: 'p1', visitDate: DateTime.now(), pregnancyWeek: 30, riskLevel: RiskLevel.GREEN, inputMethod: 'tap', createdAt: DateTime.now());
      final result = riskCalculator.calculate(visit, basePatient);
      expect(result.overallRisk, RiskLevel.YELLOW);
      expect(result.flags.any((f) => f.criterion == 'Mild Anemia'), isTrue);
    });

    test('✅ Age 17 should trigger a RED flag', () {
      final patient = Patient(id: 'p1', age: 17, currentWeek: 30, previousComplications: false, displayCode: 'P-001', lmpDate: DateTime.now(), ashaWorkerId: 'a1', village: 'v1', registeredAt: DateTime.now());
      final visit = Visit(id: 'v1', patientId: 'p1', visitDate: DateTime.now(), pregnancyWeek: 30, riskLevel: RiskLevel.GREEN, inputMethod: 'tap', createdAt: DateTime.now());
      final result = riskCalculator.calculate(visit, patient);
      expect(result.overallRisk, RiskLevel.RED);
      expect(result.flags.any((f) => f.criterion == 'High Risk Age'), isTrue);
    });
    
    test('✅ Age 18 should NOT trigger an age-related flag', () {
      final patient = Patient(id: 'p1', age: 18, currentWeek: 30, previousComplications: false, displayCode: 'P-001', lmpDate: DateTime.now(), ashaWorkerId: 'a1', village: 'v1', registeredAt: DateTime.now());
      final visit = Visit(id: 'v1', patientId: 'p1', visitDate: DateTime.now(), pregnancyWeek: 30, riskLevel: RiskLevel.GREEN, inputMethod: 'tap', createdAt: DateTime.now());
      final result = riskCalculator.calculate(visit, patient);
      expect(result.flags.any((f) => f.criterion == 'High Risk Age'), isFalse);
    });

    test('✅ Week 28 + no fetal movement should trigger a RED flag', () {
      final patient = Patient(id: 'p1', age: 25, currentWeek: 28, previousComplications: false, displayCode: 'P-001', lmpDate: DateTime.now(), ashaWorkerId: 'a1', village: 'v1', registeredAt: DateTime.now());
      final visit = Visit(id: 'v1', fetalMovement: false, patientId: 'p1', visitDate: DateTime.now(), pregnancyWeek: 28, riskLevel: RiskLevel.GREEN, inputMethod: 'tap', createdAt: DateTime.now());
      final result = riskCalculator.calculate(visit, patient);
      expect(result.overallRisk, RiskLevel.RED);
      expect(result.flags.any((f) => f.criterion == 'Absent Fetal Movement'), isTrue);
    });

    test('✅ Week 27 + no fetal movement should NOT trigger a flag', () {
      final patient = Patient(id: 'p1', age: 25, currentWeek: 27, previousComplications: false, displayCode: 'P-001', lmpDate: DateTime.now(), ashaWorkerId: 'a1', village: 'v1', registeredAt: DateTime.now());
      final visit = Visit(id: 'v1', fetalMovement: false, patientId: 'p1', visitDate: DateTime.now(), pregnancyWeek: 27, riskLevel: RiskLevel.GREEN, inputMethod: 'tap', createdAt: DateTime.now());
      final result = riskCalculator.calculate(visit, patient);
      expect(result.flags.any((f) => f.criterion == 'Absent Fetal Movement'), isFalse);
    });

    test('✅ Combination: BP RED + Hb YELLOW should result in overall RED', () {
      final visit = Visit(id: 'v1', systolicBp: 145, diastolicBp: 95, hemoglobin: 8.5, patientId: 'p1', visitDate: DateTime.now(), pregnancyWeek: 30, riskLevel: RiskLevel.GREEN, inputMethod: 'tap', createdAt: DateTime.now());
      final result = riskCalculator.calculate(visit, basePatient);
      expect(result.overallRisk, RiskLevel.RED, reason: "The highest risk level should prevail.");
      expect(result.flags.length, 2);
    });

    test('✅ All GREEN inputs should result in no flags and no escalation', () {
      final visit = Visit(id: 'v1', systolicBp: 120, diastolicBp: 80, hemoglobin: 11.5, patientId: 'p1', visitDate: DateTime.now(), pregnancyWeek: 30, riskLevel: RiskLevel.GREEN, inputMethod: 'tap', createdAt: DateTime.now());
      final result = riskCalculator.calculate(visit, basePatient);
      expect(result.overallRisk, RiskLevel.GREEN);
      expect(result.flags, isEmpty);
      expect(result.requiresEscalation, isFalse);
    });
  });
}