import '../repositories/tracking_repository.dart';

class CallVehicleUseCase {
  final TrackingRepository repository;

  CallVehicleUseCase(this.repository);

  Future<void> call(String phoneNumber) {
    return repository.callVehicle(phoneNumber);
  }
}
