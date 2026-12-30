import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/product_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_views.dart';

/// หน้ารายละเอียดสินค้า (Product Detail Screen)
/// รูปสินค้าจะเปลี่ยนตามสีที่เลือก เลือกสี/ไซส์ ดูราคา เนื้อผ้า และกดเพิ่มลงตะกร้าได้
class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedColorIndex = 0;
  String? _selectedSize;

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final favoritesProvider = context.watch<FavoritesProvider>();
    final cartProvider = context.watch<CartProvider>();

    if (productProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('รายละเอียดสินค้า')),
        body: const LoadingView(),
      );
    }

    final product = productProvider.findById(widget.productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('รายละเอียดสินค้า')),
        body: EmptyStateView(
          icon: Icons.inventory_2_outlined,
          title: 'ไม่พบข้อมูลสินค้านี้',
          subtitle: 'สินค้าอาจถูกลบหรือรหัสสินค้าไม่ถูกต้อง',
          actionLabel: 'กลับหน้าแรก',
          onAction: () => context.go('/'),
        ),
      );
    }

    // กำหนดไซส์เริ่มต้นหากยังไม่ได้เลือก
    final currentSize = _selectedSize ??
        (product.sizes.isNotEmpty ? product.sizes.first : 'FREE');
    final safeColorIndex =
        _selectedColorIndex < product.colors.length ? _selectedColorIndex : 0;
    final currentColor = product.colors[safeColorIndex];
    final isFav = favoritesProvider.isFavorite(product.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          product.category,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: isFav ? 'นำออกจากรายการโปรด' : 'เพิ่มในรายการโปรด',
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? AppTheme.primaryRed : AppTheme.black,
            ),
            onPressed: () => favoritesProvider.toggleFavorite(product.id),
          ),
          IconButton(
            tooltip: 'ไปที่ตะกร้า',
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_bag_outlined),
                if (cartProvider.totalItemCount > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      color: AppTheme.primaryRed,
                      child: Text(
                        '${cartProvider.totalItemCount}',
                        style: const TextStyle(
                          color: AppTheme.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => context.go('/cart'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. รูปสินค้าขนาดใหญ่ เปลี่ยนทันทีเมื่อสลับสี
            AspectRatio(
              aspectRatio: 4 / 5,
              child: Container(
                width: double.infinity,
                color: AppTheme.surfaceGray,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Image.asset(
                    currentColor.image,
                    key: ValueKey(currentColor.image),
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 48,
                        color: AppTheme.mutedGray,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // รหัสสินค้า + หมวดหมู่
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.borderGray),
                        ),
                        child: Text(
                          product.category,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkGray,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'รหัสสินค้า ${product.id}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedGray,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // ชื่อสินค้า
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ราคาสินค้า
                  Text(
                    AppTheme.formatBaht(product.price),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.black,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Divider(),
                  const SizedBox(height: 18),

                  // 2. เลือกสี (Color Swatches)
                  Text(
                    'สี: ${currentColor.name}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: List.generate(product.colors.length, (index) {
                      final color = product.colors[index];
                      final isSelected = index == safeColorIndex;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedColorIndex = index),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.black
                                  : Colors.transparent,
                              width: 1.8,
                            ),
                          ),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppTheme.parseHexColor(color.hex),
                              border: Border.all(
                                color: AppTheme.borderGray,
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 22),

                  // 3. เลือกไซส์ (Size Selector)
                  Text(
                    'ไซส์: $currentSize',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: product.sizes.map((size) {
                      final selected = size == currentSize;
                      return InkWell(
                        onTap: () => setState(() => _selectedSize = size),
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 52,
                            minHeight: 42,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected ? AppTheme.black : AppTheme.white,
                            border: Border.all(
                              color: selected
                                  ? AppTheme.black
                                  : AppTheme.borderGray,
                            ),
                          ),
                          child: Text(
                            size,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color:
                                  selected ? AppTheme.white : AppTheme.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 26),
                  const Divider(),
                  const SizedBox(height: 18),

                  // 4. คำอธิบายสินค้า
                  const Text(
                    'รายละเอียดสินค้า',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.darkGray,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 5. เนื้อผ้าและวัสดุ
                  const Text(
                    'เนื้อผ้าและการดูแลรักษา',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    color: AppTheme.surfaceGray,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'วัสดุ: ${product.material}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.black,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'คำแนะนำการซัก: ซักเครื่องด้วยน้ำเย็น ปั่นรอบต่ำ ห้ามใช้น้ำยาฟอกขาว',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.mutedGray,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (product.isPlaceholder) ...[
                    const SizedBox(height: 16),
                    const Text(
                      '* ข้อมูลและภาพสินค้านี้เป็นข้อมูลสมมติ (Placeholder) จัดทำขึ้นเพื่อประกอบการเรียนการสอน',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.mutedGray,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      // แถบปุ่มเพิ่มลงตะกร้าด้านล่างแบบติดขอบจอ
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.white,
          border: Border(top: BorderSide(color: AppTheme.borderGray)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              // ปุ่มหัวใจสี่เหลี่ยมด้านซ้าย
              SizedBox(
                width: 48,
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                    side: const BorderSide(color: AppTheme.borderGray),
                  ),
                  onPressed: () => favoritesProvider.toggleFavorite(product.id),
                  child: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? AppTheme.primaryRed : AppTheme.black,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // ปุ่มเพิ่มลงตะกร้าสีแดงเด่นสไตล์ Uniqlo
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryRed,
                    foregroundColor: AppTheme.white,
                  ),
                  onPressed: () => _handleAddToCart(
                    context: context,
                    product: product,
                    color: currentColor,
                    size: currentSize,
                  ),
                  child: const Text('เพิ่มลงตะกร้า'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleAddToCart({
    required BuildContext context,
    required Product product,
    required ProductColor color,
    required String size,
  }) async {
    await context.read<CartProvider>().addToCart(
          product: product,
          color: color,
          size: size,
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'เพิ่ม "${product.name}" (สี${color.name} / ไซส์ $size) ลงตะกร้าแล้ว',
          ),
          action: SnackBarAction(
            label: 'ดูตะกร้า',
            textColor: AppTheme.white,
            onPressed: () => context.go('/cart'),
          ),
        ),
      );
  }
}
