// lib/core/database/sync_queue_dao.dart

import 'package:asha_saathi/core/database/database_helper.dart';
import 'dart:convert';

enum SyncOperation { create, update, delete }

/// Represents a single operation that needs to be synced to the cloud.
class SyncQueueItem {
  final String id; // UUID for the queue item itself
  final String tableName;
  final String recordId; // ID of the record that was changed
  final SyncOperation operation;
  final String payload; // JSON representation of the data to sync
  final DateTime createdAt;

  SyncQueueItem({
    required this.id,
    required this.tableName,
    required this.recordId,
    required this.operation,
    required this.payload,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'table_name': tableName,
      'record_id': recordId,
      'operation': operation.toString().split('.').last.toUpperCase(),
      'payload': payload,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }
}

/// Data Access Object (DAO) for the 'sync_queue' table.
/// This class manages the queue of local database changes that are pending
/// synchronization with the remote Firebase server.
class SyncQueueDao {
  final dbHelper = DatabaseHelper.instance;

  /// Adds a new operation to the sync queue.
  /// This should be called every time a patient or visit is created/updated.
  ///
  /// @param recordId The ID of the entity that was changed.
  /// @param tableName The name of the table where the change occurred.
  /// @param operation The type of operation (CREATE, UPDATE).
  /// @param data The actual data that was changed, as a Map.
  Future<void> enqueue(String recordId, String tableName, SyncOperation operation, Map<String, dynamic> data) async {
    final db = await dbHelper.database;
    final item = SyncQueueItem(
      id: 'sync-uuid-placeholder', // Use Uuid().v4()
      tableName: tableName,
      recordId: recordId,
      operation: operation,
      payload: jsonEncode(data), // Store the data as a JSON string
      createdAt: DateTime.now(),
    );
    await db.insert('sync_queue', item.toMap());
    print("SyncQueueDao: Enqueued ${operation.name} for $tableName($recordId)");
  }

  /// Retrieves the oldest items from the queue for processing.
  Future<List<SyncQueueItem>> getPendingItems(int limit) async {
    // This method would be called by the FirebaseSyncService
    // to get a batch of changes to upload.
    return []; // Placeholder for implementation
  }

  /// Deletes an item from the queue after it has been successfully synced.
  Future<void> dequeue(String itemId) async {
    // This method would be called by the FirebaseSyncService
    // after receiving a success confirmation from Firebase.
  }
}