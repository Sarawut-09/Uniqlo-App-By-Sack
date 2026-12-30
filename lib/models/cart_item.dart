/// โมเดลสินค้า 1 รายการในตะกร้า (แยกตามรหัสสินค้า + สี + ไซส์)
class CartItem {
  final String productId;
  final String productName;
  final int price;
  final String colorName;
  final String colorHex;
  final String imagePath;
  final String size;
  final int quantity;

  const CartItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.colorName,
    required this.colorHex,
    required this.imagePath,
    required this.size,
    required this.quantity,
  });

  /// คีย์เฉพาะสำหรับแยกสินค้าชิ้นเดียวกันแต่คนละสีหรือคนละไซส์
  String get uniqueKey => '${productId}_${colorName}_$size';

  /// ราคารวมของรายการนี้ (ราคาต่อชิ้น x จำนวน)
  int get subtotal => price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      productName: productName,
      price: price,
      colorName: colorName,
      colorHex: colorHex,
      imagePath: imagePath,
      size: size,
      quantity: quantity ?? this.quantity,
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      price: (json['price'] as num).toInt(),
      colorName: json['colorName'] as String,
      colorHex: json['colorHex'] as String,
      imagePath: json['imagePath'] as String,
      size: json['size'] as String,
      quantity: (json['quantity'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'price': price,
      'colorName': colorName,
      'colorHex': colorHex,
      'imagePath': imagePath,
      'size': size,
      'quantity': quantity,
    };
  }
}
