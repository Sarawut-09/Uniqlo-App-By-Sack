import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';
import '../widgets/product_card.dart';
import '../widgets/status_views.dart';

/// หน้าแรก (Home Screen)
/// แสดงแบนเนอร์เลื่อนได้ หมวดหมู่สินค้า สินค้าแนะนำ และรายการสินค้าแบบ ListView ครบ 20 ชิ้น
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController = PageController();
  int _currentBanner = 0;
  String? _homeListCategory; // null = แสดงทั้งหมด 20 ชิ้น

  static const List<Map<String, String>> _banners = [
    {
      'image': 'assets/images/banner_1.jpg',
      'label': 'UNIQLO LifeWear Collection 2026',
      'category': 'ผู้หญิง',
    },
    {
      'image': 'assets/images/banner_2.jpg',
      'label': 'AIRism เย็นสบาย ระบายอากาศดีเยี่ยม',
      'category': 'ผู้ชาย',
    },
    {
      'image': 'assets/images/banner_3.jpg',
      'label': 'เสื้อผ้าเด็กและเบบี้ ผ้าฝ้ายสัมผัสนุ่ม',
      'category': 'เด็ก',
    },
  ];

  static const List<Map<String, dynamic>> _categoryItems = [
    {'name': 'ผู้หญิง', 'subtitle': 'WOMEN', 'icon': Icons.checkroom},
    {'name': 'ผู้ชาย', 'subtitle': 'MEN', 'icon': Icons.dry_cleaning},
    {'name': 'เด็ก', 'subtitle': 'KIDS', 'icon': Icons.child_care},
    {'name': 'เบบี้', 'subtitle': 'BABY', 'icon': Icons.stroller},
  ];

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  /// ไปหน้าค้นหาพร้อมตั้งค่าหมวดหมู่ที่เลือกทันที
  void _openCategoryInSearch(String category) {
    final provider = context.read<ProductProvider>();
    provider.clearFilters();
    provider.setCategory(category);
    context.go('/search');
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const BrandLogo(),
        actions: [
          IconButton(
            tooltip: 'ค้นหาสินค้า',
            icon: const Icon(Icons.search),
            onPressed: () => context.go('/search'),
          ),
        ],
      ),
      body: _buildBody(productProvider),
    );
  }

  Widget _buildBody(ProductProvider provider) {
    if (provider.isLoading) {
      return const LoadingView(message: 'กำลังโหลดรายการสินค้า...');
    }
    if (provider.errorMessage != null) {
      return ErrorStateView(
        message: provider.errorMessage!,
        onRetry: () => provider.loadProducts(),
      );
    }
    if (provider.products.isEmpty) {
      return EmptyStateView(
        icon: Icons.inventory_2_outlined,
        title: 'ยังไม่มีสินค้าในระบบ',
        subtitle: 'กรุณาตรวจสอบไฟล์ข้อมูลสินค้าแล้วลองโหลดใหม่อีกครั้ง',
        actionLabel: 'โหลดข้อมูลใหม่',
        onAction: () => provider.loadProducts(),
      );
    }

    final featured = provider.featuredProducts;
    final listItems = _homeListCategory == null
        ? provider.products
        : provider.products
            .where((p) => p.category == _homeListCategory)
            .toList();

    return RefreshIndicator(
      color: AppTheme.black,
      onRefresh: () => provider.loadProducts(),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // 1. แบนเนอร์เลื่อนได้ (Banner Carousel)
          _buildBannerSection(),
          const SizedBox(height: 24),

          // 2. หมวดหมู่สินค้า: ผู้หญิง / ผู้ชาย / เด็ก / เบบี้
          _buildCategorySection(),
          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 24),

          // 3. สินค้าแนะนำ (Recommended)
          _buildSectionHeader(
            title: 'สินค้าแนะนำ',
            actionText: 'ดูทั้งหมด',
            onAction: () {
              provider.clearFilters();
              context.go('/search');
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 270,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: featured.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final product = featured[index];
                return SizedBox(
                  width: 158,
                  child: ProductGridCard(
                    product: product,
                    onTap: () => context.push('/product/${product.id}'),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 24),

          // 4. รายการสินค้าแบบ ListView ครบ 20 ชิ้น (พร้อมแถบเลือกหมวดย่อย)
          _buildSectionHeader(
            title: 'รายการสินค้า (${listItems.length} ชิ้น)',
            actionText: 'กรองขั้นสูง',
            onAction: () => context.go('/search'),
          ),
          const SizedBox(height: 12),
          _buildQuickCategoryTabs(),
          const SizedBox(height: 8),
          const Divider(),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: listItems.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final product = listItems[index];
              return ProductListCard(
                product: product,
                onTap: () => context.push('/product/${product.id}'),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBannerSection() {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: PageView.builder(
            controller: _bannerController,
            itemCount: _banners.length,
            onPageChanged: (index) {
              setState(() => _currentBanner = index);
            },
            itemBuilder: (context, index) {
              final banner = _banners[index];
              return GestureDetector(
                onTap: () => _openCategoryInSearch(banner['category']!),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      banner['image']!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppTheme.surfaceGray,
                        alignment: Alignment.center,
                        child: Text(banner['label']!),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 12,
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          color: AppTheme.black.withValues(alpha: 0.78),
                          child: Text(
                            banner['label']!,
                            style: const TextStyle(
                              color: AppTheme.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        // จุดบอกตำแหน่งแบนเนอร์
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (index) {
            final isActive = index == _currentBanner;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isActive ? 22 : 7,
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              color: isActive ? AppTheme.primaryRed : AppTheme.borderGray,
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCategorySection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'เลือกซื้อตามหมวดหมู่',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppTheme.black,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _categoryItems.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 74,
            ),
            itemBuilder: (context, index) {
              final item = _categoryItems[index];
              return InkWell(
                onTap: () => _openCategoryInSearch(item['name'] as String),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceGray,
                    border: Border.all(color: AppTheme.borderGray),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        color: AppTheme.black,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.black,
                              ),
                            ),
                            Text(
                              item['subtitle'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.mutedGray,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: AppTheme.mutedGray,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickCategoryTabs() {
    final options = <String?>[null, ...ProductProvider.categories];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = options[index];
          final selected = _homeListCategory == cat;
          return InkWell(
            onTap: () => setState(() => _homeListCategory = cat),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppTheme.black : AppTheme.white,
                border: Border.all(
                  color: selected ? AppTheme.black : AppTheme.borderGray,
                ),
              ),
              child: Text(
                cat ?? 'ทั้งหมด',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppTheme.white : AppTheme.black,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String actionText,
    required VoidCallback onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.black,
              ),
            ),
          ),
          TextButton(
            onPressed: onAction,
            child: Text(
              actionText,
              style: const TextStyle(
                color: AppTheme.primaryRed,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
