import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

/// Provider จัดการตะกร้าสินค้า และบันทึกข้อมูลลงเครื่องด้วย SharedPreferences
class CartProvider extends ChangeNotifier {
  static const String _storageKey = 'sackwear_cart_items';

  /// ยอดขั้นต่ำสำหรับส่งฟรี (บาท)
  static const int freeShippingThreshold = 1500;
  static const int standardShippingFee = 100;

  final List<CartItem> _items = [];
  bool _isLoaded = false;

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isLoaded => _isLoaded;
  bool get isEmpty => _items.isEmpty;

  /// จำนวนชิ้นรวมทั้งหมดในตะกร้า (แสดงบน Badge ของเมนูล่าง)
  int get totalItemCount =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  /// ยอดรวมราคาสินค้าก่อนค่าจัดส่ง
  int get subtotalPrice =>
      _items.fold(0, (sum, item) => sum + item.subtotal);

  /// ค่าจัดส่ง (ฟรีเมื่อซื้อครบ 1,500 บาท)
  int get shippingFee {
    if (_items.isEmpty) return 0;
    return subtotalPrice >= freeShippingThreshold ? 0 : standardShippingFee;
  }

  /// ยอดชำระสุทธิ
  int get totalPrice => subtotalPrice + shippingFee;

  /// โหลดข้อมูลตะกร้าที่บันทึกไว้เมื่อเปิดแอป
  Future<void> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = json.decode(raw) as List<dynamic>;
        _items
          ..clear()
          ..addAll(
            decoded.map((e) => CartItem.fromJson(e as Map<String, dynamic>)),
          );
      }
    } catch (_) {
      // หากอ่านข้อมูลเดิมไม่ได้ ให้เริ่มตะกร้าว่างโดยไม่ให้แอปแครช
      _items.clear();
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  /// เพิ่มสินค้าลงตะกร้า (หากมีสินค้า+สี+ไซส์เดียวกันอยู่แล้ว จะบวกจำนวนเพิ่ม)
  Future<void> addToCart({
    required Product product,
    required ProductColor color,
    required String size,
    int quantity = 1,
  }) async {
    final key = '${product.id}_${color.name}_$size';
    final index = _items.indexWhere((item) => item.uniqueKey == key);

    if (index >= 0) {
      final existing = _items[index];
      _items[index] = existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      _items.add(
        CartItem(
          productId: product.id,
          productName: product.name,
          price: product.price,
          colorName: color.name,
          colorHex: color.hex,
          imagePath: color.image,
          size: size,
          quantity: quantity,
        ),
      );
    }
    notifyListeners();
    await _saveCart();
  }

  /// ปรับจำนวนสินค้าในตะกร้า (ถ้าลดจนเหลือ 0 จะลบออก)
  Future<void> updateQuantity(String uniqueKey, int newQuantity) async {
    final index = _items.indexWhere((item) => item.uniqueKey == uniqueKey);
    if (index < 0) return;

    if (newQuantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index] = _items[index].copyWith(quantity: newQuantity);
    }
    notifyListeners();
    await _saveCart();
  }

  /// ลบสินค้า 1 รายการออกจากตะกร้า
  Future<void> removeItem(String uniqueKey) async {
    _items.removeWhere((item) => item.uniqueKey == uniqueKey);
    notifyListeners();
    await _saveCart();
  }

  /// ล้างตะกร้าทั้งหมด (ใช้หลังยืนยันการชำระเงินจำลอง)
  Future<void> clearCart() async {
    _items.clear();
    notifyListeners();
    await _saveCart();
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(_items.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
