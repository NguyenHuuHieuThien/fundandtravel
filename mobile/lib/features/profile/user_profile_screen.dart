import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trang Cá Nhân')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // User Info Header Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primary,
                    child: const Text('A', style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Nguyễn Văn A', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('user@example.com', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        Text('0901234567', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text('Cài Đặt Tài Khoản & Bảo Mật', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildSettingsTile(Icons.person_outline, 'Chỉnh sửa thông tin cá nhân', () {}),
          _buildSettingsTile(Icons.lock_outline, 'Đổi mật khẩu', () {}),
          _buildSettingsTile(Icons.devices_outlined, 'Quản lý thiết bị đăng nhập', () {}),
          _buildSettingsTile(Icons.security_outlined, 'Bảo mật 2 lớp (2FA)', () {}),
          const SizedBox(height: 16),

          const Text('Ứng Dụng', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildSettingsTile(Icons.notifications_active_outlined, 'Cài đặt thông báo Push', () {}),
          _buildSettingsTile(Icons.language_outlined, 'Ngôn ngữ (Tiếng Việt)', () {}),
          _buildSettingsTile(Icons.info_outline, 'Phiên bản ứng dụng v2.0.0', null),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
              onPressed: () => context.go('/login'),
              icon: const Icon(Icons.logout),
              label: const Text('Đăng Xuất'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, VoidCallback? onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
        trailing: onTap != null ? const Icon(Icons.chevron_right, size: 20) : null,
      ),
    );
  }
}
