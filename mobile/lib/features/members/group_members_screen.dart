import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class GroupMembersScreen extends StatelessWidget {
  final String groupId;

  const GroupMembersScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thành Viên Nhóm (42)')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildMemberTile(context, 'Nguyễn Văn A', 'A Lớp Trưởng', 'OWNER', true),
          _buildMemberTile(context, 'Nguyễn Văn B', 'Thủ Quỹ B', 'TREASURER', false),
          _buildMemberTile(context, 'Trần Thị C', 'Thành Viên C', 'MEMBER', false),
          _buildMemberTile(context, 'Lê Văn D', 'Thành Viên D', 'MEMBER', false),
        ],
      ),
    );
  }

  Widget _buildMemberTile(BuildContext context, String name, String nickname, String role, bool isOwner) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isOwner ? AppColors.primary : AppColors.accent,
          child: Text(name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('$nickname • Role: $role'),
        trailing: isOwner
            ? null
            : PopupMenuButton(
                itemBuilder: (ctx) => [
                  const PopupMenuItem(value: 'role', child: Text('Đổi vai trò / phân quyền')),
                  const PopupMenuItem(value: 'remove', child: Text('Xóa khỏi nhóm', style: TextStyle(color: AppColors.danger))),
                ],
                onSelected: (val) {
                  if (val == 'role') {
                    _showRoleDialog(context, name);
                  }
                },
              ),
      ),
    );
  }

  void _showRoleDialog(BuildContext context, String name) {
    String selectedRole = 'TREASURER';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Phân Quyền Cho $name'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String>(
                  title: const Text('Admin (Quản trị viên)'),
                  value: 'ADMIN',
                  groupValue: selectedRole,
                  onChanged: (val) => setState(() => selectedRole = val!),
                ),
                RadioListTile<String>(
                  title: const Text('Treasurer (Thủ quỹ)'),
                  value: 'TREASURER',
                  groupValue: selectedRole,
                  onChanged: (val) => setState(() => selectedRole = val!),
                ),
                RadioListTile<String>(
                  title: const Text('Accountant (Kế toán)'),
                  value: 'ACCOUNTANT',
                  groupValue: selectedRole,
                  onChanged: (val) => setState(() => selectedRole = val!),
                ),
                RadioListTile<String>(
                  title: const Text('Member (Thành viên)'),
                  value: 'MEMBER',
                  groupValue: selectedRole,
                  onChanged: (val) => setState(() => selectedRole = val!),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Cập Nhật')),
        ],
      ),
    );
  }
}
