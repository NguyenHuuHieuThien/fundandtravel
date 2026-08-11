import 'package:flutter/material.dart';

class CreateIncomeScreen extends StatefulWidget {
  final String groupId;

  const CreateIncomeScreen({super.key, required this.groupId});

  @override
  State<CreateIncomeScreen> createState() => _CreateIncomeScreenState();
}

class _CreateIncomeScreenState extends State<CreateIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ghi Nhận Khoản Thu')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(labelText: 'Số tiền thu (VND)', suffixText: '₫'),
                validator: (v) => v?.isEmpty == true ? 'Nhập số tiền' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Nội dung khoản thu / Tài trợ'),
                validator: (v) => v?.isEmpty == true ? 'Nhập nội dung' : null,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ghi nhận khoản thu thành công!')));
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Ghi Nhận Thu'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
