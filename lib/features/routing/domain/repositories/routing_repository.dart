import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../entities/route_entity.dart';

abstract class RoutingRepository {
  Future<RouteEntity> getRoute(LatLng origin, LatLng destination);
}