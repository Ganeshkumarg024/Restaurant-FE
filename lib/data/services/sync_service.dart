import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';

class SyncService {
  final DioClient _dioClient = DioClient();
  
  // Perform full sync
  Future<SyncResponse> performSync(SyncRequest request) async {
    try {
      final response = await _dioClient.post(
        ApiConfig.sync,
        data: request.toJson(),
      );
      return SyncResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Get delta changes
  Future<DeltaSyncResponse> getDeltaChanges({
    required DateTime lastSyncTime,
    required String deviceId,
  }) async {
    try {
      final response = await _dioClient.get(
        '${ApiConfig.sync}/delta',
        queryParameters: {
          'lastSyncTime': lastSyncTime.toIso8601String(),
          'deviceId': deviceId,
        },
      );
      return DeltaSyncResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}

class SyncRequest {
  final String deviceId;
  final DateTime lastSyncTime;
  final List<SyncItem> data;
  
  SyncRequest({
    required this.deviceId,
    required this.lastSyncTime,
    required this.data,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId,
      'lastSyncTime': lastSyncTime.toIso8601String(),
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

class SyncItem {
  final String entityType;
  final String entityId;
  final String operation;
  final int clientVersion;
  final Map<String, dynamic> payload;
  
  SyncItem({
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.clientVersion,
    required this.payload,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'entityType': entityType,
      'entityId': entityId,
      'operation': operation,
      'clientVersion': clientVersion,
      'payload': payload,
    };
  }
}

class SyncResponse {
  final bool success;
  final List<SyncResult> results;
  final List<Conflict> conflicts;
  final DateTime timestamp;
  
  SyncResponse({
    required this.success,
    required this.results,
    required this.conflicts,
    required this.timestamp,
  });
  
  factory SyncResponse.fromJson(Map<String, dynamic> json) {
    return SyncResponse(
      success: json['success'],
      results: (json['results'] as List)
          .map((r) => SyncResult.fromJson(r))
          .toList(),
      conflicts: (json['conflicts'] as List)
          .map((c) => Conflict.fromJson(c))
          .toList(),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class SyncResult {
  final String entityId;
  final String status;
  final int serverVersion;
  
  SyncResult({
    required this.entityId,
    required this.status,
    required this.serverVersion,
  });
  
  factory SyncResult.fromJson(Map<String, dynamic> json) {
    return SyncResult(
      entityId: json['entityId'],
      status: json['status'],
      serverVersion: json['serverVersion'],
    );
  }
}

class Conflict {
  final String entityId;
  final String entityType;
  final String reason;
  
  Conflict({
    required this.entityId,
    required this.entityType,
    required this.reason,
  });
  
  factory Conflict.fromJson(Map<String, dynamic> json) {
    return Conflict(
      entityId: json['entityId'],
      entityType: json['entityType'],
      reason: json['reason'],
    );
  }
}

class DeltaSyncResponse {
  final List<Change> changes;
  final DateTime timestamp;
  final bool hasMore;
  
  DeltaSyncResponse({
    required this.changes,
    required this.timestamp,
    required this.hasMore,
  });
  
  factory DeltaSyncResponse.fromJson(Map<String, dynamic> json) {
    return DeltaSyncResponse(
      changes: (json['changes'] as List)
          .map((c) => Change.fromJson(c))
          .toList(),
      timestamp: DateTime.parse(json['timestamp']),
      hasMore: json['hasMore'],
    );
  }
}

class Change {
  final String entityType;
  final String entityId;
  final String operation;
  final DateTime timestamp;
  final int version;
  final Map<String, dynamic> payload;
  
  Change({
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.timestamp,
    required this.version,
    required this.payload,
  });
  
  factory Change.fromJson(Map<String, dynamic> json) {
    return Change(
      entityType: json['entityType'],
      entityId: json['entityId'],
      operation: json['operation'],
      timestamp: DateTime.parse(json['timestamp']),
      version: json['version'],
      payload: json['payload'],
    );
  }
}
