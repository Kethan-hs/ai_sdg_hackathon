// lib/modules/voice/widgets/voice_input_widget.dart

import 'package:flutter/material.dart';
import '../services/whisper_service.dart';
import '../services/voice_parser.dart';

enum VoiceWidgetState { idle, recording, processing, success, error }

class VoiceInputWidget extends StatefulWidget {
  final VoiceInputType inputType;
  final String label;
  final Function(dynamic data) onDataReceived;

  const VoiceInputWidget({
    Key? key,
    required this.inputType,
    required this.label,
    required this.onDataReceived,
  }) : super(key: key);

  @override
  _VoiceInputWidgetState createState() => _VoiceInputWidgetState();
}

class _VoiceInputWidgetState extends State<VoiceInputWidget> with SingleTickerProviderStateMixin {
  VoiceWidgetState _state = VoiceWidgetState.idle;
  String _transcribedText = '';
  dynamic _parsedData;

  // Injected services
  final WhisperService _whisperService = WhisperService(); // Singleton instance
  final VoiceParser _voiceParser = VoiceParser();

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _whisperService.initialize(); // Ensure model is loading
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _handleMicPress() async {
    if (_state == VoiceWidgetState.recording || _state == VoiceWidgetState.processing) return;

    setState(() {
      _state = VoiceWidgetState.recording;
      _transcribedText = 'सुन रहे हैं...';
    });

    // Simulate a 2-second recording time
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _state = VoiceWidgetState.processing;
      _transcribedText = 'प्रोसेस हो रहा है...';
    });

    try {
      final transcription = await _whisperService.transcribe(widget.inputType);
      _processTranscription(transcription);
    } catch (e) {
      setState(() {
        _state = VoiceWidgetState.error;
        _transcribedText = 'कुछ गलत हुआ। फिर से प्रयास करें।';
      });
    }
  }

  void _processTranscription(String text) {
    dynamic data;
    String displayText = text;

    switch (widget.inputType) {
      case VoiceInputType.bloodPressure:
        data = _voiceParser.extractBP(text);
        displayText = '"${text}"\nResult: ${data.systolic}/${data.diastolic}';
        break;
      case VoiceInputType.hemoglobin:
        data = _voiceParser.extractHemoglobin(text);
        displayText = '"${text}"\nResult: ${data} g/dL';
        break;
      case VoiceInputType.boolean:
        data = _voiceParser.extractBoolean(text);
        displayText = '"${text}"\nResult: ${data == true ? "Yes" : "No"}';
        break;
      default:
        data = text;
    }

    if (data != null && (data is! Map || data.systolic != null)) {
      setState(() {
        _state = VoiceWidgetState.success;
        _transcribedText = displayText;
        _parsedData = data;
      });
      widget.onDataReceived(_parsedData);
    } else {
      setState(() {
        _state = VoiceWidgetState.error;
        _transcribedText = '"${text}"\nसमझ नहीं आया। कृपया दोबारा बोलें।';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    _state == VoiceWidgetState.idle ? 'बोलने के लिए माइक दबाएं' : _transcribedText,
                    style: TextStyle(fontSize: 16, color: _state == VoiceWidgetState.error ? Colors.red : Colors.black54),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            _buildMicButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildMicButton() {
    Color buttonColor;
    Widget buttonIcon;

    switch (_state) {
      case VoiceWidgetState.recording:
        buttonColor = Colors.red.withOpacity(0.8);
        buttonIcon = FadeTransition(
          opacity: _animationController,
          child: const Icon(Icons.mic, color: Colors.white, size: 32),
        );
        break;
      case VoiceWidgetState.processing:
        buttonColor = Colors.orange;
        buttonIcon = const SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
        );
        break;
      case VoiceWidgetState.success:
        buttonColor = const Color(0xFF2E7D32); // Green
        buttonIcon = const Icon(Icons.check, color: Colors.white, size: 32);
        break;
      case VoiceWidgetState.error:
        buttonColor = Colors.red;
        buttonIcon = const Icon(Icons.replay, color: Colors.white, size: 32);
        break;
      default: // idle
        buttonColor = const Color(0xFF2A9D8F); // Teal
        buttonIcon = const Icon(Icons.mic, color: Colors.white, size: 32);
    }

    return SizedBox(
      width: 64,
      height: 64,
      child: ElevatedButton(
        onPressed: _handleMicPress,
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
        ),
        child: buttonIcon,
      ),
    );
  }
}