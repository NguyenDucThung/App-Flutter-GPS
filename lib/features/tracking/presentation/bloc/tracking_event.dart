abstract class TrackingEvent {}

class FetchLocationPressed extends TrackingEvent {}

class FindVehiclePressed extends TrackingEvent {}

class UpdateOwnerPhonePressed extends TrackingEvent {
  final String phoneNumber;
  UpdateOwnerPhonePressed(this.phoneNumber);
}

class UpdateRelativePhonePressed extends TrackingEvent {
  final String phoneNumber;
  UpdateRelativePhonePressed(this.phoneNumber);
}
