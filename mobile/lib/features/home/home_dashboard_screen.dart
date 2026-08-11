import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/balance_card.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/status_badge.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.primaryLight,
              child: const Text('A', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Xin chào, Nguyễn Văn A', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('Quản lý quỹ nhóm của bạn', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance Card
            BalanceCard(
              balance: 15500000,
              groupName: 'Quỹ Lớp K65 CNTT',
              onDepositPressed: () => context.push('/groups/c1f7a4e2/contributions'),
              onExpensePressed: () => context.push('/groups/c1f7a4e2/transactions/create-expense'),
            ),
            const SizedBox(height: 24),

            // Quick Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Tổng Thu',
                    amount: 20000000,
                    icon: Icons.arrow_downward,
                    iconColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Tổng Chi',
                    amount: 4500000,
                    icon: Icons.arrow_upward,
                    iconColor: AppColors.danger,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Pending Contribution Section
            _buildSectionHeader('Đóng Quỹ Cần Thanh Toán', () {}),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Đóng Quỹ Tháng 08/2026', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            SizedBox(height: 4),
                            Text('Hạn đóng: 31/08/2026', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                        StatusBadge(status: 'PENDING'),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Số tiền cần đóng:', style: TextStyle(color: AppColors.textSecondary)),
                        MoneyText(
                          amount: 500000,
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/payment/methods'),
                        icon: const Icon(Icons.payment, size: 18),
                        label: const Text('Thanh Toán Ngay Qua MoMo'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Recent Transactions Section
            _buildSectionHeader('Giao Dịch Gần Đây', () => context.push('/groups/c1f7a4e2/transactions')),
            const SizedBox(height: 12),
            _buildRecentTransactionTile(
              title: 'Mua nước ngọt đại hội K65',
              date: 'Hôm nay, 10:30',
              amount: -500000,
              category: 'Ăn Uống',
            ),
            _buildRecentTransactionTile(
              title: 'Đóng quỹ tháng 08 - Nguyễn Văn B',
              date: 'Hôm qua, 15:45',
              amount: 500000,
              category: 'Đóng Quỹ',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required dynamic amount,
    required IconData icon,
    required Color iconColor,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: iconColor.withValues(alpha: 0.15),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  MoneyText(amount: amount, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        TextButton(onPressed: onSeeAll, child: const Text('Xem tất cả')),
      ],
    );
  }

  Widget _buildRecentTransactionTile({
    required String title,
    required String date,
    required dynamic amount,
    required String category,
  }) {
    final bool isExpense = (amount is num && amount < 0);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isExpense ? AppColors.dangerLight : AppColors.successLight,
          child: Icon(
            isExpense ? Icons.arrow_upward : Icons.arrow_downward,
            color: isExpense ? AppColors.danger : AppColors.success,
          ),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text('$category • $date', style: const TextStyle(fontSize: 12)),
        trailing: MoneyText(
          amount: amount,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: isExpense ? AppColors.danger : AppColors.success,
          ),
        ),
      ),
    );
  }
}
