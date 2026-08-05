import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'tracking/presentation/bloc/tracking_bloc.dart';
import 'tracking/presentation/bloc/tracking_event.dart';
import 'tracking/presentation/bloc/tracking_state.dart';

class FindVehicleTab extends StatefulWidget {
  const FindVehicleTab({super.key});

  @override
  State<FindVehicleTab> createState() => _FindVehicleTabState();
}

class _FindVehicleTabState extends State<FindVehicleTab> {
  GoogleMapController? _mapController;
  final LatLng _defaultCenter = const LatLng(10.8915, 106.7583);

  void _fitBounds(List<LatLng> points) {
    if (points.isEmpty || _mapController == null) return;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (var p in points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        80,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<TrackingBloc, TrackingState>(
        listener: (context, state) {
          if (state is TrackingLoaded && state.polylinePoints.isNotEmpty) {
            _fitBounds(state.polylinePoints);
          }
        },
        builder: (context, state) {
          List<LatLng> polylinePoints = [];
          LatLng? carPos;
          LatLng? phonePos;

          if (state is TrackingLoaded) {
            polylinePoints = state.polylinePoints;
            carPos = LatLng(state.location.latitude, state.location.longitude);
            if (polylinePoints.isNotEmpty) phonePos = polylinePoints.first;
          }

          return Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(target: _defaultCenter, zoom: 15),
                mapType: state.mapType, // ĐÃ ĐỒNG BỘ QUA BLOC
                onMapCreated: (controller) => _mapController = controller,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                compassEnabled: false,
                markers: {
                  if (carPos != null)
                    Marker(
                      markerId: const MarkerId('car_dest'),
                      position: carPos,
                      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                      infoWindow: const InfoWindow(title: 'Vị trí xe'),
                    ),
                  if (phonePos != null)
                    Marker(
                      markerId: const MarkerId('phone_start'),
                      position: phonePos,
                      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                      infoWindow: const InfoWindow(title: 'Vị trí của bạn'),
                    ),
                },
                polylines: {
                  if (polylinePoints.isNotEmpty) ...[
                    Polyline(
                      polylineId: const PolylineId('route_outline'),
                      points: polylinePoints,
                      color: Colors.white,
                      width: 10,
                      jointType: JointType.round,
                    ),
                    Polyline(
                      polylineId: const PolylineId('route_main'),
                      points: polylinePoints,
                      color: const Color(0xFF2196F3),
                      width: 5,
                      jointType: JointType.round,
                    ),
                  ]
                },
              ),
              
              if (state is TrackingLoading)
                const Center(
                  child: Card(
                    elevation: 4,
                    shape: CircleBorder(),
                    child: Padding(
                      padding: EdgeInsets.all(12.0),
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.read<TrackingBloc>().add(FindVehiclePressed()),
        label: const Text('TÌM XE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
        icon: const Icon(Icons.location_searching),
        backgroundColor: Colors.orange[800],
        foregroundColor: Colors.white,
        elevation: 10,
      ),
    );
  }
}
