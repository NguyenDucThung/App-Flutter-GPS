import 'package:flutter/material.dart';
import '../core/services/smart_key_controller.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final SmartKeyController _smartKey = SmartKeyController();
  late bool _isRadarEnabled;

  @override
  void initState() {
    super.initState();
    _isRadarEnabled = _smartKey.isEnabled;
  }

  void _handleToggle() {
    setState(() {
      if (_isRadarEnabled) {
        _smartKey.stopRadar();
        _isRadarEnabled = false;
      } else {
        _smartKey.startRadar();
        _isRadarEnabled = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt Smart Key'), backgroundColor: Colors.teal, foregroundColor: Colors.white),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isRadarEnabled ? Icons.radar : Icons.security,
              size: 100,
              color: _isRadarEnabled ? Colors.teal : Colors.grey,
            ),
            const SizedBox(height: 20),
            Text(
              _isRadarEnabled ? 'RADAR ĐANG TRỰC CHIẾN...' : 'RADAR ĐANG TẮT',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _handleToggle,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                backgroundColor: _isRadarEnabled ? Colors.red : Colors.teal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: Text(
                _isRadarEnabled ? 'DỪNG RADAR' : 'KÍCH HOẠT RADAR',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(40.0),
              child: Divider(),
            ),
            const Text('Đang quét: Vario-Smartkey',
              style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
