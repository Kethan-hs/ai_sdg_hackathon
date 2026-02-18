// lib/modules/auth/controllers/auth_controller.dart

import 'package:bcrypt/bcrypt.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

// Placeholder imports for DAO, model, and services
// In a real app, these would be correctly pathed.
import '../../../core/database/asha_worker_dao.dart';
import '../models/asha_worker_model.dart';
import '../../../core/encryption/aes_encryption_service.dart';

/// Manages authentication state and logic.
/// Handles registration, login, logout, and encryption key derivation.
class AuthController {
  // These would be injected, e.g., via Riverpod
  final AshaWorkerDao _ashaWorkerDao = AshaWorkerDao();
  final AESEncryptionService _encryptionService = AESEncryptionService();

  // In-memory state. This is the ONLY place the raw key should be held.
  // It is cleared on logout.
  String? _sessionEncryptionKey;
  AshaWorker? _currentUser;

  String? get sessionKey => _sessionEncryptionKey;
  AshaWorker? get currentUser => _currentUser;
  bool get isLoggedIn => _sessionEncryptionKey != null && _currentUser != null;

  /// Derives a secure 32-byte encryption key from the user's PIN and a device ID.
  /// This ensures the key is unique per user per device and is never stored.
  String _deriveEncryptionKey(String pin, String deviceId) {
    // A static salt to add complexity and prevent rainbow table attacks.
    const String appSalt = "AshaSaathi_Jhunjhunu_Pilot_2026";
    final String combined = pin + deviceId + appSalt;

    // Use SHA-256 to create a deterministic 32-byte (256-bit) hash.
    // This hash is perfectly sized for an AES-256 key.
    final bytes = utf8.encode(combined);
    final digest = sha256.convert(bytes);

    return digest.toString().substring(0, 32); // Use the first 32 chars
  }

  /// Registers a new ASHA worker.
  Future<bool> register({
    required String ashaId,
    required String name,
    required String district,
    required String block,
    required String pin,
    required String deviceId, // A unique device identifier
  }) async {
    // 1. Hash the PIN for storage
    final String pinHash = BCrypt.hashpw(pin, BCrypt.gensalt());

    // 2. Derive the encryption key
    final String encryptionKey = _deriveEncryptionKey(pin, deviceId);

    // 3. Encrypt the name
    final String encryptedName = _encryptionService.encrypt(name, encryptionKey);

    // 4. Create the model
    final ashaWorker = AshaWorker(
      id: 'uuid-placeholder', // In a real app: Uuid().v4()
      ashaId: ashaId,
      encryptedName: encryptedName,
      district: district,
      block: block,
      pinHash: pinHash,
      registeredAt: DateTime.now(),
    );

    // 5. Save to database
    final result = await _ashaWorkerDao.registerAshaWorker(ashaWorker);
    return result > 0;
  }

  /// Attempts to log in an ASHA worker.
  Future<bool> login(String pin, String deviceId) async {
    final ashaWorker = await _ashaWorkerDao.getAshaWorker();
    if (ashaWorker == null) {
      return false; // No registered user
    }

    // 1. Verify the PIN against the stored hash
    final bool pinIsValid = BCrypt.checkpw(pin, ashaWorker.pinHash);

    if (pinIsValid) {
      // 2. If valid, derive the session encryption key and store it in memory
      _sessionEncryptionKey = _deriveEncryptionKey(pin, deviceId);
      _currentUser = ashaWorker;
      print("Login successful. Session key derived.");
      return true;
    } else {
      // Handle incorrect PIN logic (e.g., increment failure count)
      print("Login failed: Incorrect PIN.");
      return false;
    }
  }

  /// Logs out the user and clears all sensitive session data.
  void logout() {
    _sessionEncryptionKey = null;
    _currentUser = null;
    print("User logged out. Session key cleared.");
  }
}