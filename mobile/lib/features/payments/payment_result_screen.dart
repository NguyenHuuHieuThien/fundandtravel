import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/money_text.dart';

class PaymentResultScreen extends StatelessWidget {
  final String status;

  const PaymentResultScreen({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final bool isSuccess = status.toUpperCase() == 'SUCCESS';

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: isSuccess ? AppColors.successLight : AppColors.dangerLight,
                child: Icon(
                  isSuccess ? Icons.check_circle : Icons.cancel,
                  size: 64,
                  color: isSuccess ? AppColors.success : AppColors.danger,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                isSuccess ? 'Thanh Toán Thành Công!' : 'Thanh Toán Thất Bại!',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                isSuccess
                    ? 'Hệ thống đã tự động cộng 500.000đ vào Quỹ Lớp K65 CNTT và cập nhật Sổ Cái.'
                    : 'Giao dịch không thành công hoặc bị hủy. Vui lòng thử lại.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              if (isSuccess) ...[
                const MoneyText(amount: 500000, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.primary)),
                const SizedBox(height: 8),
                const Text('Mã giao dịch: 23098129381', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Về Trang Chủ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
