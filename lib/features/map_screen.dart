// presentation/pages/map_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:gps_tracking/features/tracking/presentation/bloc/tracking_bloc.dart';
import 'package:gps_tracking/features/tracking/presentation/bloc/tracking_state.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final LatLng _defaultStartPoint = const LatLng(10.891523, 106.758914);
  GoogleMapController? _mapController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vị trí xe thời gian thực')),
      body: BlocBuilder<TrackingBloc, TrackingState>(
        builder: (context, trackingState) {
          LatLng myLocation = _defaultStartPoint;
          if (trackingState is TrackingLoaded) {
            myLocation = LatLng(
              trackingState.location.latitude,
              trackingState.location.longitude,
            );
            
            // Tự động di chuyển camera theo xe nếu map đã sẵn sàng
            _mapController?.animateCamera(
              CameraUpdate.newLatLng(myLocation),
            );
          }

          return GoogleMap(
            initialCameraPosition: CameraPosition(
              target: myLocation,
              zoom: 16.0,
            ),
            trafficEnabled: true,
            onMapCreated: (controller) => _mapController = controller,
            markers: {
              Marker(
                markerId: const MarkerId('vehicle'),
                position: myLocation,
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                infoWindow: const InfoWindow(title: 'Vị trí xe'),
              ),
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final trackingState = context.read<TrackingBloc>().state;
          if (trackingState is TrackingLoaded) {
            final loc = LatLng(trackingState.location.latitude, trackingState.location.longitude);
            _mapController?.animateCamera(CameraUpdate.newLatLngZoom(loc, 17));
          }
        },
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
