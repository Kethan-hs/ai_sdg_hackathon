// lib/modules/reports/services/rch_generator.dart

import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:io'; // Used for mock file saving

// Placeholder imports
import '../models/report_model.dart';
import '../../patient/models/patient_model.dart';
import '../../patient/models/visit_model.dart';
import '../../risk_engine/engine/risk_calculator.dart';

/// A service to generate RCH Register reports in CSV and PDF formats.
class RCHGeneratorService {
  /// Fetches patient and visit data and transforms it into a list of RCHRegisterEntry objects.
  /// In a real app, this would take DAOs as dependencies and query the database.
  Future<List<RCHRegisterEntry>> _getReportData() async {
    // MOCK DATA: Simulating fetching from PatientDao and VisitDao
    print("RCHGenerator: Fetching patient and visit data from database...");
    await Future.delayed(const Duration(seconds: 1)); // Simulate DB query

    // Create mock patients and their latest visits
    final patient1 = Patient(id: 'p1', displayCode: 'P-0042', village: 'Chandpur', currentRisk: RiskLevel.RED, lmpDate: DateTime.now(), age: 28, firstPregnancy: false, ashaWorkerId: 'asha1', registeredAt: DateTime.now(), lastVisitAt: DateTime(2026, 2, 18));
    final visit1 = Visit(id: 'v1', patientId: 'p1', systolicBp: 145, diastolicBp: 92, pregnancyWeek: 34, visitDate: DateTime(2026, 2, 18), riskLevel: RiskLevel.RED, inputMethod: 'voice', createdAt: DateTime.now());

    final patient2 = Patient(id: 'p2', displayCode: 'P-0017', village: 'Pilani', currentRisk: RiskLevel.YELLOW, lmpDate: DateTime.now(), age: 22, firstPregnancy: true, ashaWorkerId: 'asha1', registeredAt: DateTime.now(), lastVisitAt: DateTime(2026, 2, 17));
    final visit2 = Visit(id: 'v2', patientId: 'p2', hemoglobin: 9.5, pregnancyWeek: 28, visitDate: DateTime(2026, 2, 17), riskLevel: RiskLevel.YELLOW, inputMethod: 'voice', createdAt: DateTime.now());

    final patient3 = Patient(id: 'p3', displayCode: 'P-0031', village: 'Khetri', currentRisk: RiskLevel.GREEN, lmpDate: DateTime.now(), age: 26, firstPregnancy: false, ashaWorkerId: 'asha1', registeredAt: DateTime.now(), lastVisitAt: DateTime(2026, 2, 19));
    final visit3 = Visit(id: 'v3', patientId: 'p3', systolicBp: 110, diastolicBp: 70, hemoglobin: 11.2, pregnancyWeek: 30, visitDate: DateTime(2026, 2, 19), riskLevel: RiskLevel.GREEN, inputMethod: 'tap', createdAt: DateTime.now());

    final entries = [
      RCHRegisterEntry(
        patientCode: patient1.displayCode,
        village: patient1.village,
        pregnancyWeek: visit1.pregnancyWeek,
        lastVisitDate: visit1.visitDate,
        lastBPReading: '${visit1.systolicBp}/${visit1.diastolicBp}',
        currentRisk: patient1.currentRisk,
        referredToPHC: true,
        referralReason: 'Hypertension / Preeclampsia Risk',
      ),
      RCHRegisterEntry(
        patientCode: patient2.displayCode,
        village: patient2.village,
        pregnancyWeek: visit2.pregnancyWeek,
        lastVisitDate: visit2.visitDate,
        lastHemoglobin: visit2.hemoglobin,
        currentRisk: patient2.currentRisk,
      ),
      RCHRegisterEntry(
        patientCode: patient3.displayCode,
        village: patient3.village,
        pregnancyWeek: visit3.pregnancyWeek,
        lastVisitDate: visit3.visitDate,
        lastBPReading: '${visit3.systolicBp}/${visit3.diastolicBp}',
        lastHemoglobin: visit3.hemoglobin,
        currentRisk: patient3.currentRisk,
      ),
    ];
    print("RCHGenerator: Data processed into ${entries.length} report entries.");
    return entries;
  }

  /// Generates a CSV string from the RCH register data.
  Future<String> generateRchCsv() async {
    final data = await _getReportData();
    final List<List<String>> csvData = [
      RCHRegisterEntry.getCsvHeader(),
      ...data.map((entry) => entry.toCsvRow()),
    ];
    String csv = const ListToCsvConverter().convert(csvData);
    print("RCHGenerator: CSV content generated successfully.");
    return csv;
  }

  /// Generates a PDF document from the RCH register data.
  Future<void> generateRchPdf() async {
    final data = await _getReportData();
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (context) => _buildPdfHeader(),
        build: (context) => [
          _buildPdfTable(data),
        ],
      ),
    );

    // In a real app, use path_provider and file_dialog to save the file.
    // For this simulation, we'll just print a success message.
    // final file = File("rch_report.pdf");
    // await file.writeAsBytes(await pdf.save());
    print("RCHGenerator: PDF document generated successfully. (Simulated save)");
  }

  pw.Widget _buildPdfHeader() {
    return pw.Container(
      alignment: pw.Alignment.center,
      margin: const pw.EdgeInsets.only(bottom: 20.0),
      child: pw.Column(
        children: [
          pw.Text('ASHA Saathi - RCH Register Summary', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
          pw.Text('Week of Feb 16–22, 2026 | Jhunjhunu District', style: const pw.TextStyle(fontSize: 14)),
          pw.Divider(thickness: 1),
        ],
      ),
    );
  }

  pw.Widget _buildPdfTable(List<RCHRegisterEntry> data) {
    final headers = RCHRegisterEntry.getCsvHeader();
    final tableData = data.map((entry) => entry.toCsvRow()).toList();

    return pw.Table.fromTextArray(
      headers: headers,
      data: tableData,
      border: pw.TableBorder.all(),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      cellHeight: 30,
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.center,
        4: pw.Alignment.centerRight,
        5: pw.Alignment.center,
      },
    );
  }
}