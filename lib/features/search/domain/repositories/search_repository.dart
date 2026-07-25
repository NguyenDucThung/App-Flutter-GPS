import '../entities/place_entity.dart';

abstract class SearchRepository {
  Future<List<PlaceEntity>> searchPlaces(String query);
}