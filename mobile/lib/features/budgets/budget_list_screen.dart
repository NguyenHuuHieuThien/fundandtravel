import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/money_text.dart';

class BudgetListScreen extends StatelessWidget {
  final String groupId;

  const BudgetListScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ngân Sách Chi Tiêu')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildBudgetTile('Ăn Uống', 3000000, 2700000, 0.90),
          _buildBudgetTile('Học Tập', 5000000, 1200000, 0.24),
          _buildBudgetTile('Sự Kiện', 10000000, 4500000, 0.45),
        ],
      ),
    );
  }

  Widget _buildBudgetTile(String name, dynamic cap, dynamic spent, double progress) {
    final bool isWarning = progress >= 0.85;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('${(progress * 100).toStringAsFixed(0)}%', style: TextStyle(color: isWarning ? AppColors.danger : AppColors.success, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: isWarning ? AppColors.danger : AppColors.primary,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text('Đã chi: ', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    MoneyText(amount: spent, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
                Row(
                  children: [
                    const Text('Hạn mức: ', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    MoneyText(amount: cap, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
