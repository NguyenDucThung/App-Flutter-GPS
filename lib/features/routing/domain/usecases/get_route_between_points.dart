import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../entities/route_entity.dart';
import '../repositories/routing_repository.dart';

class GetRouteBetweenPointsUseCase {
  final RoutingRepository repository;

  GetRouteBetweenPointsUseCase(this.repository);

  Future<RouteEntity> call(LatLng origin, LatLng destination) async {
    return await repository.getRoute(origin, destination);
  }
}