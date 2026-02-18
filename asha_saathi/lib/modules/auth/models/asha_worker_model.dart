// lib/modules/auth/models/asha_worker_model.dart

/// Represents the ASHA worker user profile.
/// This model maps directly to the 'asha_workers' table in the SQLite database.
class AshaWorker {
  final String id; // UUID, local primary key
  final String ashaId; // Official NHM ID, e.g., RJ-JJN-XXXXXX
  final String encryptedName; // Full name, ALWAYS stored encrypted
  final String district;
  final String block;
  final String pinHash; // Bcrypt hash of the user's PIN
  final DateTime registeredAt;
  final DateTime? lastSyncAt;

  AshaWorker({
    required this.id,
    required this.ashaId,
    required this.encryptedName,
    required this.district,
    required this.block,
    required this.pinHash,
    required this.registeredAt,
    this.lastSyncAt,
  });

  /// Converts an AshaWorker object into a Map for database insertion.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'asha_id': ashaId,
      'encrypted_name': encryptedName,
      'district': district,
      'block': block,
      'pin_hash': pinHash,
      'registered_at': registeredAt.millisecondsSinceEpoch,
      'last_sync_at': lastSyncAt?.millisecondsSinceEpoch,
    };
  }

  /// Creates an AshaWorker object from a Map retrieved from the database.
  factory AshaWorker.fromMap(Map<String, dynamic> map) {
    return AshaWorker(
      id: map['id'],
      ashaId: map['asha_id'],
      encryptedName: map['encrypted_name'],
      district: map['district'],
      block: map['block'],
      pinHash: map['pin_hash'],
      registeredAt: DateTime.fromMillisecondsSinceEpoch(map['registered_at']),
      lastSyncAt: map['last_sync_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['last_sync_at'])
          : null,
    );
  }
}