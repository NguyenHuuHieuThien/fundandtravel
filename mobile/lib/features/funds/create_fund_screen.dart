import 'package:flutter/material.dart';

class CreateFundScreen extends StatefulWidget {
  final String groupId;

  const CreateFundScreen({super.key, required this.groupId});

  @override
  State<CreateFundScreen> createState() => _CreateFundScreenState();
}

class _CreateFundScreenState extends State<CreateFundScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _initialBalanceController = TextEditingController(text: '0');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo Quỹ Mới')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Tên Quỹ *', hintText: 'Ví dụ: Quỹ Hoạt Động, Quỹ Từ Thiện'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'Mô tả mục đích quỹ'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _initialBalanceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Số dư khởi tạo (VND)', suffixText: '₫'),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tạo quỹ thành công!')));
                  Navigator.pop(context);
                },
                child: const Text('Tạo Quỹ'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
