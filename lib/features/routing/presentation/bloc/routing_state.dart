import 'package:google_maps_flutter/google_maps_flutter.dart';

abstract class RoutingState {}
class RoutingInitial extends RoutingState {}
class RoutingLoading extends RoutingState {}

class RoutingSuccess extends RoutingState {
  final List<LatLng> polylinePoints;
  final double distanceKm;      // 💡 Mới
  final int durationMinutes;    // 💡 Mới

  RoutingSuccess({
    required this.polylinePoints,
    required this.distanceKm,
    required this.durationMinutes,
  });
}

class RoutingError extends RoutingState {
  final String message;
  RoutingError(this.message);
}