import 'package:material_ui/material_ui.dart';

/// หน้าจอชั่วคราวสำหรับเฟส 1 (จะพัฒนาเต็มรูปแบบในเฟส 3)
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('รายการโปรด')),
      body: const Center(child: Text('กำลังพัฒนาหน้ารายการโปรด...')),
    );
  }
}
