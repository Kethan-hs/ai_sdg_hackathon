// lib/modules/patient/screens/visit_entry_screen.dart (Refactored for Voice Input)

import 'package:flutter/material.dart';

// Placeholder imports
import '../../risk_engine/engine/risk_calculator.dart';
import '../models/patient_model.dart';
import '../models/visit_model.dart';
import '../../voice/widgets/voice_input_widget.dart';
import '../../voice/services/whisper_service.dart'; // For VoiceInputType

class VisitEntryScreen extends StatefulWidget {
  final Patient patient;
  const VisitEntryScreen({Key? key, required this.patient}) : super(key: key);

  @override
  _VisitEntryScreenState createState() => _VisitEntryScreenState();
}

class _VisitEntryScreenState extends State<VisitEntryScreen> {
  final _riskCalculator = RiskCalculator();
  final Map<VoiceInputType, dynamic> _visitData = {};
  bool _canCalculateRisk = false;

  void _updateVisitData(VoiceInputType type, dynamic data) {
    setState(() {
      _visitData[type] = data;
      // Check if all necessary data points have been collected
      _canCalculateRisk = _visitData.containsKey(VoiceInputType.bloodPressure) &&
                          _visitData.containsKey(VoiceInputType.hemoglobin);
    });
  }

  void _handleSubmit() {
    if (!_canCalculateRisk) return;

    final bpData = _visitData[VoiceInputType.bloodPressure] as ({int? systolic, int? diastolic});
    final hbData = _visitData[VoiceInputType.hemoglobin] as double?;
    final fetalMovementData = _visitData[VoiceInputType.boolean] as bool?;

    final newVisit = Visit(
      id: 'visit-uuid-placeholder',
      patientId: widget.patient.id,
      visitDate: DateTime.now(),
      systolicBp: bpData.systolic,
      diastolicBp: bpData.diastolic,
      hemoglobin: hbData,
      fetalMovement: fetalMovementData,
      pregnancyWeek: 32, // Placeholder, would be calculated from patient.lmpDate
      riskLevel: RiskLevel.GREEN, // Default, will be overwritten
      inputMethod: 'voice',
      createdAt: DateTime.now(),
    );

    final riskResult = _riskCalculator.calculate(newVisit, widget.patient);
    _showRiskResultDialog(riskResult);
  }

  void _showRiskResultDialog(RiskResult result) {
    Color riskColor = result.overallRisk == RiskLevel.RED
        ? const Color(0xFFD32F2F)
        : result.overallRisk == RiskLevel.YELLOW
            ? const Color(0xFFF57F17)
            : const Color(0xFF2E7D32);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: riskColor, width: 4),
          borderRadius: BorderRadius.circular(12),
        ),
        title: Text(
          'Risk Result: ${result.overallRisk.toString().split('.').last}',
          style: TextStyle(fontWeight: FontWeight.bold, color: riskColor),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: result.flags.isEmpty
                ? [const Text('कोई जोखिम नहीं मिला। (No risks found.)')]
                : result.flags.map((flag) => Text('• ${flag.hindiMessage}')).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              if (result.requiresEscalation) {
                // Navigate to the new Escalation Screen
                // Navigator.of(context).push(MaterialPageRoute(builder: (_) => EscalationScreen(result: result)));
                print("NAVIGATING TO ESCALATION SCREEN with result for patient ${result.patientId}");
              } else {
                Navigator.of(context).pop(); // Go back from visit screen
              }
            },
            child: Text(result.requiresEscalation ? 'आगे बढ़ें (Proceed)' : 'ठीक है (OK)'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Voice Visit for P-${widget.patient.displayCode}'),
        backgroundColor: const Color(0xFF264653),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          VoiceInputWidget(
            label: 'रक्तचाप (Blood Pressure)',
            inputType: VoiceInputType.bloodPressure,
            onDataReceived: (data) => _updateVisitData(VoiceInputType.bloodPressure, data),
          ),
          VoiceInputWidget(
            label: 'हीमोग्लोबिन (Hemoglobin)',
            inputType: VoiceInputType.hemoglobin,
            onDataReceived: (data) => _updateVisitData(VoiceInputType.hemoglobin, data),
          ),
          // Only show fetal movement widget if patient is >= 28 weeks
          if (widget.patient.currentWeek >= 28)
            VoiceInputWidget(
              label: 'बच्चे की हरकत (Fetal Movement)',
              inputType: VoiceInputType.boolean,
              onDataReceived: (data) => _updateVisitData(VoiceInputType.boolean, data),
            ),
          const SizedBox(height: 30),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 60,
      child: ElevatedButton(
        onPressed: _canCalculateRisk ? _handleSubmit : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF4A261), // Saffron
          disabledBackgroundColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text(
          'Calculate Risk',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF264653)),
        ),
      ),
    );
  }
}```

