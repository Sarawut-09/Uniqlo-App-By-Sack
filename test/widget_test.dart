import 'package:flutter_test/flutter_test.dart';
import 'package:sackwear_shop/data/product_repository.dart';
import 'package:sackwear_shop/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('โหลดสินค้าจาก products.json ได้ครบ 20 ชิ้น และมีครบ 4 หมวด หมวดละ 5 ชิ้น', () async {
    final repo = LocalProductRepository();
    final products = await repo.getAllProducts();

    expect(products.length, 20);
    expect(products.where((p) => p.category == 'ผู้หญิง').length, 5);
    expect(products.where((p) => p.category == 'ผู้ชาย').length, 5);
    expect(products.where((p) => p.category == 'เด็ก').length, 5);
    expect(products.where((p) => p.category == 'เบบี้').length, 5);
  });

  test('formatBaht จัดรูปแบบราคาเงินบาทได้ถูกต้อง', () {
    expect(AppTheme.formatBaht(290), '฿290');
    expect(AppTheme.formatBaht(1290), '฿1,290');
    expect(AppTheme.formatBaht(12500), '฿12,500');
  });
}
