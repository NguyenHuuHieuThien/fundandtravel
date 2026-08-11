import 'package:flutter/material.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedType = 'CLASS';
  bool _requireApproval = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo Nhóm Quỹ Mới')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Tên Nhóm Quỹ *',
                  hintText: 'Ví dụ: Quỹ Lớp K65, Quỹ Du Lịch 2026',
                ),
                validator: (v) => v?.isEmpty == true ? 'Vui lòng nhập tên nhóm' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Mô tả mục đích quỹ',
                  hintText: 'Nhập mô tả ngắn gọn về nhóm...',
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: const InputDecoration(labelText: 'Loại Hình Nhóm'),
                items: const [
                  DropdownMenuItem(value: 'CLASS', child: Text('Lớp Học')),
                  DropdownMenuItem(value: 'FAMILY', child: Text('Gia Đình')),
                  DropdownMenuItem(value: 'CLUB', child: Text('Câu Lạc Bộ / Đội Nhóm')),
                  DropdownMenuItem(value: 'FRIENDS', child: Text('Nhóm Bạn Bè')),
                  DropdownMenuItem(value: 'PROJECT', child: Text('Dự Án / Công Ty')),
                  DropdownMenuItem(value: 'OTHER', child: Text('Khác')),
                ],
                onChanged: (v) => setState(() => _selectedType = v!),
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                title: const Text('Yêu cầu phê duyệt khoản chi'),
                subtitle: const Text('Khoản chi do thành viên tạo cần Thủ quỹ/Admin duyệt'),
                value: _requireApproval,
                onChanged: (v) => setState(() => _requireApproval = v),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tạo nhóm thành công!')),
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Tạo Nhóm Quỹ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
