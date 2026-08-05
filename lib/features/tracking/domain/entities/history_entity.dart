import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryEntity {
  final double latitude;
  final double longitude;
  final String status;
  final DateTime timestamp;

  HistoryEntity({
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.timestamp,
  });

  factory HistoryEntity.fromFirestore(Map<String, dynamic> data) {
    return HistoryEntity(
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      status: data['status'] ?? 'UNKNOWN',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }
}
