import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'tracking/presentation/bloc/tracking_bloc.dart';
import 'tracking/presentation/bloc/tracking_event.dart';
import 'tracking/data/repositories/tracking_repository_impl.dart';

class RelativeContactTab extends StatefulWidget {
  const RelativeContactTab({super.key});

  @override
  State<RelativeContactTab> createState() => _RelativeContactTabState();
}

class _RelativeContactTabState extends State<RelativeContactTab> {
  final TextEditingController _ownerPhoneController = TextEditingController();
  final TextEditingController _relativePhoneController = TextEditingController();
  final TrackingRepositoryImpl _repository = TrackingRepositoryImpl();

  bool _isEditingOwner = false;
  bool _isEditingRelative = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    try {
      final phones = await _repository.getSavedPhoneNumbers();
      setState(() {
        _ownerPhoneController.text = phones['owner_phone'] ?? '';
        _relativePhoneController.text = phones['relative_phone'] ?? '';
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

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
      setState(() => _isEditingOwner = false);
      _showSuccessSnackBar('Đã cập nhật SĐT Chủ xe');
    }
  }

  void _saveRelativePhone() {
    String phone = _relativePhoneController.text.trim();
    if (phone.isNotEmpty) {
      context.read<TrackingBloc>().add(UpdateRelativePhonePressed(phone));
      setState(() => _isEditingRelative = false);
      _showSuccessSnackBar('Đã cập nhật SĐT Người thân');
    }
  }

  void _showSuccessSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.teal,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildContactTile({
    required String label,
    required TextEditingController controller,
    required bool isEditing,
    required IconData icon,
    required VoidCallback onEdit,
    required VoidCallback onSave,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: isEditing
                ? TextField(
                    controller: controller,
                    keyboardType: TextInputType.phone,
                    autofocus: true,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: 'Nhập số điện thoại',
                      isDense: true,
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                      const SizedBox(height: 2),
                      Text(
                        controller.text.isEmpty ? 'Chưa cập nhật' : controller.text,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                      ),
                    ],
                  ),
          ),
          IconButton(
            onPressed: isEditing ? onSave : onEdit,
            icon: Icon(
              isEditing ? Icons.check_circle : Icons.edit_note,
              color: isEditing ? Colors.green : Colors.grey[400],
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('LIÊN HỆ', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: Column(
              children: [
                const SizedBox(height: 40),
                _buildContactTile(
                  label: 'CHỦ SỞ HỮU',
                  controller: _ownerPhoneController,
                  isEditing: _isEditingOwner,
                  icon: Icons.person,
                  color: Colors.indigo,
                  onEdit: () => setState(() => _isEditingOwner = true),
                  onSave: _saveOwnerPhone,
                ),
                _buildContactTile(
                  label: 'NGƯỜI THÂN',
                  controller: _relativePhoneController,
                  isEditing: _isEditingRelative,
                  icon: Icons.family_restroom,
                  color: Colors.teal,
                  onEdit: () => setState(() => _isEditingRelative = true),
                  onSave: _saveRelativePhone,
                ),
                const Spacer(),
                Text(
                  'DỮ LIỆU ĐÃ ĐƯỢC ĐỒNG BỘ',
                  style: TextStyle(color: Colors.grey[300], fontSize: 10, letterSpacing: 1),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
    );
  }
}
