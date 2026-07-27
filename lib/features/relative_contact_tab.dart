import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'tracking/presentation/bloc/tracking_bloc.dart';
import 'tracking/presentation/bloc/tracking_event.dart';

class RelativeContactTab extends StatefulWidget {
  const RelativeContactTab({super.key});

  @override
  State<RelativeContactTab> createState() => _RelativeContactTabState();
}

class _RelativeContactTabState extends State<RelativeContactTab> {
  final TextEditingController _ownerPhoneController = TextEditingController();
  final TextEditingController _relativePhoneController = TextEditingController();

  @override
  void dispose() {
    _ownerPhoneController.dispose();
    _relativePhoneController.dispose();
    super.dispose();
  }

  void _saveOwnerPhone() {
    String phone = _ownerPhoneController.text.trim();
    if (phone.isNotEmpty) {
      context.read<TrackingBloc>().add(UpdateOwnerPhonePressed(phone));
      _showSuccessSnackBar('Đã cập nhật SĐT chủ xe: $phone');
    } else {
      _showErrorSnackBar();
    }
  }

  void _saveRelativePhone() {
    String phone = _relativePhoneController.text.trim();
    if (phone.isNotEmpty) {
      context.read<TrackingBloc>().add(UpdateRelativePhonePressed(phone));
      _showSuccessSnackBar('Đã cập nhật SĐT người thân: $phone');
    } else {
      _showErrorSnackBar();
    }
  }

  void _showSuccessSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.teal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showErrorSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Vui lòng nhập số điện thoại!'),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildPhoneField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required VoidCallback onSave,
    Color btnColor = Colors.teal,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.blueGrey),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintText: 'Nhập số điện thoại...',
                      prefixIcon: Icon(icon, color: btnColor),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: Color.fromARGB(255, 245, 245, 245),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: onSave,
                  icon: const Icon(Icons.save),
                  style: IconButton.styleFrom(
                    backgroundColor: btnColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Quản lý liên hệ', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Header Image/Icon
            Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: Colors.teal.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.contact_emergency, size: 50, color: Colors.teal),
            ),
            const SizedBox(height: 20),
            const Text(
              'Cấu hình danh bạ khẩn cấp',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
            ),
            const SizedBox(height: 5),
            const Text(
              'Các số điện thoại này sẽ nhận thông báo khi có sự cố.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 25),

            // --- CHỦ XE ---
            _buildPhoneField(
              label: 'Số điện thoại chủ xe',
              controller: _ownerPhoneController,
              icon: Icons.person_pin,
              onSave: _saveOwnerPhone,
              btnColor: Colors.indigo,
            ),

            const SizedBox(height: 15),
            const Divider(thickness: 1, indent: 20, endIndent: 20),
            const SizedBox(height: 15),

            // --- NGƯỜI THÂN ---
            _buildPhoneField(
              label: 'Số điện thoại người thân',
              controller: _relativePhoneController,
              icon: Icons.people_outline,
              onSave: _saveRelativePhone,
              btnColor: Colors.teal,
            ),
            
            const SizedBox(height: 30),
            const Text(
              '* Lưu ý: Số điện thoại sẽ được tự động làm sạch (loại bỏ khoảng trắng) khi gửi lên hệ thống.',
              style: TextStyle(color: Colors.grey, fontSize: 11, fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
