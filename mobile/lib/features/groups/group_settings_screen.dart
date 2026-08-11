import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class GroupSettingsScreen extends StatefulWidget {
  final String groupId;

  const GroupSettingsScreen({super.key, required this.groupId});

  @override
  State<GroupSettingsScreen> createState() => _GroupSettingsScreenState();
}

class _GroupSettingsScreenState extends State<GroupSettingsScreen> {
  bool _requireApproval = true;
  bool _allowMemberCreate = true;
  bool _allowPartialPayment = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cài Đặt Nhóm Quỹ')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          SwitchListTile(
            title: const Text('Phê duyệt khoản chi'),
            subtitle: const Text('Yêu cầu Admin/Thủ quỹ duyệt trước khi trừ tiền'),
            value: _requireApproval,
            onChanged: (v) => setState(() => _requireApproval = v),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Thành viên tự tạo khoản chi'),
            subtitle: const Text('Cho phép mọi thành viên tạo đề xuất chi tiêu'),
            value: _allowMemberCreate,
            onChanged: (v) => setState(() => _allowMemberCreate = v),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Đóng quỹ nhiều lần (Partial)'),
            subtitle: const Text('Thành viên có thể đóng lẻ làm nhiều đợt'),
            value: _allowPartialPayment,
            onChanged: (v) => setState(() => _allowPartialPayment = v),
          ),
          const Divider(),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã lưu cài đặt nhóm!')));
            },
            child: const Text('Lưu Thay Đổi'),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Giải Tán Nhóm?'),
                  content: const Text('Hành động này không thể hoàn tác. Toàn bộ lịch sử quỹ sẽ bị lưu trữ.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      child: const Text('Giải Tán'),
                    ),
                  ],
                ),
              );
            },
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Giải Tán Nhóm Quỹ'),
          ),
        ],
      ),
    );
  }
}
