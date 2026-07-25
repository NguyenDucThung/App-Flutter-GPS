import '../../domain/entities/location_entity.dart';

abstract class TrackingState {}
  class TrackingInitial extends TrackingState{}
  class TrackingLoading extends TrackingState{}

  class TrackingLoaded extends TrackingState{
    final LocationEntity location;
    TrackingLoaded(this.location);
  }

  class TrackingError extends TrackingState{
  final String message;
  TrackingError(this.message);
  }



