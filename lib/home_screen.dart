import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'features/map_screen.dart'; 
import 'features/find_vehicle_tab.dart'; 
import 'features/settings_tab.dart'; 
import 'features/relative_contact_tab.dart';
import 'core/services/smart_key_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0; // Mặc định ở tab Tìm xe
  final SmartKeyController _smartKey = SmartKeyController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initSystem();
    });
  }

  Future<void> _initSystem() async {
    // 1. Xin quyền
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
      Permission.notification,
      Permission.phone,
    ].request();

    // 2. Kích hoạt Radar trực tiếp ở luồng chính
    await _smartKey.startRadar();
  }

  final List<Widget> _tabs = [
    const FindVehicleTab(),   
    const MapScreen(),    
    const RelativeContactTab(),
    const SettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Colors.teal,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.location_searching), label: 'Tìm xe'),
          BottomNavigationBarItem(icon: Icon(Icons.directions_car), label: 'Vị trí xe'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Người thân'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Cài đặt'),
        ],
      ),
    );
  }
}
