// lib/core/constants/sms_templates.dart

class SmsTemplates {
  SmsTemplates._();

  /// Generates the structured, anonymized SMS alert for the PHC doctor.
  ///
  /// @param patientCode Anonymized patient ID (e.g., P-0042).
  /// @param village The patient's village.
  /// @param riskReasons A concatenated string of risk criteria (e.g., "Severe Anemia, High BP").
  /// @param pregnancyWeek The patient's current gestational week.
  /// @param ashaName The name of the ASHA worker.
  /// @param ashaPhone The contact number of the ASHA worker.
  /// @returns A formatted string ready to be sent via SMS.
  static String highRiskAlert({
    required String patientCode,
    required String village,
    required String riskReasons,
    required int pregnancyWeek,
    required String ashaName,
    required String ashaPhone,
  }) {
    return "ASHA SAATHI ALERT\n"
        "ID: $patientCode\n"
        "Village: $village\n"
        "Risk: $riskReasons\n"
        "Week: $pregnancyWeek\n"
        "ASHA: $ashaName $ashaPhone\n"
        "Reply: 1=Ambulance 2=CallASHA 3=Tele";
  }
}