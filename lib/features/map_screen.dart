import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:gps_tracking/features/tracking/presentation/bloc/tracking_bloc.dart';
import 'package:gps_tracking/features/tracking/presentation/bloc/tracking_event.dart';
import 'package:gps_tracking/features/tracking/presentation/bloc/tracking_state.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  final LatLng _defaultPos = const LatLng(10.891523, 106.758914);

  void _onMapTypeChanged(MapType type) {
    context.read<TrackingBloc>().add(ChangeMapType(type));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          BlocBuilder<TrackingBloc, TrackingState>(
            builder: (context, state) {
              LatLng carLocation = _defaultPos;
              LatLng? historyLocation;
              String? historyStatus;

              if (state is TrackingLoaded) {
                carLocation = LatLng(
                  state.location.latitude,
                  state.location.longitude,
                );
                historyLocation = state.selectedHistoryLocation;
                historyStatus = state.selectedHistoryStatus;
                
                final focusPoint = historyLocation ?? carLocation;
                _mapController?.animateCamera(
                  CameraUpdate.newLatLng(focusPoint),
                );
              }

              return GoogleMap(
                initialCameraPosition: CameraPosition(target: carLocation, zoom: 17.0),
                mapType: state.mapType, // ĐÃ ĐỒNG BỘ QUA BLOC
                trafficEnabled: true,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                myLocationButtonEnabled: false,
                onMapCreated: (controller) => _mapController = controller,
                markers: {
                  if (historyLocation == null)
                    Marker(
                      markerId: const MarkerId('live_car'),
                      position: carLocation,
                      icon: BitmapDescriptor.defaultMarkerWithHue(200.0),
                      infoWindow: const InfoWindow(title: 'Vị trí xe hiện tại'),
                    ),
                  
                  if (historyLocation != null)
                    Marker(
                      markerId: const MarkerId('history_point'),
                      position: historyLocation,
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        historyStatus == 'OWNER_DRIVING' ? 174.0 : BitmapDescriptor.hueRed
                      ),
                      infoWindow: InfoWindow(
                        title: historyStatus == 'OWNER_DRIVING' ? 'Lịch sử: Chủ lái' : 'CẢNH BÁO TRỘM',
                      ),
                    ),
                },
              );
            },
          ),

          Positioned(
            top: 50,
            right: 15,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black26, blurRadius: 10, offset: const Offset(0, 2)),
                ],
              ),
              child: PopupMenuButton<MapType>(
                onSelected: _onMapTypeChanged,
                icon: const Icon(Icons.layers, color: Colors.teal),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: MapType.normal, child: Text('Bản đồ thường')),
                  const PopupMenuItem(value: MapType.satellite, child: Text('Vệ tinh')),
                  const PopupMenuItem(value: MapType.terrain, child: Text('Địa hình')),
                  const PopupMenuItem(value: MapType.hybrid, child: Text('Hỗn hợp')),
                ],
              ),
            ),
          ),
        ],
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        heroTag: "btn_center_bike",
        backgroundColor: Colors.white,
        foregroundColor: Colors.blueAccent,
        elevation: 8,
        onPressed: () {
          context.read<TrackingBloc>().add(ClearHistorySelection());
          final state = context.read<TrackingBloc>().state;
          if (state is TrackingLoaded) {
            _mapController?.animateCamera(CameraUpdate.newLatLngZoom(
              LatLng(state.location.latitude, state.location.longitude), 18));
          }
        },
        child: const Icon(Icons.motorcycle, size: 30),
      ),
    );
  }
}
