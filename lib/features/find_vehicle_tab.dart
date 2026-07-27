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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dẫn đường tìm xe'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<TrackingBloc, TrackingState>(
        builder: (context, state) {
          List<LatLng> polylinePoints = [];
          LatLng? carPos;
          LatLng? phonePos;

          if (state is TrackingLoaded) {
            polylinePoints = state.polylinePoints;
            carPos = LatLng(state.location.latitude, state.location.longitude);
            if (polylinePoints.isNotEmpty) {
              phonePos = polylinePoints.first;
            }
          }

          return Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(target: _defaultCenter, zoom: 15),
                onMapCreated: (controller) => _mapController = controller,
                myLocationEnabled: true,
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
                  if (polylinePoints.isNotEmpty)
                    Polyline(
                      polylineId: const PolylineId('guide_route'),
                      points: polylinePoints,
                      color: Colors.blueAccent,
                      width: 6,
                    ),
                },
              ),
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<TrackingBloc>().add(FindVehiclePressed());
                  },
                  icon: const Icon(Icons.phone_in_talk, color: Colors.white),
                  label: const Text('BẮT ĐẦU TÌM XE', 
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 8,
                  ),
                ),
              ),
              if (state is TrackingLoading)
                const Center(child: CircularProgressIndicator()),
            ],
          );
        },
      ),
    );
  }
}
