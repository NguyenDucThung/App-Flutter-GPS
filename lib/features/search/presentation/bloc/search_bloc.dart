import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/search_places_usecase.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchPlacesUseCase searchPlacesUseCase;

  SearchBloc({required this.searchPlacesUseCase}) : super(SearchInitial()) {
    on<SearchQueryChanged>((event, emit) async {
      if (event.query.isEmpty) {
        emit(SearchInitial());
        return;
      }
      emit(SearchLoading());
      final results = await searchPlacesUseCase(event.query);
      emit(SearchSuccess(results));
    });
  }
}