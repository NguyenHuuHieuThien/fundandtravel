import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/status_badge.dart';

class ContributionListScreen extends StatelessWidget {
  final String groupId;

  const ContributionListScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    const double progress = 0.70; // 70%

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kỳ Đóng Quỹ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => context.push('/groups/$groupId/campaigns/create'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Campaign Header Progress Card
            Card(
              color: AppColors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Đóng Quỹ Tháng 08/2026', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
                    const SizedBox(height: 4),
                    const Text('Mục tiêu: 500.000đ / thành viên • Hạn đóng: 31/08/2026', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                      backgroundColor: Colors.white,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Đã thu được:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            MoneyText(amount: 14000000, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Chỉ tiêu:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            MoneyText(amount: 20000000, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Member Contribution Status Table
            const Text('Danh Sách Thành Viên (28/40 Đã Đóng)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildMemberStatusTile(context, 'Nguyễn Văn A', 500000, 'PAID', '11/08/2026'),
            _buildMemberStatusTile(context, 'Nguyễn Văn B', 500000, 'PAID', '10/08/2026'),
            _buildMemberStatusTile(context, 'Trần Thị C', 500000, 'PENDING', null),
            _buildMemberStatusTile(context, 'Lê Văn D', 500000, 'OVERDUE', null),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: ElevatedButton.icon(
          onPressed: () => context.push('/payment/methods'),
          icon: const Icon(Icons.payment),
          label: const Text('Thanh Toán Đóng Quỹ Của Tôi (500.000đ)'),
        ),
      ),
    );
  }

  Widget _buildMemberStatusTile(BuildContext context, String name, dynamic amount, String status, String? date) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(child: Text(name[0])),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(date != null ? 'Đã đóng vào $date' : 'Chưa đóng tiền'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            MoneyText(amount: amount, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            StatusBadge(status: status),
          ],
        ),
      ),
    );
  }
}
