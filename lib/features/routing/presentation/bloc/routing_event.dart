// routing_event.dart
import 'package:google_maps_flutter/google_maps_flutter.dart';
abstract class RoutingEvent {}
class FindRoutePressed extends RoutingEvent {
  final LatLng origin;
  final LatLng destination;
  FindRoutePressed({required this.origin, required this.destination});
}
