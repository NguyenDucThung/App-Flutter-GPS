import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../domain/entities/place_entity.dart';
import '../../domain/repositories/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  // Danh sách dữ liệu mẫu các địa điểm ở TP.HCM
  final List<PlaceEntity> _mockPlaces = [
    const PlaceEntity(name: 'Chợ Bến Thành', location: LatLng(10.776889, 106.700806)),
    const PlaceEntity(name: 'Landmark 81', location: LatLng(10.794794, 106.721995)),
    const PlaceEntity(name: 'Sân bay Tân Sơn Nhất', location: LatLng(10.818463, 106.658824)),
    const PlaceEntity(name: 'Dinh Độc Lập', location: LatLng(10.777132, 106.695446)),
    const PlaceEntity(name: 'Nhà thờ Đức Bà', location: LatLng(10.779782, 106.699026)),
  ];

  @override
  Future<List<PlaceEntity>> searchPlaces(String query) async {
    await Future.delayed(const Duration(milliseconds: 300)); // Giả lập độ trễ mạng bưu điện

    if (query.isEmpty) return [];

    // Tìm kiếm không phân biệt chữ hoa chữ thường
    return _mockPlaces
        .where((place) => place.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}