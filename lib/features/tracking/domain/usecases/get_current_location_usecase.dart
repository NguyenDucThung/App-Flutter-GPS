

import '../entities/location_entity.dart';
import '../repositories/tracking_repository.dart';

class GetCurrentLocationUsecase {
  final TrackingRepository repository;

  GetCurrentLocationUsecase(this.repository);

  Future<LocationEntity> call () async{
    return await repository.getCurrentLocation();
  }
}