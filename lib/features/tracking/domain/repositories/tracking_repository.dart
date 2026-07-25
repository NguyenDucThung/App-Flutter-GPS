import '../entities/location_entity.dart';

abstract class TrackingRepository {
  Future<LocationEntity> getCurrentLocation();
  
}