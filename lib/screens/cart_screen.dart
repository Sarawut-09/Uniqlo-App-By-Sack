import 'package:material_ui/material_ui.dart';

/// หน้าจอชั่วคราวสำหรับเฟส 1 (จะพัฒนาเต็มรูปแบบในเฟส 3)
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ตะกร้าสินค้า')),
      body: const Center(child: Text('กำลังพัฒนาหน้าตะกร้าสินค้า...')),
    );
  }
}
