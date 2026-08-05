import 'package:flutter/material.dart';
import '../core/services/smart_key_controller.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final SmartKeyController _smartKey = SmartKeyController();
  bool _isRadarEnabled = false;

  @override
  void initState() {
    super.initState();
    _isRadarEnabled = _smartKey.isEnabled;
  }

  void _handleToggle() async {
    if (_isRadarEnabled) {
      await _smartKey.stopRadar();
      setState(() => _isRadarEnabled = false);
    } else {
      await _smartKey.startRadar();
      setState(() => _isRadarEnabled = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    // LOGIC CHUẨN: Bật Radar = Xanh (Mở khóa), Tắt Radar = Đỏ (Khóa xe)
    final Color primaryColor = _isRadarEnabled ? Colors.teal : Colors.redAccent;
    final String label = _isRadarEnabled ? "ĐANG MỞ" : "ĐANG KHÓA";
    final IconData icon = _isRadarEnabled ? Icons.lock_open : Icons.lock;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(' ', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Nút tròn trung tâm
            GestureDetector(
              onTap: _handleToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    // Hiệu ứng đổ bóng đa tầng tạo chiều sâu
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.2),
                      blurRadius: 30,
                      spreadRadius: 10,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.1),
                      blurRadius: 10,
                      spreadRadius: 1,
                      offset: const Offset(0, -5),
                    ),
                  ],
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.1),
                    width: 8,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          primaryColor,
                          primaryColor.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, color: Colors.white, size: 50),
                        const SizedBox(height: 12),
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 60),
            // Trạng thái dưới cùng
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isRadarEnabled ? Colors.green : Colors.grey,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _isRadarEnabled ? "Radar đang bật" : "Radar đang tắt",
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
