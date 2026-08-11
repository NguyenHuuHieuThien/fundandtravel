import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/money_text.dart';

class MomoPaymentScreen extends StatefulWidget {
  const MomoPaymentScreen({super.key});

  @override
  State<MomoPaymentScreen> createState() => _MomoPaymentScreenState();
}

class _MomoPaymentScreenState extends State<MomoPaymentScreen> {
  bool _isVerifying = false;

  void _simulateCheckPayment() {
    setState(() => _isVerifying = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        context.go('/payment/result?status=SUCCESS');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thanh Toán Qua MoMo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text('Mã Đơn Hàng: GF-1786450000-88192', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 8),
            const MoneyText(amount: 500000, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 24),

            // QR Code Box
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    QrImageView(
                      data: 'https://test-payment.momo.vn/v2/gateway/pay?s=GF-1786450000-88192',
                      version: QrVersions.auto,
                      size: 200.0,
                    ),
                    const SizedBox(height: 16),
                    const Text('Quét mã QR bằng App MoMo để thanh toán', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFA50064)),
                onPressed: _simulateCheckPayment,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Mở App MoMo Thanh Toán'),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _isVerifying ? null : _simulateCheckPayment,
              child: _isVerifying
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Tôi Đã Thanh Toán - Kiểm Tra'),
            ),
          ],
        ),
      ),
    );
  }
}
