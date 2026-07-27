import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../domain/usecases/get_current_location_usecase.dart';
import '../../domain/usecases/find_vehicle_usecase.dart';
import '../../domain/usecases/call_vehicle_usecase.dart';
import '../../domain/usecases/get_route_points_usecase.dart';
import '../../domain/usecases/update_relative_phone_usecase.dart';
import '../../domain/usecases/update_owner_phone_usecase.dart';

import 'tracking_event.dart';
import 'tracking_state.dart';

class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  final GetCurrentLocationUsecase getCurrentLocationUseCase;
  final FindVehicleUseCase findVehicleUseCase;
  final CallVehicleUseCase callVehicleUseCase;
  final GetRoutePointsUseCase getRoutePointsUseCase;
  final UpdateRelativePhoneUseCase updateRelativePhoneUseCase;
  final UpdateOwnerPhoneUseCase updateOwnerPhoneUseCase;

  TrackingBloc({
    required this.getCurrentLocationUseCase,
    required this.findVehicleUseCase,
    required this.callVehicleUseCase,
    required this.getRoutePointsUseCase,
    required this.updateRelativePhoneUseCase,
    required this.updateOwnerPhoneUseCase,
  }) : super(TrackingInitial()) {
    on<FetchLocationPressed>((event, emit) async {
      emit(TrackingLoading());
      try {
        final location = await getCurrentLocationUseCase();
        emit(TrackingLoaded(location));
      } catch (e) {
        emit(TrackingError("Không thể lấy vị trí: $e"));
      }
    });

    on<UpdateRelativePhonePressed>((event, emit) async {
      try {
        await updateRelativePhoneUseCase(event.phoneNumber);
      } catch (e) {
        emit(TrackingError("Lỗi cập nhật SĐT người thân: $e"));
      }
    });

    on<UpdateOwnerPhonePressed>((event, emit) async {
      try {
        await updateOwnerPhoneUseCase(event.phoneNumber);
      } catch (e) {
        emit(TrackingError("Lỗi cập nhật SĐT chủ xe: $e"));
      }
    });

    on<FindVehiclePressed>((event, emit) async {
      try {
        await callVehicleUseCase("0375161917");
        Position phonePos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        final LatLng phoneLoc = LatLng(phonePos.latitude, phonePos.longitude);
        final vehicleLocEntity = await getCurrentLocationUseCase();
        final LatLng vehicleLoc = LatLng(vehicleLocEntity.latitude, vehicleLocEntity.longitude);
        final List<LatLng> route = await getRoutePointsUseCase(phoneLoc, vehicleLoc);
        emit(FindVehicleSuccess(polylinePoints: route));
        emit(TrackingLoaded(vehicleLocEntity, polylinePoints: route));
      } catch (e) {
        emit(TrackingError("Lỗi tìm xe: $e"));
      }
    });
  }
}
