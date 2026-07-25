

// search_state.dart
import '../../domain/entities/place_entity.dart';
abstract class SearchState {}
class SearchInitial extends SearchState {}
class SearchLoading extends SearchState {}
class SearchSuccess extends SearchState {
  final List<PlaceEntity> results;
  SearchSuccess(this.results);
}