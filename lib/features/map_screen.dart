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
  GoogleMapController? _mapController;
  final LatLng _defaultPos = const LatLng(10.891523, 106.758914);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Theo dõi xe di chuyển')),
      body: BlocBuilder<TrackingBloc, TrackingState>(
        builder: (context, state) {
          LatLng carLocation = _defaultPos;

          if (state is TrackingLoaded) {
            carLocation = LatLng(
              state.location.latitude,
              state.location.longitude,
            );
            
            // Camera luôn bám đuổi theo xe
            _mapController?.animateCamera(
              CameraUpdate.newLatLng(carLocation),
            );
          }

          return GoogleMap(
            initialCameraPosition: CameraPosition(target: carLocation, zoom: 17.0),
            trafficEnabled: true, // Xem kẹt xe cho tab này
            onMapCreated: (controller) => _mapController = controller,
            markers: {
              Marker(
                markerId: const MarkerId('live_car'),
                position: carLocation,
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                infoWindow: const InfoWindow(title: 'Xe đang ở đây'),
              ),
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final state = context.read<TrackingBloc>().state;
          if (state is TrackingLoaded) {
            _mapController?.animateCamera(CameraUpdate.newLatLngZoom(
              LatLng(state.location.latitude, state.location.longitude), 18));
          }
        },
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
