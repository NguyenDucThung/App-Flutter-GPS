import 'package:google_maps_flutter/google_maps_flutter.dart';

class RouteEntity {
  final List<LatLng> polylinePoints;
  final double distanceKm;     // 💡 Mới: Khoảng cách đổi sang km
  final int durationMinutes;   // 💡 Mới: Thời gian đổi sang phút

  const RouteEntity({
    required this.polylinePoints,
    required this.distanceKm,
    required this.durationMinutes,
  });
}