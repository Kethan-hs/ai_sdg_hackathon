// lib/modules/dashboard/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import '../controllers/dashboard_controller.dart';
import '../../patient/models/patient_model.dart';
import '../../risk_engine/engine/risk_calculator.dart'; // For RiskLevel

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<DashboardViewModel> _dashboardData;
  final DashboardController _controller = DashboardController();

  @override
  void initState() {
    super.initState();
    _dashboardData = _controller.getDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7), // Light grey background
      appBar: AppBar(
        backgroundColor: const Color(0xFF264653), // Dark Blue
        title: const Text('ASHA Saathi Dashboard', style: TextStyle(fontFamily: 'Poppins')),
        actions: [
          // Offline indicator
          Row(
            children: [
              Icon(Icons.wifi_off, color: Colors.white70),
              SizedBox(width: 4),
              Text('Offline', style: TextStyle(color: Colors.white70)),
              SizedBox(width: 16),
            ],
          ),
        ],
      ),
      body: FutureBuilder<DashboardViewModel>(
        future: _dashboardData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('No data available.'));
          }

          final data = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _dashboardData = _controller.getDashboardData();
              });
            },
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildDailyBrief(data.ashaName, data.dailyBrief),
                const SizedBox(height: 24),
                _buildStatsGrid(data),
                const SizedBox(height: 24),
                _buildPriorityList(data.priorityPatients),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Navigate to the full patient list screen
        },
        icon: const Icon(Icons.people),
        label: const Text('All Patients'),
        backgroundColor: const Color(0xFF2A9D8F), // Teal
      ),
    );
  }

  Widget _buildDailyBrief(String ashaName, String brief) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'नमस्ते, $ashaName 🙏',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
                color: const Color(0xFF264653),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              brief,
              style: const TextStyle(fontSize: 18, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(DashboardViewModel data) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _StatCard(label: 'कुल मरीज़', value: data.totalPatients.toString(), color: const Color(0xFF2A9D8F)),
        _StatCard(label: 'उच्च जोखिम', value: data.highRiskCount.toString(), color: const Color(0xFFD32F2F)),
        _StatCard(label: 'आज की विज़िट', value: data.visitsDueToday.toString(), color: const Color(0xFFF4A261)),
        _StatCard(label: 'रिपोर्ट स्थिति', value: 'Submitted ✅', color: const Color(0xFF2E7D32)),
      ],
    );
  }

  Widget _buildPriorityList(List<Patient> patients) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'आज की प्राथमिकता सूची',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
        ),
        const SizedBox(height: 12),
        if (patients.isEmpty)
          const Text('आज कोई प्राथमिकता मरीज़ नहीं है।'),
        ...patients.map((patient) => _PatientPriorityCard(patient: patient)),
      ],
    );
  }
}

// --- Custom Widgets for DashboardScreen ---

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatientPriorityCard extends StatelessWidget {
  final Patient patient;
  const _PatientPriorityCard({required this.patient});

  Color _getRiskColor(RiskLevel risk) {
    switch (risk) {
      case RiskLevel.RED: return const Color(0xFFD32F2F);
      case RiskLevel.YELLOW: return const Color(0xFFF57F17);
      default: return const Color(0xFF2E7D32);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: _getRiskColor(patient.currentRisk), width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        title: Text(
          // In a real app, this would be decrypted just-in-time
          'Patient ${patient.displayCode}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        subtitle: Text(
          '${patient.village} • Last Visit: ${patient.lastVisitAt != null ? "Some date" : "N/A"}',
          style: const TextStyle(fontSize: 14),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // Navigate to Patient Detail Screen
        },
      ),
    );
  }
}