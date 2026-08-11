import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/money_text.dart';

class GroupReportsScreen extends StatelessWidget {
  final String groupId;

  const GroupReportsScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo Cáo & Thống Kê'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã tạo job xuất báo cáo Excel bất đồng bộ!')));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chart Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Thu vs Chi Tháng 08/2026', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 200,
                      child: BarChart(
                        BarChartData(
                          barGroups: [
                            BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 20, color: AppColors.success, width: 22)]),
                            BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 4.5, color: AppColors.danger, width: 22)]),
                          ],
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, m) {
                                  if (v == 1) return const Text('Tổng Thu');
                                  if (v == 2) return const Text('Tổng Chi');
                                  return const Text('');
                                },
                              ),
                            ),
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Breakdown Summary Table
            const Text('Chi Tiết Phân Phối', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildReportRow('Tổng Thu Đóng Quỹ', 20000000, AppColors.success),
            _buildReportRow('Tổng Chi Hoạt Động', 4500000, AppColors.danger),
            _buildReportRow('Công Nợ Cần Thu', 2000000, AppColors.warning),
            _buildReportRow('Số Dư Thực Tế Khoản Quỹ', 15500000, AppColors.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildReportRow(String label, dynamic amount, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: MoneyText(amount: amount, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
      ),
    );
  }
}
