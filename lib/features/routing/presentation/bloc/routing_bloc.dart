import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_route_between_points.dart';
import 'routing_event.dart';
import 'routing_state.dart';

class RoutingBloc extends Bloc<RoutingEvent, RoutingState> {
  final GetRouteBetweenPointsUseCase getRouteUseCase;

  RoutingBloc({required this.getRouteUseCase}) : super(RoutingInitial()) {
    // routing_bloc.dart
    on<FindRoutePressed>((event, emit) async {
      emit(RoutingLoading());
      try {
        final route = await getRouteUseCase(event.origin, event.destination);

        // Đính kèm dữ liệu vào state thành công
        emit(RoutingSuccess(
          polylinePoints: route.polylinePoints,
          distanceKm: route.distanceKm,
          durationMinutes: route.durationMinutes,
        ));
      } catch (e) {
        emit(RoutingError("Lỗi vẽ đường: $e"));
      }
    });
  }
}