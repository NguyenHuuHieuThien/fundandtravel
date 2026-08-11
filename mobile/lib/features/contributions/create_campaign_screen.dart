import 'package:flutter/material.dart';

class CreateCampaignScreen extends StatefulWidget {
  final String groupId;

  const CreateCampaignScreen({super.key, required this.groupId});

  @override
  State<CreateCampaignScreen> createState() => _CreateCampaignScreenState();
}

class _CreateCampaignScreenState extends State<CreateCampaignScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController(text: '500000');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo Kỳ Đóng Quỹ Mới')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Tên Kỳ Đóng Quỹ *', hintText: 'Ví dụ: Đóng quỹ Tháng 09/2026'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Số tiền thu / thành viên (VND) *', suffixText: '₫'),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã phát động kỳ đóng quỹ!')));
                  Navigator.pop(context);
                },
                child: const Text('Phát Động Kỳ Đóng Quỹ'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
