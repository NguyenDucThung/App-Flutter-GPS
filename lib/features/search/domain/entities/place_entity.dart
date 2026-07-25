import 'package:google_maps_flutter/google_maps_flutter.dart';

class PlaceEntity {
  final String name;
  final LatLng location;

  const PlaceEntity({required this.name, required this.location});
}