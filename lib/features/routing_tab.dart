import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'routing/presentation/bloc/routing_bloc.dart';
import 'routing/presentation/bloc/routing_event.dart';
import 'routing/presentation/bloc/routing_state.dart';
import 'search/presentation/bloc/search_bloc.dart';
import 'search/presentation/bloc/search_event.dart';
import 'search/presentation/bloc/search_state.dart';
import 'tracking/presentation/bloc/tracking_bloc.dart';
import 'tracking/presentation/bloc/tracking_state.dart';

class RoutingTab extends StatefulWidget {
  const RoutingTab({super.key});

  @override
  State<RoutingTab> createState() => _RoutingTabState();
}

class _RoutingTabState extends State<RoutingTab> {
  GoogleMapController? _mapController;
  final TextEditingController _searchTextController = TextEditingController();
  
  LatLng? _destinationPoint;
  List<LatLng> _polylineCoordinates = [];
  double? _distanceKm;
  int? _durationMinutes;

  @override
  void dispose() {
    _searchTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tìm đường & Chỉ dẫn')),
      body: Stack(
        children: [
          // Bản đồ hiển thị tuyến đường
          BlocListener<RoutingBloc, RoutingState>(
            listener: (context, state) {
              if (state is RoutingSuccess) {
                setState(() {
                  _polylineCoordinates = state.polylinePoints;
                  _distanceKm = state.distanceKm;
                  _durationMinutes = state.durationMinutes;
                });
                if (_polylineCoordinates.isNotEmpty) {
                  _mapController?.animateCamera(
                    CameraUpdate.newLatLngBounds(
                      _getBounds(_polylineCoordinates),
                      50,
                    ),
                  );
                }
              }
            },
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(10.753177, 106.655610),
                zoom: 13.0,
              ),
              onMapCreated: (controller) => _mapController = controller,
              markers: {
                if (_destinationPoint != null)
                  Marker(
                    markerId: const MarkerId('destination'),
                    position: _destinationPoint!,
                    infoWindow: InfoWindow(title: _searchTextController.text),
                  ),
              },
              polylines: {
                if (_polylineCoordinates.isNotEmpty)
                  Polyline(
                    polylineId: const PolylineId('route'),
                    points: _polylineCoordinates,
                    color: Colors.blueAccent,
                    width: 5,
                  ),
              },
            ),
          ),

          // Thanh tìm kiếm
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Column(
              children: [
                SearchBar(
                  controller: _searchTextController,
                  leading: const Icon(Icons.search),
                  hintText: 'Nhập điểm đến...',
                  onChanged: (value) {
                    context.read<SearchBloc>().add(SearchQueryChanged(value));
                  },
                ),
                const SizedBox(height: 5),
                BlocBuilder<SearchBloc, SearchState>(
                  builder: (context, state) {
                    if (state is SearchLoading) {
                      return const Card(child: LinearProgressIndicator());
                    }
                    if (state is SearchSuccess && state.results.isNotEmpty) {
                      return Card(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: state.results.length,
                          itemBuilder: (context, index) {
                            final place = state.results[index];
                            return ListTile(
                              title: Text(place.name),
                              onTap: () {
                                setState(() {
                                  _destinationPoint = place.location;
                                  _searchTextController.text = place.name;
                                });
                                context.read<SearchBloc>().add(SearchQueryChanged(''));
                                
                                // Lấy vị trí xe hiện tại làm điểm bắt đầu
                                final trackingState = context.read<TrackingBloc>().state;
                                LatLng startLoc = const LatLng(10.891523, 106.758914);
                                if (trackingState is TrackingLoaded) {
                                  startLoc = LatLng(trackingState.location.latitude, trackingState.location.longitude);
                                }

                                context.read<RoutingBloc>().add(
                                  FindRoutePressed(origin: startLoc, destination: place.location),
                                );
                              },
                            );
                          },
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),

          // Thông tin khoảng cách/thời gian
          if (_distanceKm != null)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Card(
                color: Colors.white.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('KM: ${_distanceKm!.toStringAsFixed(1)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('Phút: $_durationMinutes', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  LatLngBounds _getBounds(List<LatLng> points) {
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (var point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }
}
