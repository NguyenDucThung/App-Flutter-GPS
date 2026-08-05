import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'features/map_screen.dart'; 
import 'features/find_vehicle_tab.dart'; 
import 'features/settings_tab.dart'; 
import 'features/relative_contact_tab.dart';
import 'features/history_tab.dart';
import 'core/services/smart_key_controller.dart';
import 'features/tracking/presentation/bloc/tracking_bloc.dart';
import 'features/tracking/presentation/bloc/tracking_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 2; // Mặc định ở tab Smart Key (Chính giữa)
  final SmartKeyController _smartKey = SmartKeyController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initSystem();
    });
  }

  Future<void> _initSystem() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
      Permission.notification,
      Permission.phone,
    ].request();
    await _smartKey.startRadar();
  }

  // THỨ TỰ TAB CHUẨN: Finding(0), Tracking(1), SmartKey(2), Relative(3), History(4)
  final List<Widget> _tabs = [
    const FindVehicleTab(),   // 0
    const MapScreen(),        // 1
    const SettingsTab(),      // 2 (CHÍNH GIỮA)
    const RelativeContactTab(),// 3
    const HistoryTab(),       // 4
  ];

  @override
  Widget build(BuildContext context) {
    return BlocListener<TrackingBloc, TrackingState>(
      listener: (context, state) {
        if (state is HistoryPointSelected) {
          setState(() => _currentIndex = 1); // Luôn nhảy về Map Tracking để xem điểm
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _tabs,
        ),
        bottomNavigationBar: Container(
          height: 75,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.location_searching, "Tìm xe"),
              _buildNavItem(1, Icons.motorcycle, "Theo dõi"),
              _buildCenterKeyBtn(), // Nút Smart Key (Vào SettingsTab)
              _buildNavItem(3, Icons.people, "Người thân"),
              _buildNavItem(4, Icons.history, "Lịch sử"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? Colors.teal : Colors.grey[400],
            size: 28,
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: isSelected ? Colors.teal : Colors.grey[400], fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildCenterKeyBtn() {
    bool isSelected = _currentIndex == 2;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = 2),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.teal : Colors.teal[50],
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.teal.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Icon(Icons.vpn_key, color: isSelected ? Colors.white : Colors.teal, size: 30),
      ),
    );
  }
}
