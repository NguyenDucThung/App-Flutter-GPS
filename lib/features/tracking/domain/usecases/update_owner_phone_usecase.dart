import '../repositories/tracking_repository.dart';

class UpdateOwnerPhoneUseCase {
  final TrackingRepository repository;

  UpdateOwnerPhoneUseCase(this.repository);

  Future<void> call(String phoneNumber) {
    return repository.updateOwnerPhone(phoneNumber);
  }
}
