import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class SmartKeyController {
  static final SmartKeyController _instance = SmartKeyController._internal();
  factory SmartKeyController() => _instance;
  SmartKeyController._internal();

  static const String targetDeviceName = "Vario-Smartkey";
  static const String secretPassword = "ThuanAn_Vario_2026";

  bool _isProcessing = false;
  bool _isEnabled = false;
  StreamSubscription? _scanSubscription;
  Timer? _cycleTimer; // Timer điều phối chu kỳ quét ngắt quãng

  bool get isEnabled => _isEnabled;

  Future<void> startRadar() async {
    if (_isEnabled) return;
    _isEnabled = true;
    debugPrint(">>> [RADAR] Hệ thống gác cổng thông minh đã BẬT.");

    // Khởi động trình lắng nghe kết quả trước
    _listenToScanResults();

    // Kích hoạt vòng lặp quét ngắt quãng xóa sạch cache hệ điều hành
    _startContinuousScanCycling();
  }

  // Vòng lặp quét ngắt quãng (Duty Cycle)
  void _startContinuousScanCycling() {
    _cycleTimer?.cancel();

    // Thực hiện hiệp quét đầu tiên ngay lập tức
    _performSingleScanBurst();

    // Cứ mỗi 6 giây sẽ ép hệ thống reset bộ quét một lần (4s quét, 2s nghỉ dọn cache)
    _cycleTimer = Timer.periodic(const Duration(seconds: 6), (timer) async {
      if (!_isEnabled || _isProcessing) return;
      _performSingleScanBurst();
    });
  }

  Future<void> _performSingleScanBurst() async {
    try {
      // 1. Kiểm tra trạng thái Bluetooth (Adapter State) - PHẢI BẬT MỚI QUÉT
      final state = await FlutterBluePlus.adapterState.first;
      if (state != BluetoothAdapterState.on) {
        debugPrint(">>> [RADAR] Bỏ qua hiệp quét: Bluetooth đang TẮT.");
        return;
      }

      // 2. Nếu đang quét dở, ép dừng quét để Android xóa sạch bộ nhớ đệm (Cache Flush)
      if (FlutterBluePlus.isScanningNow) {
        await FlutterBluePlus.stopScan();
        await Future.delayed(const Duration(milliseconds: 200)); // Nghỉ thở 200ms
      }

      // 3. Kích hoạt hiệp quét mới tinh trong vòng 4 giây
      if (_isEnabled && !_isProcessing) {
        debugPrint(">>> [RADAR] Bắt đầu hiệp quét 4 giây (Xóa cache)...");
        await FlutterBluePlus.startScan(
          timeout: const Duration(seconds: 4),
          androidUsesFineLocation: true, // Ép Android dùng anten GPS định vị sóng chính xác
        );
      }
    } catch (e) {
      debugPrint(">>> [RADAR] Lỗi chu kỳ quét: $e");
    }
  }

  void _listenToScanResults() {
    _scanSubscription?.cancel();
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) async {
      if (_isProcessing || !_isEnabled) return;

      for (ScanResult r in results) {
        String devName = r.device.platformName.isNotEmpty
            ? r.device.platformName
            : r.advertisementData.advName;

        if (devName == targetDeviceName) {
          _isProcessing = true; // KHÓA LUỒNG BẢO VỆ
          debugPrint("🎯 ĐÃ TÌM THẤY XE XUẤT HIỆN! Tiến hành bắt tay ngầm...");

          try {
            await FlutterBluePlus.stopScan();
            await r.device.connect().timeout(const Duration(seconds: 5));

            try {
              await r.device.clearGattCache();
            } catch (_) {}

            List<BluetoothService> services = await r.device.discoverServices();

            // 🔥 ĐOẠN CODE CHẨN ĐOÁN: In sạch sành sanh UUID để copy-paste
            debugPrint("=================================================");
            debugPrint("🔍DANH SÁCH UUID THỰC TẾ TRÊN ESP32-C3:");
            for (BluetoothService s in services) {
              debugPrint("➔ Service UUID tìm thấy: '${s.uuid.toString()}'");
              for (var c in s.characteristics) {
                debugPrint("   ✦ Characteristic UUID tìm thấy: '${c.uuid.toString()}'");
              }
            }
            debugPrint("=================================================");

            for (BluetoothService s in services) {
              // Tạm thời dùng điều kiện nới lỏng hoặc thay bằng UUID bạn nhìn thấy trên Logcat
              if (s.uuid.toString().toLowerCase().contains("78563412") || services.length <= 4) {
                for (var c in s.characteristics) {
                  // Nếu tìm thấy bất kỳ đặc tính nào cho phép Ghi (Write), bắn thử mật mã luôn
                  if (c.properties.write || c.properties.writeWithoutResponse) {
                    debugPrint("🚀 Đang bắn thử mật mã vào Characteristic: ${c.uuid}");
                    await c.write(utf8.encode(secretPassword));
                    debugPrint("🌟🌟🌟 BẮN KEY XÁC THỰC THÀNH CÔNG! 🌟🌟🌟");
                    break;
                  }
                }
              }
            }
          } catch (e) {
            debugPrint("❌ Lỗi kết nối ngầm: $e");
          } finally {
            await Future.delayed(const Duration(milliseconds: 1000));
            try {
              await r.device.disconnect();
            } catch (_) {}

            _isProcessing = false;
            debugPrint("Đã rút ngầm an toàn.");
          }
          break;
        }
      }
    });
  }

  Future<void> stopRadar() async {
    _isEnabled = false;
    _cycleTimer?.cancel();
    await _scanSubscription?.cancel();
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {}
    debugPrint(">>> [RADAR] Hệ thống gác cổng đã TẮT.");
  }
}
