import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../entities/location_entity.dart';

abstract class TrackingRepository {
  Future<LocationEntity> getCurrentLocation();
  Future<void> findVehicle();
  Future<void> callVehicle(String phoneNumber);
  Future<List<LatLng>> getRoutePoints(LatLng start, LatLng end);
  Future<void> updateOwnerPhone(String phoneNumber);
  Future<void> updateRelativePhone(String phoneNumber);
}
