// lib/core/database/visit_dao.dart

import 'package:asha_saathi/core/database/database_helper.dart';
import 'package:asha_saathi/core/encryption/aes_encryption_service.dart';
import 'package:asha_saathi/modules/patient/models/visit_model.dart';

/// Data Access Object (DAO) for Visit data.
/// This class handles all CRUD operations for the 'visits' table.
class VisitDao {
  final dbHelper = DatabaseHelper.instance;
  final encryptionService = AESEncryptionService();

  /// Inserts a new visit into the database.
  /// Encrypts the visit notes if they exist.
  ///
  /// @param visit The Visit object to insert.
  /// @param encryptionKey The 32-character key for encryption.
  Future<int> insertVisit(Visit visit, String encryptionKey) async {
    final db = await dbHelper.database;
    Visit visitToInsert = visit;

    // If there are notes, encrypt them before saving
    if (visit.encryptedNotes != null && visit.encryptedNotes!.isNotEmpty) {
      final encrypted = encryptionService.encrypt(visit.encryptedNotes!, encryptionKey);
      visitToInsert = Visit(
        id: visit.id,
        patientId: visit.patientId,
        visitDate: visit.visitDate,
        riskLevel: visit.riskLevel,
        inputMethod: visit.inputMethod,
        createdAt: visit.createdAt,
        pregnancyWeek: visit.pregnancyWeek,
        encryptedNotes: encrypted, // Use the encrypted notes
        // copy other fields
        hemoglobin: visit.hemoglobin,
        systolicBp: visit.systolicBp,
        diastolicBp: visit.diastolicBp,
        weight: visit.weight,
        fetalMovement: visit.fetalMovement,
        gestationalDiabetes: visit.gestationalDiabetes,
      );
    }
    
    return await db.insert('visits', visitToInsert.toMap());
  }

  /// Retrieves all visits for a specific patient.
  /// Notes are NOT decrypted here for performance; they should be decrypted
  /// only when a specific visit is viewed in detail.
  Future<List<Visit>> getVisitsForPatient(String patientId) async {
    final db = await dbHelper.database;
    final maps = await db.query(
      'visits',
      where: 'patient_id = ? AND is_deleted = 0',
      whereArgs: [patientId],
      orderBy: 'visit_date DESC',
    );

    return List.generate(maps.length, (i) {
      return Visit.fromMap(maps[i]);
    });
  }
  
  // Additional methods like getVisitById (with decryption), updateVisit, etc.
  // would be added here as needed.
}```

