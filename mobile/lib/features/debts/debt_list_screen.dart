import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/money_text.dart';

class DebtListScreen extends StatelessWidget {
  final String groupId;

  const DebtListScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Công Nợ & Quyết Toán')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildDebtTile(context, debtor: 'Nguyễn Văn B', creditor: 'Nguyễn Văn A', amount: 300000, reason: 'Chia tiền tiệc Lớp K65'),
          _buildDebtTile(context, debtor: 'Trần Thị C', creditor: 'Nguyễn Văn A', amount: 300000, reason: 'Chia tiền tiệc Lớp K65'),
          _buildDebtTile(context, debtor: 'Nguyễn Văn A', creditor: 'Lê Văn D', amount: 150000, reason: 'Chia tiền in ấn tài liệu'),
        ],
      ),
    );
  }

  Widget _buildDebtTile(BuildContext context, {required String debtor, required String creditor, required dynamic amount, required String reason}) {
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
                Text('$debtor ➔ $creditor', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                MoneyText(amount: amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.danger)),
              ],
            ),
            const SizedBox(height: 4),
            Text('Lý do: $reason', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã ghi nhận thanh toán quyết toán nợ!')));
                },
                icon: const Icon(Icons.check, size: 16),
                label: const Text('Thanh Toán Quyết Toán'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
