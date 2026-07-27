import '../repositories/tracking_repository.dart';

class FindVehicleUseCase {
  final TrackingRepository repository;

  FindVehicleUseCase(this.repository);

  Future<void> call() {
    return repository.findVehicle();
  }
}
