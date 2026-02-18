// lib/modules/voice/services/whisper_service.dart

import 'dart:async';
import 'dart:math';

/// A placeholder enum to guide the mock service on what kind of
/// transcription to return.
enum VoiceInputType { bloodPressure, hemoglobin, age, boolean, weight }

/// A mock implementation of the Whisper Tiny STT Service.
///
/// This class simulates the behavior of an on-device speech-to-text engine.
/// It introduces realistic delays and returns pre-defined, plausible Hindi
/// transcriptions based on the requested input type. This allows the rest of
/// the application to be built and tested as if a real STT model were integrated.
class WhisperService {
  bool _isInitialized = false;
  final Random _random = Random();

  /// Simulates loading the 39MB Whisper model into memory.
  /// In a real app, this would be a heavy, one-time operation.
  Future<void> initialize() async {
    if (_isInitialized) return;
    print("WhisperService: Loading whisper_tiny_hindi.bin model...");
    await Future.delayed(const Duration(milliseconds: 800)); // Simulate model loading
    _isInitialized = true;
    print("WhisperService: Model loaded and ready.");
  }

  bool get isReady => _isInitialized;

  /// Simulates recording audio and running on-device inference.
  ///
  /// @param inputType A hint to guide the mock response.
  /// @returns A Future<String> containing the simulated Hindi transcription.
  Future<String> transcribe(VoiceInputType inputType) async {
    if (!isReady) throw Exception("WhisperService not initialized.");

    print("WhisperService: Transcribing audio for input type: $inputType");
    // Simulate a 1.5 to 2.5 second processing delay for transcription.
    await Future.delayed(Duration(milliseconds: 1500 + _random.nextInt(1000)));

    final transcription = _getMockTranscription(inputType);
    print("WhisperService: Transcription result: '$transcription'");
    return transcription;
  }

  /// Returns a plausible, randomized Hindi transcription for a given vital.
  String _getMockTranscription(VoiceInputType inputType) {
    switch (inputType) {
      case VoiceInputType.bloodPressure:
        const options = [
          "ek sau chalis over nabbe",
          "135/85",
          "systolic ek sau tees diastolic pachaasi",
          "140 by 90"
        ];
        return options[_random.nextInt(options.length)];
      case VoiceInputType.hemoglobin:
        const options = ["saat point paanch", "8.2", "das", "gyarah point do"];
        return options[_random.nextInt(options.length)];
      case VoiceInputType.weight:
        const options = ["62 kg", "sattar kilo", "65.5"];
        return options[_random.nextInt(options.length)];
      case VoiceInputType.age:
        const options = ["28 saal", "aathais", "32 years"];
        return options[_random.nextInt(options.length)];
      case VoiceInputType.boolean:
        const options = ["haan", "ji haan", "nahi", "bilkul nahi"];
        return options[_random.nextInt(options.length)];
    }
  }
}