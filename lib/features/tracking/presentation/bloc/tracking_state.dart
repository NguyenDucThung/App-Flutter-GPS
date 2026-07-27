import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../domain/entities/location_entity.dart';

abstract class TrackingState {}

class TrackingInitial extends TrackingState {}

class TrackingLoading extends TrackingState {}

class TrackingLoaded extends TrackingState {
  final LocationEntity location;
  final List<LatLng> polylinePoints;
  TrackingLoaded(this.location, {this.polylinePoints = const []});
}

class TrackingError extends TrackingState {
  final String message;
  TrackingError(this.message);
}

class FindVehicleSuccess extends TrackingState {
  final List<LatLng> polylinePoints;
  FindVehicleSuccess({this.polylinePoints = const []});
}
