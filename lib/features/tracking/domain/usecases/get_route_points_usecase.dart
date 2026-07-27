import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../repositories/tracking_repository.dart';

class GetRoutePointsUseCase {
  final TrackingRepository repository;

  GetRoutePointsUseCase(this.repository);

  Future<List<LatLng>> call(LatLng start, LatLng end) {
    return repository.getRoutePoints(start, end);
  }
}
