import 'package:flutter/material.dart';

class CreateExpenseScreen extends StatefulWidget {
  final String groupId;

  const CreateExpenseScreen({super.key, required this.groupId});

  @override
  State<CreateExpenseScreen> createState() => _CreateExpenseScreenState();
}

class _CreateExpenseScreenState extends State<CreateExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedFund = 'Quỹ Hoạt Động';
  String _selectedCategory = 'Ăn Uống';
  bool _splitExpense = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo Khoản Chi Mới')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  labelText: 'Số tiền chi (VND) *',
                  suffixText: '₫',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (v) => v?.isEmpty == true ? 'Nhập số tiền chi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Nội dung chi tiêu *',
                  hintText: 'Ví dụ: Mua dụng cụ, Tiệc liên hoan',
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                validator: (v) => v?.isEmpty == true ? 'Nhập nội dung chi' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Danh Mục Chi', prefixIcon: Icon(Icons.category_outlined)),
                items: const [
                  DropdownMenuItem(value: 'Ăn Uống', child: Text('Ăn Uống')),
                  DropdownMenuItem(value: 'Học Tập', child: Text('Học Tập / Tài Liệu')),
                  DropdownMenuItem(value: 'Sự Kiện', child: Text('Sự Kiện / Tiệc')),
                  DropdownMenuItem(value: 'Đi Lại', child: Text('Đi Lại')),
                  DropdownMenuItem(value: 'Khác', child: Text('Khác')),
                ],
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedFund,
                decoration: const InputDecoration(labelText: 'Chọn Quỹ Trích Chi', prefixIcon: Icon(Icons.account_balance_wallet_outlined)),
                items: const [
                  DropdownMenuItem(value: 'Quỹ Hoạt Động', child: Text('Quỹ Hoạt Động')),
                  DropdownMenuItem(value: 'Quỹ Sự Kiện 20/11', child: Text('Quỹ Sự Kiện 20/11')),
                ],
                onChanged: (v) => setState(() => _selectedFund = v!),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Chia tiền chi tiêu (Split Expense)'),
                subtitle: const Text('Tự động tạo công nợ nợ tiền giữa các thành viên'),
                value: _splitExpense,
                onChanged: (v) => setState(() => _splitExpense = v),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Tải Lên Hóa Đơn / Chứng Từ'),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tạo khoản chi thành công! (Chờ duyệt)')),
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Gửi Đề Xuất Chi'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
