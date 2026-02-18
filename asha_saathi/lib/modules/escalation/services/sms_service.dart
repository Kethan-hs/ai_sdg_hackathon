// lib/modules/escalation/services/sms_service.dart

import 'dart:math';

/// A mock implementation of the native SMS sending service.
///
/// This class simulates the behavior of the `telephony` package. It introduces
/// a chance of failure to test the offline queuing mechanism of the
/// EscalationController.
class SmsService {
  final Random _random = Random();

  /// Simulates sending an SMS message to a recipient.
  /// There is a 30% chance of this operation failing to simulate poor network
  /// connectivity in a rural area.
  ///
  /// @param phoneNumber The PHC doctor's phone number.
  /// @param message The formatted SMS content.
  /// @returns A Future<bool> indicating whether the SMS was sent successfully.
  Future<bool> sendSms(String phoneNumber, String message) async {
    print("SmsService: Attempting to send SMS to $phoneNumber...");
    print("SmsService: Message body:\n$message");

    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 1200 + _random.nextInt(1500)));

    // 70% chance of success, 30% chance of failure
    if (_random.nextDouble() > 0.3) {
      print("SmsService: SMS sent successfully.");
      return true;
    } else {
      print("SmsService: FAILED to send SMS. No network signal.");
      return false;
    }
  }
}