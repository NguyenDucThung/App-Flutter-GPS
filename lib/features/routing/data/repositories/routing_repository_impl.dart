import 'package:dio/dio.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../domain/entities/route_entity.dart';
import '../../domain/repositories/routing_repository.dart';

class RoutingRepositoryImpl implements RoutingRepository {
  final Dio _dio = Dio();
  final String _mapboxAccessToken = '';

  @override
  Future<RouteEntity> getRoute(LatLng origin, LatLng destination) async {
    // Mapbox nhận tọa độ theo định dạng: longitude,latitude
    final String coordinates =
        '${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}';

    final String url = 'https://api.mapbox.com/directions/v5/mapbox/driving-traffic/$coordinates';

    final response = await _dio.get(url, queryParameters: {
      'geometries': 'polyline', // Mapbox hỗ trợ định dạng polyline6 hoặc polyline
      'overview': 'full',
      'access_token': _mapboxAccessToken,
    });

    if (response.statusCode == 200) {
      final routes = response.data['routes'] as List;
      if (routes.isNotEmpty) {
        final firstRoute = routes[0]; // Lấy tuyến đường tối ưu đầu tiên
        final geometry = firstRoute['geometry'] as String;

        // 💡 LẤY KHOẢNG CÁCH: Mapbox trả về mét -> Chia 1000 để ra km
        final double distanceMeters = (firstRoute['distance'] as num).toDouble();
        final double distanceKm = distanceMeters / 1000;

        // 💡 LẤY THỜI GIAN: Mapbox trả về giây -> Chia 60 để ra phút
        final double durationSeconds = (firstRoute['duration'] as num).toDouble();
        final int durationMinutes = (durationSeconds / 60).round();

        // Giải mã chuỗi Polyline như cũ
        List<PointLatLng> decodedPoints = PolylinePoints.decodePolyline(geometry);
        List<LatLng> routeCoordinates = decodedPoints
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList();

        // Trả về Entity chứa đầy đủ thông tin
        return RouteEntity(
          polylinePoints: routeCoordinates,
          distanceKm: distanceKm,
          durationMinutes: durationMinutes,
        );
      }
    }
    throw Exception('Không thể tìm thấy tuyến đường từ Mapbox API');
  }
}