// lib/modules/voice/services/voice_parser.dart

/// A utility class to parse structured medical data from raw Hindi text
/// transcribed by the Whisper service.
class VoiceParser {
  // A map to convert Hindi number words to digits.
  static const Map<String, String> _hindiNumberWords = {
    'zero': '0', 'shunya': '0',
    'ek': '1', 'one': '1',
    'do': '2', 'two': '2',
    'teen': '3', 'three': '3',
    'char': '4', 'chaar': '4', 'four': '4',
    'paanch': '5', 'panch': '5', 'five': '5',
    'che': '6', 'chhah': '6', 'six': '6',
    'saat': '7', 'seven': '7',
    'aath': '8', 'eight': '8',
    'nau': '9', 'no': '9', 'nine': '9',
    'das': '10',
    'gyarah': '11', 'barah': '12', 'terah': '13', 'chaudah': '14', 'pandrah': '15',
    'solah': '16', 'satrah': '17', 'atharah': '18', 'unnees': '19', 'bees': '20',
    'tees': '30', 'chalis': '40', 'pachaas': '50', 'saath': '60', 'sattar': '70',
    'assi': '80', 'nabbe': '90', 'sau': '100',
  };

  /// Pre-processes text by replacing Hindi number words with digits.
  String _normalizeText(String text) {
    String lowerText = text.toLowerCase();
    // Replace number words with digits for easier regex parsing
    for (var entry in _hindiNumberWords.entries) {
      lowerText = lowerText.replaceAll(entry.key, entry.value);
    }
    // Handle compound numbers like "ek sau chalis" -> "1 100 40" -> "140"
    lowerText = lowerText.replaceAllMapped(RegExp(r'(\d+)\s+100\s+(\d+)'), (m) => '${m[1]}${m[2]}');
    lowerText = lowerText.replaceAllMapped(RegExp(r'100\s+(\d+)'), (m) => '1${m[1]}');
    return lowerText;
  }

  /// Extracts Blood Pressure readings.
  /// Handles formats like: "140/90", "140 over 90", "systolic 140 diastolic 90".
  ({int? systolic, int? diastolic}) extractBP(String text) {
    final normalized = _normalizeText(text);
    
    // Pattern 1: 140/90 or 140 by 90
    RegExp pattern1 = RegExp(r'(\d{2,3})\s*[\/by|over]+\s*(\d{2,3})');
    Match? match1 = pattern1.firstMatch(normalized);
    if (match1 != null) {
      return (systolic: int.tryParse(match1.group(1)!), diastolic: int.tryParse(match1.group(2)!));
    }

    // Pattern 2: systolic 140 diastolic 90
    RegExp pattern2 = RegExp(r'systolic\s*(\d{2,3})\s*diastolic\s*(\d{2,3})');
    Match? match2 = pattern2.firstMatch(normalized);
    if (match2 != null) {
      return (systolic: int.tryParse(match2.group(1)!), diastolic: int.tryParse(match2.group(2)!));
    }

    return (systolic: null, diastolic: null);
  }

  /// Extracts Hemoglobin values.
  /// Handles formats like: "7.5", "saat point paanch".
  double? extractHemoglobin(String text) {
    final normalized = _normalizeText(text).replaceAll('point', '.');
    RegExp pattern = RegExp(r'(\d+\.?\d*)');
    Match? match = pattern.firstMatch(normalized);
    if (match != null) {
      return double.tryParse(match.group(1)!);
    }
    return null;
  }

  /// Extracts a boolean (yes/no) value.
  /// Handles: "haan", "ji haan", "nahi", "bilkul nahi".
  bool? extractBoolean(String text) {
    final lowerText = text.toLowerCase();
    if (lowerText.contains('haan') || lowerText.contains('yes')) {
      return true;
    }
    if (lowerText.contains('nahi') || lowerText.contains('no')) {
      return false;
    }
    return null;
  }
}