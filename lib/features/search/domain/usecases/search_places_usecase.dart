import '../entities/place_entity.dart';
import '../repositories/search_repository.dart';

class SearchPlacesUseCase {
  final SearchRepository repository;

  SearchPlacesUseCase(this.repository);

  Future<List<PlaceEntity>> call(String query) async {
    return await repository.searchPlaces(query);
  }
}