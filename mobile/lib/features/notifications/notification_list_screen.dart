import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';

class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({super.key});

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _notifications = [
    {
      'id': 'n1',
      'type': 'PAYMENT',
      'title': 'Thanh toán thành công qua MoMo',
      'message': 'Giao dịch #GF-88192 đóng 500.000đ vào Quỹ Lớp K65 CNTT đã hoàn tất.',
      'time': 'Vừa xong (12:05)',
      'isRead': false,
      'group': 'Quỹ Lớp K65 CNTT',
      'icon': Icons.check_circle_outline,
      'iconColor': AppColors.success,
      'actionRoute': '/payment/result?status=SUCCESS',
      'actionText': 'Xem hóa đơn',
    },
    {
      'id': 'n2',
      'type': 'CAMPAIGN',
      'title': 'Nhắc đóng quỹ Tháng 08/2026',
      'message': 'Thủ quỹ đã phát động đợt đóng quỹ mới. Hạn đóng: 31/08/2026. Số tiền: 500.000đ.',
      'time': '2 giờ trước',
      'isRead': false,
      'group': 'Quỹ Lớp K65 CNTT',
      'icon': Icons.campaign_outlined,
      'iconColor': AppColors.primary,
      'actionRoute': '/payment/methods',
      'actionText': 'Thanh toán ngay',
    },
    {
      'id': 'n3',
      'type': 'APPROVAL',
      'title': 'Khoản chi mới cần bạn duyệt',
      'message': 'Nguyễn Văn B đề xuất chi 500.000đ trích Quỹ Hoạt Động (Nội dung: Mua nước ngọt).',
      'time': 'Hôm qua, 14:20',
      'isRead': true,
      'group': 'Quỹ Lớp K65 CNTT',
      'icon': Icons.receipt_long_outlined,
      'iconColor': AppColors.warning,
      'actionRoute': '/groups/c1f7a4e2/transactions',
      'actionText': 'Xem khoản chi',
    },
    {
      'id': 'n4',
      'type': 'DEBT',
      'title': 'Nhắc nhở quyết toán công nợ',
      'message': 'Trần Thị C đã ghi nhận yêu cầu quyết toán 300.000đ tiệc liên hoan K65.',
      'time': '10/08/2026',
      'isRead': true,
      'group': 'Hội Cầu Lông',
      'icon': Icons.handshake_outlined,
      'iconColor': AppColors.danger,
      'actionRoute': '/groups/g2-friends/debts',
      'actionText': 'Xem công nợ',
    },
    {
      'id': 'n5',
      'type': 'SYSTEM',
      'title': 'Cập nhật phiên bản v2.0.0',
      'message': 'Hệ thống Quản lý Quỹ Nhóm đã hỗ trợ tự động gạch nợ qua MoMo IPN Webhook!',
      'time': '08/08/2026',
      'isRead': true,
      'group': 'Hệ Thống',
      'icon': Icons.system_update_alt,
      'iconColor': AppColors.info,
      'actionRoute': null,
      'actionText': null,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _markAllAsRead() {
    setState(() {
      for (var n in _notifications) {
        n['isRead'] = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã đánh dấu đọc tất cả thông báo!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !(n['isRead'] as bool)).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Thông Báo'),
            if (unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$unreadCount mới',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Đánh dấu đã đọc tất cả',
            icon: const Icon(Icons.done_all),
            onPressed: _markAllAsRead,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Tất cả'),
            Tab(text: 'Chưa đọc'),
            Tab(text: 'Đóng quỹ & Chi'),
            Tab(text: 'Hệ thống'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNotificationList(_notifications),
          _buildNotificationList(_notifications.where((n) => !(n['isRead'] as bool)).toList()),
          _buildNotificationList(_notifications.where((n) => n['type'] == 'PAYMENT' || n['type'] == 'CAMPAIGN' || n['type'] == 'APPROVAL').toList()),
          _buildNotificationList(_notifications.where((n) => n['type'] == 'SYSTEM').toList()),
        ],
      ),
    );
  }

  Widget _buildNotificationList(List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none, size: 64, color: AppColors.textMuted),
            SizedBox(height: 12),
            Text('Không có thông báo nào', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final bool isRead = item['isRead'];

        return Dismissible(
          key: Key(item['id']),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: AppColors.danger,
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (direction) {
            setState(() => _notifications.removeWhere((n) => n['id'] == item['id']));
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: isRead ? AppColors.surface : AppColors.primaryContainer.withValues(alpha: 0.25),
            elevation: isRead ? 0 : 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: isRead ? AppColors.border : AppColors.primary.withValues(alpha: 0.3),
                width: isRead ? 1 : 1.5,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                setState(() => item['isRead'] = true);
                if (item['actionRoute'] != null) {
                  context.push(item['actionRoute']);
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: (item['iconColor'] as Color).withValues(alpha: 0.15),
                          child: Icon(item['icon'], color: item['iconColor'], size: 22),
                        ),
                        if (!isRead)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item['group'],
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                                ),
                              ),
                              Text(
                                item['time'],
                                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item['title'],
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isRead ? FontWeight.w600 : FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['message'],
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
                          ),
                          if (item['actionText'] != null) ...[
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () {
                                  setState(() => item['isRead'] = true);
                                  context.push(item['actionRoute']);
                                },
                                icon: const Icon(Icons.arrow_forward, size: 14),
                                label: Text(item['actionText'], style: const TextStyle(fontSize: 12)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
