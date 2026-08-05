import 'package:google_maps_flutter/google_maps_flutter.dart';

abstract class TrackingEvent {}

class FetchLocationPressed extends TrackingEvent {}

class FindVehiclePressed extends TrackingEvent {}

class SelectHistoryPoint extends TrackingEvent {
  final LatLng location;
  final String status;
  SelectHistoryPoint(this.location, this.status);
}

class ClearHistorySelection extends TrackingEvent {}

class ChangeMapType extends TrackingEvent {
  final MapType mapType;
  ChangeMapType(this.mapType);
}

class UpdateOwnerPhonePressed extends TrackingEvent {
  final String phoneNumber;
  UpdateOwnerPhonePressed(this.phoneNumber);
}

class UpdateRelativePhonePressed extends TrackingEvent {
  final String phoneNumber;
  UpdateRelativePhonePressed(this.phoneNumber);
}
