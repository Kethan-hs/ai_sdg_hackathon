// lib/modules/dashboard/controllers/dashboard_controller.dart

import 'package:intl/intl.dart';

// Placeholder imports - in a real app, these would be correctly pathed.
import '../../../core/database/patient_dao.dart';
import '../../../core/database/visit_dao.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../patient/models/patient_model.dart';
import '../../risk_engine/engine/risk_calculator.dart';

// Represents the data needed for the dashboard UI.
class DashboardViewModel {
  final String ashaName;
  final String dailyBrief;
  final int totalPatients;
  final int highRiskCount;
  final int visitsDueToday;
  final List<Patient> priorityPatients;

  DashboardViewModel({
    required this.ashaName,
    required this.dailyBrief,
    required this.totalPatients,
    required this.highRiskCount,
    required this.visitsDueToday,
    required this.priorityPatients,
  });
}

class DashboardController {
  // Injected dependencies
  final PatientDao _patientDao = PatientDao();
  final AuthController _authController = AuthController(); // Assuming this is available

  /// Fetches and processes all data required for the dashboard.
  Future<DashboardViewModel> getDashboardData() async {
    // 1. Get current user and their patients
    final ashaWorker = _authController.currentUser;
    if (ashaWorker == null) throw Exception("User not logged in");

    // In a real app, the decrypted name would be managed securely.
    // For this example, we'll use a placeholder.
    final ashaName = "Kamla Ji"; // Placeholder for decrypted name

    final allPatients = await _patientDao.getAllPatientsForAsha(ashaWorker.id);

    // 2. Calculate stats
    final totalPatients = allPatients.length;
    final highRiskCount = allPatients.where((p) => p.currentRisk == RiskLevel.RED).length;

    // 3. Determine priority patients and visits due today
    final priorityPatients = _getPriorityPatients(allPatients);
    final visitsDueToday = _getVisitsDueTodayCount(allPatients);

    // 4. Generate the daily brief
    final dailyBrief = _generateDailyBrief(priorityPatients.length, highRiskCount);

    return DashboardViewModel(
      ashaName: ashaName,
      dailyBrief: dailyBrief,
      totalPatients: totalPatients,
      highRiskCount: highRiskCount,
      visitsDueToday: visitsDueToday,
      priorityPatients: priorityPatients,
    );
  }

  /// Sorts patients to determine the highest priority for visits.
  /// Order: RED risk -> YELLOW risk -> Overdue -> Due Today
  List<Patient> _getPriorityPatients(List<Patient> patients) {
    patients.sort((a, b) {
      // Sort by risk level first (RED > YELLOW > GREEN)
      if (a.currentRisk.index > b.currentRisk.index) return -1;
      if (a.currentRisk.index < b.currentRisk.index) return 1;

      // Then sort by urgency (e.g., overdue visits)
      // This logic would be more complex, checking lastVisitAt vs schedule
      return 0; // Placeholder for further sorting
    });
    // Return top 5-7 priority patients for the dashboard view
    return patients.take(5).toList();
  }

  int _getVisitsDueTodayCount(List<Patient> patients) {
    // Placeholder logic: In a real app, this would check each patient's
    // specific schedule (e.g., weekly, bi-weekly) against today's date.
    return patients.where((p) => p.currentRisk != RiskLevel.GREEN).length;
  }

  /// Generates a dynamic, spoken-style daily brief in Hindi.
  String _generateDailyBrief(int priorityVisits, int highRisk) {
    if (priorityVisits == 0) {
      return "आज कोई ज़रूरी विज़िट नहीं है। सब सामान्य है।";
    }
    String brief = "नमस्ते, आज आपको ${priorityVisits} मरीज़ों से ज़रूर मिलना है।";
    if (highRisk > 0) {
      brief += " ${highRisk} मरीज़ उच्च जोखिम में हैं, उन पर ज़्यादा ध्यान दें।";
    }
    return brief;
  }
}