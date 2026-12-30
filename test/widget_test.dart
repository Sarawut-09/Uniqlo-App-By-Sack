import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sackwear_shop/data/product_repository.dart';
import 'package:sackwear_shop/providers/cart_provider.dart';
import 'package:sackwear_shop/providers/product_provider.dart';
import 'package:sackwear_shop/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('โหลดสินค้าจาก products.json ได้ครบ 20 ชิ้น 4 หมวด และรูปภาพมีครบทุกสี', () async {
    final repo = LocalProductRepository();
    final products = await repo.getAllProducts();

    expect(products.length, 20);
    expect(products.where((p) => p.category == 'ผู้หญิง').length, 5);
    expect(products.where((p) => p.category == 'ผู้ชาย').length, 5);
    expect(products.where((p) => p.category == 'เด็ก').length, 5);
    expect(products.where((p) => p.category == 'เบบี้').length, 5);

    for (final product in products) {
      expect(product.sizes, isNotEmpty);
      expect(product.colors, isNotEmpty);
      for (final color in product.colors) {
        expect(File(color.image).existsSync(), isTrue, reason: 'Missing ${color.image}');
      }
    }
  });

  test('ProductProvider กรองตามหมวดหมู่ ช่วงราคา และเรียงลำดับได้ถูกต้อง', () async {
    final provider = ProductProvider(LocalProductRepository());
    await provider.loadProducts();

    provider.setCategory('เบบี้');
    expect(provider.filteredProducts.length, 5);

    provider.setPriceRange(PriceRangeOption.under500);
    expect(provider.filteredProducts.every((p) => p.price < 500), isTrue);

    provider.setSortOption(ProductSortOption.priceLowToHigh);
    final prices = provider.filteredProducts.map((p) => p.price).toList();
    final sorted = [...prices]..sort();
    expect(prices, sorted);
  });

  test('CartProvider เพิ่ม ปรับจำนวน ลบ และคำนวณค่าจัดส่งได้ถูกต้อง', () async {
    SharedPreferences.setMockInitialValues({});
    final products = await LocalProductRepository().getAllProducts();
    final cart = CartProvider();
    await cart.loadCart();

    final item = products.first; // ฿390
    await cart.addToCart(product: item, color: item.colors.first, size: item.sizes.first);
    expect(cart.totalItemCount, 1);
    expect(cart.subtotalPrice, item.price);
    expect(cart.shippingFee, 100); // ยังไม่ครบ 1,500 บาท

    final key = cart.items.first.uniqueKey;
    await cart.updateQuantity(key, 4); // 390 * 4 = 1,560 บาท (ส่งฟรี)
    expect(cart.totalItemCount, 4);
    expect(cart.shippingFee, 0);
    expect(cart.totalPrice, item.price * 4);

    await cart.removeItem(key);
    expect(cart.isEmpty, isTrue);
  });

  test('formatBaht จัดรูปแบบราคาเงินบาทได้ถูกต้อง', () {
    expect(AppTheme.formatBaht(290), '฿290');
    expect(AppTheme.formatBaht(1290), '฿1,290');
    expect(AppTheme.formatBaht(12500), '฿12,500');
  });
}
