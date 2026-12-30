import 'package:material_ui/material_ui.dart';

/// หน้าจอชั่วคราวสำหรับเฟส 1 (จะพัฒนาเต็มรูปแบบในเฟส 2)
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ค้นหาสินค้า')),
      body: const Center(child: Text('กำลังพัฒนาหน้าค้นหา...')),
    );
  }
}
