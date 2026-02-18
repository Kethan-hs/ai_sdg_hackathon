// lib/modules/auth/screens/pin_login_screen.dart

import 'package:flutter/material.dart';
// Placeholder for AuthController
import '../controllers/auth_controller.dart';

class PinLoginScreen extends StatefulWidget {
  const PinLoginScreen({Key? key}) : super(key: key);

  @override
  _PinLoginScreenState createState() => _PinLoginScreenState();
}

class _PinLoginScreenState extends State<PinLoginScreen> {
  String _enteredPin = '';
  bool _isLoading = false;
  String? _errorMessage;

  // This would be injected via Riverpod or another state management solution
  final AuthController _authController = AuthController();

  void _onNumberPressed(String value) {
    if (_isLoading) return;
    setState(() {
      if (_enteredPin.length < 6) {
        _enteredPin += value;
        _errorMessage = null;
      }
    });
  }

  void _onBackspacePressed() {
    if (_isLoading) return;
    setState(() {
      if (_enteredPin.isNotEmpty) {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      }
    });
  }

  Future<void> _onLoginPressed() async {
    if (_enteredPin.length < 4) {
      setState(() {
        _errorMessage = 'PIN must be at least 4 digits';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // In a real app, get a stable device ID
    const String deviceId = 'unique-device-id-placeholder';
    final bool success = await _authController.login(_enteredPin, deviceId);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (success) {
          // Navigate to Dashboard
          // Navigator.of(context).pushReplacementNamed('/dashboard');
          print("Navigate to Dashboard!");
        } else {
          _errorMessage = 'गलत PIN. कृपया दोबारा प्रयास करें।';
          _enteredPin = '';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEFAE0), // Cream
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'ASHA Saathi',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF264653), // Dark Blue
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'अपना PIN डालें',
              style: TextStyle(
                fontSize: 22,
                color: const Color(0xFF2A9D8F), // Teal
              ),
            ),
            const SizedBox(height: 24),
            _buildPinDisplay(),
            const SizedBox(height: 24),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: TextStyle(color: const Color(0xFFE76F51), fontSize: 16),
              ),
            const Spacer(),
            _buildNumpad(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPinDisplay() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index < _enteredPin.length
                ? const Color(0xFF264653)
                : Colors.transparent,
            border: Border.all(color: const Color(0xFF264653), width: 2),
          ),
        );
      }),
    );
  }

  Widget _buildNumpad() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['1', '2', '3'].map((e) => _buildNumpadButton(e)).toList(),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['4', '5', '6'].map((e) => _buildNumpadButton(e)).toList(),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['7', '8', '9'].map((e) => _buildNumpadButton(e)).toList(),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(width: 80, height: 80),
            _buildNumpadButton('0'),
            _buildNumpadButton('⌫', onPressed: _onBackspacePressed),
          ],
        ),
      ],
    );
  }

  Widget _buildNumpadButton(String value, {VoidCallback? onPressed}) {
    return SizedBox(
      width: 80,
      height: 80,
      child: ElevatedButton(
        onPressed: onPressed ?? () => _onNumberPressed(value),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF264653),
          shape: const CircleBorder(),
          elevation: 4,
        ),
        child: Text(
          value,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}