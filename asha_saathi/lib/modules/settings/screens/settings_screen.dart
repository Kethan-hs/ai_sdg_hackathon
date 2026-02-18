// lib/modules/settings/screens/settings_screen.dart

import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // In a real app, these values would be loaded from a local preferences store
  // like SharedPreferences.
  final _phcDoctorNumberController = TextEditingController(text: '9876543210');
  final _blockOfficerNumberController = TextEditingController(text: '9876543211');

  void _saveSettings() {
    // Logic to save these numbers to SharedPreferences
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully!'),
        backgroundColor: Colors.green,
      ),
    );
    FocusScope.of(context).unfocus(); // Dismiss keyboard
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF264653),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader('Escalation Contacts'),
          _buildTextField(
            controller: _phcDoctorNumberController,
            label: 'PHC Doctor SMS Number',
            icon: Icons.medical_services_rounded,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _blockOfficerNumberController,
            label: 'Block Health Officer Report Number',
            icon: Icons.assignment_ind_rounded,
          ),
          const SizedBox(height: 32),
          _buildSectionHeader('App Information'),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('App Version'),
            subtitle: const Text('1.0.0 (Jhunjhunu Pilot)'),
          ),
          ListTile(
            leading: const Icon(Icons.sync_rounded),
            title: const Text('Last Synced'),
            subtitle: Text(DateTime.now().toString().substring(0, 16)),
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: _saveSettings,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2A9D8F),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Save Settings', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFFF4A261),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.phone,
    );
  }
}