import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';

/// การ์ดสินค้าแบบตาราง (ใช้ในหน้าค้นหา 2 คอลัมน์ และแถบสินค้าแนะนำ)
class ProductGridCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductGridCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final isFav = favorites.isFavorite(product.id);

    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // รูปสินค้าขนาดใหญ่ สัดส่วน 4:5 พร้อมปุ่มหัวใจมุมขวาบน
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: AppTheme.surfaceGray,
                  child: Image.asset(
                    product.defaultImage,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: AppTheme.mutedGray,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: AppTheme.white.withValues(alpha: 0.9),
                    child: InkWell(
                      onTap: () => favorites.toggleFavorite(product.id),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          size: 18,
                          color: isFav ? AppTheme.primaryRed : AppTheme.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // จุดสีที่มีให้เลือก
          Row(
            children: [
              ...product.colors.take(4).map(
                    (c) => Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.only(right: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.parseHexColor(c.hex),
                        border: Border.all(color: AppTheme.borderGray, width: 1),
                      ),
                    ),
                  ),
              const Spacer(),
              Text(
                product.category,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.mutedGray,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // ชื่อสินค้า (จำกัด 2 บรรทัด กันข้อความล้นบนจอเล็ก)
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppTheme.black,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          // ราคาสินค้า
          Text(
            AppTheme.formatBaht(product.price),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.black,
            ),
          ),
        ],
      ),
    );
  }
}

/// การ์ดสินค้าแบบรายการแนวนอน (ใช้ใน ListView หน้าแรก เพื่อแสดงสินค้าครบ 20 ชิ้น)
class ProductListCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductListCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final isFav = favorites.isFavorite(product.id);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // รูปสินค้าขนาดใหญ่ด้านซ้าย
            Container(
              width: 100,
              height: 124,
              color: AppTheme.surfaceGray,
              child: Image.asset(
                product.defaultImage,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: AppTheme.mutedGray,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // รายละเอียดสินค้าด้านขวา
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.borderGray),
                        ),
                        child: Text(
                          product.category,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.darkGray,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => favorites.toggleFavorite(product.id),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            size: 20,
                            color: isFav ? AppTheme.primaryRed : AppTheme.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.black,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.material,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.mutedGray,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // จุดสีและราคา
                  Row(
                    children: [
                      ...product.colors.map(
                        (c) => Container(
                          width: 13,
                          height: 13,
                          margin: const EdgeInsets.only(right: 5),
                          decoration: BoxDecoration(
                            color: AppTheme.parseHexColor(c.hex),
                            border: Border.all(color: AppTheme.borderGray),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        AppTheme.formatBaht(product.price),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.black,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
