import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../providers/product_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import '../widgets/status_views.dart';

/// หน้ารายการโปรด (Favorites Screen)
/// แสดงสินค้าที่ผู้ใช้กดหัวใจไว้ และบันทึกลงเครื่องด้วย SharedPreferences
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final favoritesProvider = context.watch<FavoritesProvider>();

    final favoriteProducts = productProvider.products
        .where((p) => favoritesProvider.isFavorite(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          favoriteProducts.isNotEmpty
              ? 'รายการโปรด (${favoriteProducts.length})'
              : 'รายการโปรด',
        ),
      ),
      body: _buildBody(
        context: context,
        productProvider: productProvider,
        favoritesProvider: favoritesProvider,
        favoriteProducts: favoriteProducts,
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required ProductProvider productProvider,
    required FavoritesProvider favoritesProvider,
    required List<Product> favoriteProducts,
  }) {
    if (productProvider.isLoading || !favoritesProvider.isLoaded) {
      return const LoadingView(message: 'กำลังโหลดรายการโปรด...');
    }
    if (productProvider.errorMessage != null) {
      return ErrorStateView(
        message: productProvider.errorMessage!,
        onRetry: () => productProvider.loadProducts(),
      );
    }
    if (favoriteProducts.isEmpty) {
      return EmptyStateView(
        icon: Icons.favorite_border,
        title: 'ยังไม่มีสินค้าในรายการโปรด',
        subtitle:
            'กดไอคอนรูปหัวใจบนสินค้าที่คุณสนใจ เพื่อเก็บไว้ดูภายหลังได้อย่างสะดวก',
        actionLabel: 'เลือกชมสินค้า',
        onAction: () => context.go('/'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            'บันทึกไว้ทั้งหมด ${favoriteProducts.length} รายการ',
            style: const TextStyle(fontSize: 12, color: AppTheme.mutedGray),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            itemCount: favoriteProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 18,
              mainAxisExtent: 286,
            ),
            itemBuilder: (context, index) {
              final product = favoriteProducts[index];
              return ProductGridCard(
                product: product,
                onTap: () => context.push('/product/${product.id}'),
              );
            },
          ),
        ),
      ],
    );
  }
}
