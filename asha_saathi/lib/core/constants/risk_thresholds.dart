// lib/core/database/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static const _databaseName = "AshaSaathi.db";
  static const _databaseVersion = 1;

  // Make this a singleton class
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  // Only have a single app-wide reference to the database
  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Open the database and create it if it doesn't exist
  _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(path,
        version: _databaseVersion, onCreate: _onCreate);
  }

  // SQL code to create the database tables
  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE asha_workers (
        id TEXT PRIMARY KEY,
        asha_id TEXT UNIQUE NOT NULL,
        encrypted_name TEXT NOT NULL,
        district TEXT NOT NULL,
        block TEXT NOT NULL,
        pin_hash TEXT NOT NULL,
        registered_at INTEGER NOT NULL,
        last_sync_at INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE patients (
        id TEXT PRIMARY KEY,
        display_code TEXT UNIQUE NOT NULL,
        encrypted_name TEXT NOT NULL,
        asha_worker_id TEXT NOT NULL,
        village TEXT NOT NULL,
        lmp_date INTEGER NOT NULL,
        age INTEGER NOT NULL,
        first_pregnancy INTEGER NOT NULL,
        previous_complications INTEGER DEFAULT 0,
        current_risk TEXT DEFAULT 'GREEN',
        registered_at INTEGER NOT NULL,
        last_visit_at INTEGER,
        is_delivered INTEGER DEFAULT 0,
        delivery_date INTEGER,
        is_deleted INTEGER DEFAULT 0, -- For soft deletes
        FOREIGN KEY (asha_worker_id) REFERENCES asha_workers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE visits (
        id TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        visit_date INTEGER NOT NULL,
        hemoglobin REAL,
        systolic_bp INTEGER,
        diastolic_bp INTEGER,
        weight REAL,
        fetal_movement INTEGER, -- 1 for true, 0 for false, NULL if not applicable
        gestational_diabetes INTEGER,
        pregnancy_week INTEGER NOT NULL,
        encrypted_notes TEXT,
        risk_level TEXT NOT NULL,
        input_method TEXT NOT NULL, -- 'voice' or 'tap'
        asha_challenged INTEGER DEFAULT 0,
        challenge_reason TEXT,
        created_at INTEGER NOT NULL,
        is_deleted INTEGER DEFAULT 0,
        FOREIGN KEY (patient_id) REFERENCES patients(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE alerts (
        id TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        visit_id TEXT NOT NULL,
        risk_criteria TEXT NOT NULL, -- Comma-separated list of criteria
        sms_content TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'PENDING', -- PENDING, QUEUED, SENT, FAILED, RESPONDED
        created_at INTEGER NOT NULL,
        sent_at INTEGER,
        doctor_responded_at INTEGER,
        doctor_action TEXT, -- AMBULANCE, CALL_ASHA, TELEMEDICINE
        response_within_2hrs INTEGER,
        FOREIGN KEY (patient_id) REFERENCES patients(id),
        FOREIGN KEY (visit_id) REFERENCES visits(id)
      )
    ''');
    
    await db.execute('''
      CREATE TABLE pending_alerts (
        id TEXT PRIMARY KEY,
        alert_id TEXT NOT NULL,
        attempt_count INTEGER DEFAULT 0,
        last_attempt_at INTEGER,
        next_retry_at INTEGER,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (alert_id) REFERENCES alerts(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE sync_queue (
        id TEXT PRIMARY KEY,
        table_name TEXT NOT NULL,
        record_id TEXT NOT NULL,
        operation TEXT NOT NULL, -- 'CREATE', 'UPDATE', 'DELETE'
        payload TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        synced_at INTEGER,
        failed_attempts INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE risk_overrides (
        id TEXT PRIMARY KEY,
        visit_id TEXT NOT NULL,
        flag_criterion TEXT NOT NULL,
        asha_reason TEXT,
        overridden_at INTEGER NOT NULL,
        asha_worker_id TEXT NOT NULL,
        FOREIGN KEY (visit_id) REFERENCES visits(id),
        FOREIGN KEY (asha_worker_id) REFERENCES asha_workers(id)
      )
    ''');
  }
}