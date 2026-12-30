import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';

/// หน้าบัญชีผู้ใช้ (Account Screen)
/// แสดงสถานะยังไม่ได้เข้าสู่ระบบ พร้อมข้อความ "กรุณาเข้าสู่ระบบ" ตามโจทย์
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _showDemoAuthDialog(BuildContext context, String actionName) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: Text(
          actionName,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'กรุณาเข้าสู่ระบบบัญชีสมาชิก UNIQLO เพื่อใช้งานฟีเจอร์นี้\n'
          'คุณสามารถเลือกซื้อสินค้า บันทึกรายการโปรด และสั่งซื้อในฐานะผู้เยี่ยมชมได้ทันที',
          style: TextStyle(height: 1.5),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('เข้าใจแล้ว'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const BrandLogo(boxSize: 28),
        content: const Text(
          'UNIQLO LifeWear\n\n'
          'เสื้อผ้าที่เรียบง่าย คุณภาพสูง และออกแบบมาเพื่อให้ชีวิตประจำวันของทุกคนดียิ่งขึ้น\n'
          'เวอร์ชัน 1.0.0',
          style: TextStyle(fontSize: 13, height: 1.55),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('ปิด'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favCount = context.watch<FavoritesProvider>().count;
    final cartCount = context.watch<CartProvider>().totalItemCount;

    return Scaffold(
      appBar: AppBar(title: const Text('บัญชีของฉัน')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // ส่วนหัวแสดงข้อความ "กรุณาเข้าสู่ระบบ"
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BrandLogo(boxSize: 36),
                const SizedBox(height: 20),
                const Text(
                  'กรุณาเข้าสู่ระบบ',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.black,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'เข้าสู่ระบบสมาชิก UNIQLO เพื่อตรวจสอบประวัติการสั่งซื้อ รับคูปองส่วนลด และซิงค์ข้อมูลข้ามอุปกรณ์',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.mutedGray,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => _showDemoAuthDialog(context, 'เข้าสู่ระบบ'),
                  child: const Text('เข้าสู่ระบบ'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => _showDemoAuthDialog(context, 'สมัครสมาชิก'),
                  child: const Text('สมัครสมาชิกใหม่'),
                ),
              ],
            ),
          ),

          const Divider(),

          // เมนูลัดที่ใช้งานได้จริง
          _AccountMenuItem(
            icon: Icons.favorite_border,
            title: 'รายการโปรดของฉัน',
            trailingText: '$favCount รายการ',
            onTap: () => context.go('/favorites'),
          ),
          const Divider(),
          _AccountMenuItem(
            icon: Icons.shopping_bag_outlined,
            title: 'ตะกร้าสินค้าของฉัน',
            trailingText: '$cartCount ชิ้น',
            onTap: () => context.go('/cart'),
          ),
          const Divider(),
          _AccountMenuItem(
            icon: Icons.receipt_long_outlined,
            title: 'ประวัติการสั่งซื้อ',
            onTap: () => _showDemoAuthDialog(context, 'ประวัติการสั่งซื้อ'),
          ),
          const Divider(),
          _AccountMenuItem(
            icon: Icons.confirmation_number_outlined,
            title: 'คูปองส่วนลดของฉัน',
            onTap: () => _showDemoAuthDialog(context, 'คูปองส่วนลด'),
          ),
          const Divider(),
          _AccountMenuItem(
            icon: Icons.info_outline,
            title: 'เกี่ยวกับแอป UNIQLO',
            onTap: () => _showAboutDialog(context),
          ),
          const Divider(),
        ],
      ),
    );
  }
}

class _AccountMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback onTap;

  const _AccountMenuItem({
    required this.icon,
    required this.title,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Icon(icon, color: AppTheme.black, size: 22),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(
              trailingText!,
              style: const TextStyle(fontSize: 12, color: AppTheme.mutedGray),
            ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 20, color: AppTheme.mutedGray),
        ],
      ),
      onTap: onTap,
    );
  }
}
