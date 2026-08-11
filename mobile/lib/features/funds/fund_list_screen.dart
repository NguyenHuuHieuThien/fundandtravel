import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/money_text.dart';

class FundListScreen extends StatelessWidget {
  final String groupId;

  const FundListScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Danh Sách Các Quỹ')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildFundCard(context, 'Quỹ Hoạt Động Hằng Tháng', 12500000, 'ACTIVE', 'Quỹ chính duy trì hoạt động'),
          _buildFundCard(context, 'Quỹ Sự Kiện 20/11', 3000000, 'ACTIVE', 'Quỹ cho chương trình 20/11'),
          _buildFundCard(context, 'Quỹ Từ Thiện & Dự Phòng', 0, 'FROZEN', 'Quỹ tạm đóng'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/groups/$groupId/funds/create'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Tạo Quỹ Mới'),
      ),
    );
  }

  Widget _buildFundCard(BuildContext context, String name, dynamic balance, String status, String desc) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 8),
            MoneyText(amount: balance, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: status == 'ACTIVE' ? AppColors.successLight : AppColors.warningLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(status, style: TextStyle(color: status == 'ACTIVE' ? AppColors.success : AppColors.warning, fontSize: 10, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
