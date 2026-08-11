import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/balance_card.dart';

class GroupDetailScreen extends StatelessWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  static const Map<String, Map<String, dynamic>> _mockGroupData = {
    'c1f7a4e2-9b21-4f81-a67b-12d8f99e011a': {
      'name': 'Quỹ Lớp K65 CNTT',
      'shortName': 'K65 CNTT',
      'balance': 15500000,
      'membersCount': 42,
      'role': 'Owner',
    },
    'g2-friends': {
      'name': 'Hội Cầu Lông Cuối Tuần',
      'shortName': 'Cầu Lông',
      'balance': 2300000,
      'membersCount': 12,
      'role': 'Thành Viên',
    },
    'g3-family': {
      'name': 'Quỹ Gia Đình Nhỏ',
      'shortName': 'Gia Đình',
      'balance': 8500000,
      'membersCount': 5,
      'role': 'Thủ Quỹ',
    },
  };

  @override
  Widget build(BuildContext context) {
    final group = _mockGroupData[groupId] ?? {
      'name': 'Quỹ Lớp K65 CNTT',
      'shortName': 'K65 CNTT',
      'balance': 15500000,
      'membersCount': 42,
      'role': 'Owner',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(group['name']),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/groups/$groupId/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance Hero Card for Selected Group
            BalanceCard(
              balance: group['balance'],
              groupName: group['shortName'],
              onDepositPressed: () => context.push('/groups/$groupId/contributions'),
              onExpensePressed: () => context.push('/groups/$groupId/transactions/create-expense'),
            ),
            const SizedBox(height: 24),

            // Quick Modules Grid Navigation
            const Text('Quản Lý Phân Hệ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _buildNavTile(context, Icons.account_balance_outlined, 'Danh Sách Quỹ', AppColors.primary, () => context.push('/groups/$groupId/funds')),
                _buildNavTile(context, Icons.receipt_long_outlined, 'Giao Dịch', AppColors.accent, () => context.push('/groups/$groupId/transactions')),
                _buildNavTile(context, Icons.price_check_outlined, 'Đóng Quỹ', AppColors.success, () => context.push('/groups/$groupId/contributions')),
                _buildNavTile(context, Icons.people_outline, 'Thành Viên', AppColors.warning, () => context.push('/groups/$groupId/members')),
                _buildNavTile(context, Icons.handshake_outlined, 'Công Nợ', AppColors.danger, () => context.push('/groups/$groupId/debts')),
                _buildNavTile(context, Icons.pie_chart_outline, 'Ngân Sách', AppColors.info, () => context.push('/groups/$groupId/budgets')),
                _buildNavTile(context, Icons.bar_chart_outlined, 'Báo Cáo', Colors.purple, () => context.push('/groups/$groupId/reports')),
                _buildNavTile(context, Icons.person_add_outlined, 'Mời Bạn', Colors.teal, () => _showInviteModal(context)),
                _buildNavTile(context, Icons.settings_outlined, 'Cài Đặt', Colors.blueGrey, () => context.push('/groups/$groupId/settings')),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Group Activity Feed
            const Text('Hoạt Động Mới Nhất', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: AppColors.successLight, child: Icon(Icons.payment, color: AppColors.success)),
                title: Text('Thành viên đã đóng tiền vào ${group['shortName']}'),
                subtitle: const Text('Hôm nay, 12:05'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavTile(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(backgroundColor: color.withValues(alpha: 0.15), child: Icon(icon, color: color, size: 22)),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showInviteModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Mời Thành Viên Vào Nhóm', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const TextField(
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Mã Mời Tham Gia',
                suffixIcon: Icon(Icons.copy),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã sao chép link mời!')));
                },
                icon: const Icon(Icons.share),
                label: const Text('Chia Sẻ Link Mời'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
