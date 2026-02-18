// lib/core/database/patient_dao.dart

import 'package:asha_saathi/core/database/database_helper.dart';
import 'package:asha_saathi/core/encryption/aes_encryption_service.dart';
import 'package:asha_saathi/modules/patient/models/patient_model.dart';

/// Data Access Object (DAO) for Patient data.
/// This class handles all CRUD (Create, Read, Update, Delete) operations
/// for the 'patients' table in the SQLite database.
/// It integrates with the AESEncryptionService to handle sensitive data.
class PatientDao {
  final dbHelper = DatabaseHelper.instance;
  final encryptionService = AESEncryptionService();

  /// Inserts a new patient into the database.
  /// The patient's name is encrypted before insertion.
  ///
  /// @param patient The Patient object to insert.
  /// @param encryptionKey The 32-character key for encryption.
  Future<int> insertPatient(Patient patient, String encryptionKey) async {
    final db = await dbHelper.database;
    // Create a new Patient object with the name already encrypted
    final encryptedPatient = Patient(
      id: patient.id,
      displayCode: patient.displayCode,
      encryptedName: encryptionService.encrypt(patient.encryptedName, encryptionKey), // Encrypt here
      ashaWorkerId: patient.ashaWorkerId,
      village: patient.village,
      lmpDate: patient.lmpDate,
      age: patient.age,
      firstPregnancy: patient.firstPregnancy,
      registeredAt: patient.registeredAt,
    );
    return await db.insert('patients', encryptedPatient.toMap());
  }

  /// Retrieves a single patient by their ID.
  /// The patient's name is decrypted upon retrieval.
  ///
  /// @param id The UUID of the patient.
  /// @param decryptionKey The 32-character key for decryption.
  /// @returns A Future<Patient?> containing the decrypted patient data.
  Future<Patient?> getPatientById(String id, String decryptionKey) async {
    final db = await dbHelper.database;
    final maps = await db.query('patients', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      final patient = Patient.fromMap(maps.first);
      // Return a new Patient object with the name decrypted
      return Patient(
        id: patient.id,
        displayCode: patient.displayCode,
        encryptedName: encryptionService.decrypt(patient.encryptedName, decryptionKey), // Decrypt here
        ashaWorkerId: patient.ashaWorkerId,
        village: patient.village,
        lmpDate: patient.lmpDate,
        age: patient.age,
        firstPregnancy: patient.firstPregnancy,
        registeredAt: patient.registeredAt,
        currentRisk: patient.currentRisk,
        lastVisitAt: patient.lastVisitAt,
      );
    }
    return null;
  }

  /// Retrieves all patients for a specific ASHA worker.
  /// Names are NOT decrypted in this list view for performance.
  /// Decryption should happen only when viewing a single patient's details.
  Future<List<Patient>> getAllPatientsForAsha(String ashaWorkerId) async {
    final db = await dbHelper.database;
    final maps = await db.query(
      'patients',
      where: 'asha_worker_id = ? AND is_deleted = 0',
      whereArgs: [ashaWorkerId],
      orderBy: 'last_visit_at DESC',
    );
    return List.generate(maps.length, (i) {
      // Note: encryptedName is passed through as-is.
      return Patient.fromMap(maps[i]);
    });
  }

  /// Updates a patient's record.
  Future<int> updatePatient(Patient patient) async {
    final db = await dbHelper.database;
    // Assume the name is already encrypted if it's being updated.
    // A better approach would be to handle this in a controller.
    return await db.update('patients', patient.toMap(), where: 'id = ?', whereArgs: [patient.id]);
  }

  /// Soft deletes a patient by setting the is_deleted flag.
  Future<int> softDeletePatient(String id) async {
    final db = await dbHelper.database;
    return await db.update(
      'patients',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}