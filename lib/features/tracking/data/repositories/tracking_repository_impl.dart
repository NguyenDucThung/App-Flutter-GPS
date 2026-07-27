import 'dart:io';
import 'package:dio/dio.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../../../../core/constants/app_constants.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('vehicle');
  final Dio _dio = Dio();

  @override
  Future<LocationEntity> getCurrentLocation() async {
    final snapshot = await _dbRef.get();
    if (snapshot.exists) {
      final data = snapshot.value as Map<dynamic, dynamic>;
      return LocationEntity(
        latitude: (data['latitude'] as num).toDouble(),
        longitude: (data['longitude'] as num).toDouble(),
      );
    }
    return LocationEntity(latitude: 10.8915, longitude: 106.7583);
  }

  @override
  Future<void> findVehicle() async {
    await _dbRef.update({'status': 'PARKING_FIND'});
  }

  @override
  Future<void> callVehicle(String phoneNumber) async {
    await FlutterPhoneDirectCaller.callNumber(phoneNumber);
    if (Platform.isAndroid) {
      await Future.delayed(const Duration(milliseconds: 200));
      const intent = AndroidIntent(
        action: 'action_main',
        package: 'com.example.gps_tracking',
        componentName: 'com.example.gps_tracking.MainActivity',
        flags: [Flag.FLAG_ACTIVITY_REORDER_TO_FRONT],
      );
      await intent.launch();
    }
  }

  @override
  Future<List<LatLng>> getRoutePoints(LatLng start, LatLng end) async {
    try {
      final response = await _dio.get(
        AppConstants.orsBaseUrl,
        queryParameters: {
          'api_key': AppConstants.orsApiKey,
          'start': '${start.longitude},${start.latitude}',
          'end': '${end.longitude},${end.latitude}',
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final String encodedPolyline = data['features'][0]['geometry']['encoded_polyline'] ?? '';
        
        if (encodedPolyline.isNotEmpty) {
          List<PointLatLng> result = PolylinePoints.decodePolyline(encodedPolyline);
          return result.map((p) => LatLng(p.latitude, p.longitude)).toList();
        }
        
        final List<dynamic> coords = data['features'][0]['geometry']['coordinates'];
        return coords.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
      }
    } catch (e) {
      print("Error fetching route: $e");
    }
    return [];
  }

  @override
  Future<void> updateOwnerPhone(String phoneNumber) async {
    String cleanNumber = phoneNumber.replaceAll(RegExp(r'\s+'), '');
    await _dbRef.update({
      'owner_phone': cleanNumber,
    });
  }

  @override
  Future<void> updateRelativePhone(String phoneNumber) async {
    String cleanNumber = phoneNumber.replaceAll(RegExp(r'\s+'), '');
    await _dbRef.update({
      'relative_phone': cleanNumber,
    });
  }

  Stream<LocationEntity> get locationStream {
    return _dbRef.onValue.map((event) {
      if (event.snapshot.value == null) return LocationEntity(latitude: 0, longitude: 0);
      final data = event.snapshot.value as Map<dynamic, dynamic>;
      return LocationEntity(
        latitude: (data['latitude'] as num).toDouble(),
        longitude: (data['longitude'] as num).toDouble(),
      );
    });
  }
}
