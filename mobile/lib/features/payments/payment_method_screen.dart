import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/money_text.dart';

class PaymentMethodScreen extends StatelessWidget {
  const PaymentMethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chọn Phương Thức Thanh Toán')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: AppColors.primaryContainer,
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Đóng Quỹ Tháng 08/2026', style: TextStyle(fontWeight: FontWeight.bold)),
                    MoneyText(amount: 500000, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Cổng Thanh Toán Tự Động', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildMethodTile(
              context,
              title: 'Ví Điện Tử MoMo',
              subtitle: 'Thanh toán trực tiếp qua App MoMo hoặc QR',
              iconColor: const Color(0xFFA50064),
              icon: Icons.account_balance_wallet,
              onTap: () => context.push('/payment/momo'),
            ),
            _buildMethodTile(
              context,
              title: 'Chuyển Khoản Ngân Hàng (VietQR)',
              subtitle: 'Quét mã QR chuyển khoản tự động khớp lệnh',
              iconColor: AppColors.info,
              icon: Icons.qr_code,
              onTap: () => context.push('/payment/momo'),
            ),
            const SizedBox(height: 24),
            const Text('Thanh Toán Thủ Công', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildMethodTile(
              context,
              title: 'Tiền Mặt',
              subtitle: 'Nộp tiền trực tiếp cho Thủ Quỹ nhóm',
              iconColor: AppColors.success,
              icon: Icons.payments_outlined,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã gửi yêu cầu nộp tiền mặt cho thủ quỹ.')));
                context.go('/home');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodTile(BuildContext context, {required String title, required String subtitle, required Color iconColor, required IconData icon, required VoidCallback onTap}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(backgroundColor: iconColor.withValues(alpha: 0.15), child: Icon(icon, color: iconColor)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
