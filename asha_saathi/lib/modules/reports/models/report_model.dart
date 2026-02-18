// lib/modules/reports/models/report_model.dart

import '../../risk_engine/engine/risk_calculator.dart'; // For RiskLevel

/// Represents a single, formatted entry for the Rajasthan NHM RCH Register.
/// This model is populated by the RCHGeneratorService by combining data
/// from patient and visit records.
class RCHRegisterEntry {
  final String patientCode; // Anonymized, e.g., P-0042
  final String village;
  final int pregnancyWeek;
  final DateTime lastVisitDate;
  final double? lastHemoglobin;
  final String? lastBPReading; // Formatted as "SYS/DIA"
  final RiskLevel currentRisk;
  final bool referredToPHC;
  final String? referralReason;

  RCHRegisterEntry({
    required this.patientCode,
    required this.village,
    required this.pregnancyWeek,
    required this.lastVisitDate,
    this.lastHemoglobin,
    this.lastBPReading,
    required this.currentRisk,
    this.referredToPHC = false,
    this.referralReason,
  });

  /// Converts the entry into a list of strings for CSV generation.
  List<String> toCsvRow() {
    return [
      patientCode,
      village,
      pregnancyWeek.toString(),
      '${lastVisitDate.day}/${lastVisitDate.month}/${lastVisitDate.year}',
      lastHemoglobin?.toString() ?? 'N/A',
      lastBPReading ?? 'N/A',
      currentRisk.toString().split('.').last,
      referredToPHC ? 'Yes' : 'No',
      referralReason ?? '',
    ];
  }

  static List<String> getCsvHeader() {
    return [
      'Patient Code',
      'Village',
      'Pregnancy Week',
      'Last Visit Date',
      'Last Hemoglobin',
      'Last BP Reading',
      'Current Risk',
      'Referred to PHC',
      'Referral Reason',
    ];
  }
}```


