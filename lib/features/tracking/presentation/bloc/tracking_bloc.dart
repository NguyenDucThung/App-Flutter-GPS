import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_current_location_usecase.dart';

import 'tracking_event.dart';
import 'tracking_state.dart';

class TrackingBloc extends Bloc<TrackingEvent,TrackingState>{
  final GetCurrentLocationUsecase getCurrentLocationUseCase;

  TrackingBloc({required this.getCurrentLocationUseCase}): super(TrackingInitial())
  {
    on<FetchLocationPressed>((event,emit) async {
      emit (TrackingLoading());
      try {
        final location = await getCurrentLocationUseCase();
        emit(TrackingLoaded(location));
      }catch (e){
        emit(TrackingError("Khong the lay vi tri"));
      }
    });
  }
}