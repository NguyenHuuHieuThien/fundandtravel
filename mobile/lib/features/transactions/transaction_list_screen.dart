import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/status_badge.dart';

class TransactionListScreen extends StatelessWidget {
  final String groupId;

  const TransactionListScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch Sử Giao Dịch'),
        actions: [
          IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildTransactionTile(
            context,
            id: 'tx-1',
            title: 'Mua nước ngọt đại hội K65',
            category: 'Ăn Uống',
            fund: 'Quỹ Hoạt Động',
            amount: -500000,
            status: 'COMPLETED',
            date: '11/08/2026 10:30',
          ),
          _buildTransactionTile(
            context,
            id: 'tx-2',
            title: 'Đóng quỹ tháng 08 - Nguyễn Văn B',
            category: 'Đóng Quỹ',
            fund: 'Quỹ Hoạt Động',
            amount: 500000,
            status: 'COMPLETED',
            date: '10/08/2026 15:45',
          ),
          _buildTransactionTile(
            context,
            id: 'tx-3',
            title: 'Chi in ấn tài liệu hội thảo',
            category: 'Học Tập',
            fund: 'Quỹ Hoạt Động',
            amount: -1200000,
            status: 'PENDING',
            date: '09/08/2026 09:15',
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: FloatingActionButton.extended(
                heroTag: 'income',
                elevation: 3,
                onPressed: () => context.push('/groups/$groupId/transactions/create-income'),
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Ghi Nhận Thu', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FloatingActionButton.extended(
                heroTag: 'expense',
                elevation: 3,
                onPressed: () => context.push('/groups/$groupId/transactions/create-expense'),
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.remove_circle_outline),
                label: const Text('Tạo Khoản Chi', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionTile(
    BuildContext context, {
    required String id,
    required String title,
    required String category,
    required String fund,
    required dynamic amount,
    required String status,
    required String date,
  }) {
    final bool isExpense = (amount is num && amount < 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () => _showTransactionDetailModal(context, title, amount, category, fund, date, status),
        leading: CircleAvatar(
          backgroundColor: isExpense ? AppColors.dangerLight : AppColors.successLight,
          child: Icon(
            isExpense ? Icons.arrow_upward : Icons.arrow_downward,
            color: isExpense ? AppColors.danger : AppColors.success,
          ),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('$category • $fund', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            Text(date, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            MoneyText(
              amount: amount,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isExpense ? AppColors.danger : AppColors.success,
              ),
            ),
            const SizedBox(height: 4),
            StatusBadge(status: status),
          ],
        ),
      ),
    );
  }

  void _showTransactionDetailModal(BuildContext context, String title, dynamic amount, String cat, String fund, String date, String status) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Chi Tiết Giao Dịch', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                StatusBadge(status: status),
              ],
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            MoneyText(amount: amount, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const Divider(height: 32),
            _buildDetailRow('Danh mục', cat),
            _buildDetailRow('Quỹ chi trả', fund),
            _buildDetailRow('Thời gian', date),
            _buildDetailRow('Người tạo', 'Nguyễn Văn A'),
            const SizedBox(height: 24),
            if (status == 'PENDING') ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Từ Chối'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã duyệt khoản chi!')));
                      },
                      child: const Text('Duyệt Khoản Chi'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã tạo giao dịch đảo (Reversal)!')));
                  },
                  icon: const Icon(Icons.undo),
                  label: const Text('Đảo Giao Dịch (Reversal)'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
