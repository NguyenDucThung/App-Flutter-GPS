import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../domain/entities/location_entity.dart';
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
      final currentMapType = state.mapType;
      emit(TrackingLoading(mapType: currentMapType));
      try {
        final location = await getCurrentLocationUseCase();
        emit(TrackingLoaded(location, mapType: currentMapType));
      } catch (e) {
        emit(TrackingError("Không thể lấy vị trí: $e", mapType: currentMapType));
      }
    });

    on<ChangeMapType>((event, emit) {
      if (state is TrackingLoaded) {
        final loaded = state as TrackingLoaded;
        emit(TrackingLoaded(
          loaded.location,
          polylinePoints: loaded.polylinePoints,
          selectedHistoryLocation: loaded.selectedHistoryLocation,
          selectedHistoryStatus: loaded.selectedHistoryStatus,
          mapType: event.mapType,
        ));
      } else {
        emit(TrackingInitial(mapType: event.mapType));
      }
    });

    on<UpdateRelativePhonePressed>((event, emit) async {
      try {
        await updateRelativePhoneUseCase(event.phoneNumber);
      } catch (e) {
        emit(TrackingError("Lỗi cập nhật SĐT người thân: $e", mapType: state.mapType));
      }
    });

    on<UpdateOwnerPhonePressed>((event, emit) async {
      try {
        await updateOwnerPhoneUseCase(event.phoneNumber);
      } catch (e) {
        emit(TrackingError("Lỗi cập nhật SĐT chủ xe: $e", mapType: state.mapType));
      }
    });

    on<SelectHistoryPoint>((event, emit) async {
      final currentMapType = state.mapType;
      LocationEntity currentLoc;
      if (state is TrackingLoaded) {
        currentLoc = (state as TrackingLoaded).location;
      } else {
        currentLoc = await getCurrentLocationUseCase();
      }

      emit(HistoryPointSelected(event.location, mapType: currentMapType));

      emit(TrackingLoaded(
        currentLoc,
        selectedHistoryLocation: event.location,
        selectedHistoryStatus: event.status,
        mapType: currentMapType,
      ));
    });

    on<ClearHistorySelection>((event, emit) async {
      final currentMapType = state.mapType;
      if (state is TrackingLoaded) {
        final loaded = state as TrackingLoaded;
        emit(TrackingLoaded(
          loaded.location, 
          polylinePoints: loaded.polylinePoints,
          selectedHistoryLocation: null,
          selectedHistoryStatus: null,
          mapType: currentMapType,
        ));
      }
    });

    on<FindVehiclePressed>((event, emit) async {
      final currentMapType = state.mapType;
      try {
        await callVehicleUseCase("0375161917");
        Position phonePos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        final LatLng phoneLoc = LatLng(phonePos.latitude, phonePos.longitude);
        final vehicleLocEntity = await getCurrentLocationUseCase();
        final LatLng vehicleLoc = LatLng(vehicleLocEntity.latitude, vehicleLocEntity.longitude);
        final List<LatLng> route = await getRoutePointsUseCase(phoneLoc, vehicleLoc);
        emit(FindVehicleSuccess(polylinePoints: route, mapType: currentMapType));
        emit(TrackingLoaded(vehicleLocEntity, polylinePoints: route, mapType: currentMapType));
      } catch (e) {
        emit(TrackingError("Lỗi tìm xe: $e", mapType: currentMapType));
      }
    });
  }
}
