// lib/core/utils/anonymizer.dart

import 'dart:convert';
import 'package:crypto/crypto.dart';

/// A utility class for creating non-reversible, anonymized identifiers.
/// This is a critical component for ensuring patient privacy when syncing data
/// to a central server.
class Anonymizer {
  Anonymizer._();

  /// Creates a SHA-256 hash of a patient's local UUID combined with a static salt.
  /// The resulting hash is a unique, anonymized identifier that can be safely
  /// stored on a server without revealing the original patient ID.
  ///
  /// @param patientUuid The local, unique identifier for the patient.
  /// @returns A hex-encoded SHA-256 string representing the anonymized ID.
  static String anonymizePatientId(String patientUuid) {
    // A static, secret salt stored within the app. This ensures that even if
    // the hashing algorithm is known, the original ID cannot be regenerated
    // without this salt.
    const String salt = "Rajasthan_NHM_Pilot_Data_Protection_Salt_2026";
    final String combined = patientUuid + salt;

    final bytes = utf8.encode(combined);
    final digest = sha256.convert(bytes);

    return digest.toString();
  }
}