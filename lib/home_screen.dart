import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'features/map_screen.dart'; 
import 'features/routing_tab.dart'; 
import 'features/settings_tab.dart'; 
import 'core/services/smart_key_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 1; 
  final SmartKeyController _smartKey = SmartKeyController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initSmartSystem();
    });
  }

  Future<void> _initSmartSystem() async {
    // 1. Xin quyền
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();

    // 2. Chạy Radar (Luồng chính an toàn)
    _smartKey.startRadar();
  }

  final List<Widget> _tabs = [
    const RoutingTab(),   
    const MapScreen(),    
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
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Tìm đường'),
          BottomNavigationBarItem(icon: Icon(Icons.directions_car), label: 'Vị trí xe'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Cài đặt'),
        ],
      ),
    );
  }
}
