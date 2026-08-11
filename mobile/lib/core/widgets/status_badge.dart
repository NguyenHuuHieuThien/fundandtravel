import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final String label = _mapStatusLabel(status);
    final Color color = _mapStatusColor(status);
    final Color bgColor = color.withValues(alpha: 0.15);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _mapStatusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
      case 'SUCCESS':
      case 'COMPLETED':
        return 'Đã thanh toán';
      case 'PENDING':
      case 'CREATED':
      case 'INITIATED':
        return 'Chờ xử lý';
      case 'PARTIAL':
        return 'Thanh toán 1 phần';
      case 'OVERDUE':
        return 'Quá hạn';
      case 'FAILED':
        return 'Thất bại';
      case 'EXPIRED':
        return 'Hết hạn';
      case 'REVERSED':
        return 'Đã đảo';
      default:
        return status;
    }
  }

  Color _mapStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
      case 'SUCCESS':
      case 'COMPLETED':
        return AppColors.success;
      case 'PENDING':
      case 'CREATED':
      case 'INITIATED':
      case 'PARTIAL':
        return AppColors.warning;
      case 'OVERDUE':
      case 'FAILED':
      case 'EXPIRED':
        return AppColors.danger;
      default:
        return AppColors.info;
    }
  }
}
