import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'tracking/data/repositories/tracking_repository_impl.dart';
import 'tracking/domain/entities/history_entity.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'tracking/presentation/bloc/tracking_bloc.dart';
import 'tracking/presentation/bloc/tracking_event.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final trackingRepository = TrackingRepositoryImpl();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Lịch sử di chuyển', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.teal,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.teal,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.teal,
          tabs: const [
            Tab(text: 'CHỦ LÁI'),
            Tab(text: 'CẢNH BÁO TRỘM'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildHistoryList('OWNER_DRIVING'),
          _buildHistoryList('THEFT_ALARM'),
        ],
      ),
    );
  }

  Widget _buildHistoryList(String status) {
    return StreamBuilder<List<HistoryEntity>>(
      stream: trackingRepository.getHistoryStream(status),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          debugPrint("!!! LỖI FIRESTORE: ${snapshot.error}");
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 60),
                  const SizedBox(height: 10),
                  const Text('Lỗi kết nối Firestore', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text(snapshot.error.toString(), 
                    textAlign: TextAlign.center, 
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 20),
                  const Text('Gợi ý: Hãy kiểm tra Rules và nhấn vào link tạo Index trong Debug Console!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.blue, fontSize: 11, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          );
        }

        final history = snapshot.data ?? [];
        if (history.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 10),
                Text('Chưa có dữ liệu cho cột này', style: TextStyle(color: Colors.grey[500])),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: history.length,
          itemBuilder: (context, index) {
            final item = history[index];
            return Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: status == 'OWNER_DRIVING' ? Colors.blue[50] : Colors.red[50],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    status == 'OWNER_DRIVING' ? Icons.motorcycle : Icons.warning,
                    color: status == 'OWNER_DRIVING' ? Colors.blue : Colors.red,
                  ),
                ),
                title: Text(
                  '${item.latitude.toStringAsFixed(6)}, ${item.longitude.toStringAsFixed(6)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                subtitle: Text(DateFormat('HH:mm:ss - dd/MM/yyyy').format(item.timestamp)),
                trailing: const Icon(Icons.location_on, size: 20, color: Colors.teal),
                onTap: () {
                  // KHI NHẤN VÀO TỌA ĐỘ LỊCH SỬ
                  final loc = LatLng(item.latitude, item.longitude);
                  context.read<TrackingBloc>().add(SelectHistoryPoint(loc, item.status));
                },
              ),
            );
          },
        );
      },
    );
  }
}
