/// ตัวเลือกสีของสินค้าแต่ละชิ้น (ชื่อสี, รหัสสี HEX, พาธรูปภาพ)
class ProductColor {
  final String name;
  final String hex;
  final String image;

  const ProductColor({
    required this.name,
    required this.hex,
    required this.image,
  });

  factory ProductColor.fromJson(Map<String, dynamic> json) {
    return ProductColor(
      name: json['name'] as String,
      hex: json['hex'] as String,
      image: json['image'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'hex': hex,
      'image': image,
    };
  }
}

/// โมเดลข้อมูลสินค้า 1 ชิ้น ตามโครงสร้างไฟล์ assets/data/products.json
class Product {
  final String id;
  final String name;
  final String category; // ผู้หญิง / ผู้ชาย / เด็ก / เบบี้
  final int price; // ราคาเป็นบาท
  final String description;
  final String material;
  final List<String> sizes;
  final List<ProductColor> colors;
  final bool isFeatured;
  final bool isPlaceholder;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.material,
    required this.sizes,
    required this.colors,
    this.isFeatured = false,
    this.isPlaceholder = true,
  });

  /// รูปภาพหลักของสินค้า (ใช้รูปของสีแรกเป็นค่าเริ่มต้น)
  String get defaultImage => colors.isNotEmpty ? colors.first.image : '';

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawColors = json['colors'] as List<dynamic>? ?? [];
    final rawSizes = json['sizes'] as List<dynamic>? ?? [];

    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toInt(),
      description: json['description'] as String,
      material: json['material'] as String,
      sizes: rawSizes.map((e) => e.toString()).toList(),
      colors: rawColors
          .map((e) => ProductColor.fromJson(e as Map<String, dynamic>))
          .toList(),
      isFeatured: json['isFeatured'] as bool? ?? false,
      isPlaceholder: json['isPlaceholder'] as bool? ?? true,
    );
  }
}
