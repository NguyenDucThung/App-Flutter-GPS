import 'package:firebase_database/firebase_database.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/tracking_repository.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('vehicle');

  @override
  Future<LocationEntity> getCurrentLocation() async {
    final snapshot = await _dbRef.get();
    if (snapshot.exists) {
      final data = snapshot.value as Map<dynamic, dynamic>;
      return LocationEntity(
        latitude: (data['latitude'] as num).toDouble(),
        longitude: (data['longitude'] as num).toDouble(),
      );
    }
    return LocationEntity(latitude: 10.8915, longitude: 106.7583);
  }

  // Thêm Stream để cập nhật vị trí thời gian thực
  Stream<LocationEntity> get locationStream {
    return _dbRef.onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>;
      return LocationEntity(
        latitude: (data['latitude'] as num).toDouble(),
        longitude: (data['longitude'] as num).toDouble(),
      );
    });
  }
}
