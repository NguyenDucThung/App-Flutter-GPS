import '../repositories/tracking_repository.dart';

class UpdateRelativePhoneUseCase {
  final TrackingRepository repository;

  UpdateRelativePhoneUseCase(this.repository);

  Future<void> call(String phoneNumber) {
    return repository.updateRelativePhone(phoneNumber);
  }
}
