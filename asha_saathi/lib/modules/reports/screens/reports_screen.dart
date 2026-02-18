// lib/modules/reports/screens/reports_screen.dart

import 'package:flutter/material.dart';
import '../services/rch_generator.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  _ReportsScreenState createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _isLoading = false;
  final _generator = RCHGeneratorService();

  Future<void> _generateAndShare(String format) async {
    setState(() => _isLoading = true);

    try {
      if (format == 'PDF') {
        await _generator.generateRchPdf();
        // In a real app, trigger a share intent here
        _showSnackbar('PDF Report sent to Block Health Officer ✓', isSuccess: true);
      } else if (format == 'CSV') {
        final csvData = await _generator.generateRchCsv();
        // In a real app, trigger a share/download intent here
        print('--- CSV DATA ---\n$csvData\n--- END CSV ---');
        _showSnackbar('CSV data has been exported ✓', isSuccess: true);
      }
    } catch (e) {
      _showSnackbar('Error generating report: $e', isSuccess: false);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackbar(String message, {required bool isSuccess}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green[700] : Colors.red[700],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Reports'),
        backgroundColor: const Color(0xFF264653),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: _isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 20),
                    Text('Generating report, please wait...', style: TextStyle(fontSize: 16)),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildReportInfoCard(),
                  const SizedBox(height: 40),
                  _buildActionButton(
                    onPressed: () => _generateAndShare('PDF'),
                    label: 'Generate PDF Report',
                    icon: Icons.picture_as_pdf_rounded,
                    color: const Color(0xFFD32F2F),
                  ),
                  const SizedBox(height: 20),
                  _buildActionButton(
                    onPressed: () => _generateAndShare('CSV'),
                    label: 'Export as CSV Data',
                    icon: Icons.grid_on_rounded,
                    color: const Color(0xFF2E7D32),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildReportInfoCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(Icons.description_rounded, size: 48, color: Color(0xFF2A9D8F)),
            const SizedBox(height: 16),
            const Text(
              'Weekly RCH Register',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
            ),
            const SizedBox(height: 8),
            Text(
              'Week of: Feb 16 – 22, 2026',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            const Text(
              'This will generate the official report for all your patients and share it with the Block Health Officer.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return SizedBox(
      height: 64,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 28),
        label: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}