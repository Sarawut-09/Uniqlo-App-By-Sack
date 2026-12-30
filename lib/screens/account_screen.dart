import 'package:material_ui/material_ui.dart';

/// หน้าจอชั่วคราวสำหรับเฟส 1 (จะพัฒนาเต็มรูปแบบในเฟส 3)
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('บัญชีของฉัน')),
      body: const Center(child: Text('กรุณาเข้าสู่ระบบ')),
    );
  }
}
