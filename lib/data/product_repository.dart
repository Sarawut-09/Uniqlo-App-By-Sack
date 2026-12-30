import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/product.dart';

/// สัญญา (Interface) สำหรับดึงข้อมูลสินค้า
/// แยกเป็น Repository เพื่อให้ง่ายต่อการเปลี่ยนจาก JSON ในเครื่องไปเป็น REST API ในอนาคต
abstract class ProductRepository {
  Future<List<Product>> getAllProducts();
  Future<Product?> getProductById(String id);
}

/// ตัวอ่านข้อมูลสินค้าจากไฟล์ assets/data/products.json
class LocalProductRepository implements ProductRepository {
  final String assetPath;

  LocalProductRepository({this.assetPath = 'assets/data/products.json'});

  @override
  Future<List<Product>> getAllProducts() async {
    final jsonString = await rootBundle.loadString(assetPath);
    final decoded = json.decode(jsonString) as List<dynamic>;
    return decoded
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Product?> getProductById(String id) async {
    final all = await getAllProducts();
    for (final product in all) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }
}
