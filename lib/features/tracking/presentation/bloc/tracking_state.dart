import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../domain/entities/location_entity.dart';

abstract class TrackingState {
  final MapType mapType;
  TrackingState({this.mapType = MapType.normal});
}

class TrackingInitial extends TrackingState {
  TrackingInitial({super.mapType});
}

class TrackingLoading extends TrackingState {
  TrackingLoading({super.mapType});
}

class TrackingLoaded extends TrackingState {
  final LocationEntity location;
  final List<LatLng> polylinePoints;
  final LatLng? selectedHistoryLocation;
  final String? selectedHistoryStatus;
  
  TrackingLoaded(this.location, {
    this.polylinePoints = const [], 
    this.selectedHistoryLocation,
    this.selectedHistoryStatus,
    super.mapType,
  });
}

class TrackingError extends TrackingState {
  final String message;
  TrackingError(this.message, {super.mapType});
}

class FindVehicleSuccess extends TrackingState {
  final List<LatLng> polylinePoints;
  FindVehicleSuccess({this.polylinePoints = const [], super.mapType});
}

class HistoryPointSelected extends TrackingState {
  final LatLng location;
  HistoryPointSelected(this.location, {super.mapType});
}
