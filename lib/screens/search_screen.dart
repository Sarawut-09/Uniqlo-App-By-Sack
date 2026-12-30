import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import '../widgets/status_views.dart';

/// หน้าค้นหาสินค้า (Search & Filter Screen)
/// แสดงตารางสินค้า 2 คอลัมน์ พร้อมกรองตามหมวดหมู่ ไซส์ สี ช่วงราคา และเรียงลำดับ
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // ดึงคำค้นหาเดิมจาก Provider หากมีการตั้งค่าไว้
    final query = context.read<ProductProvider>().searchQuery;
    _searchController.text = query;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// เปิดแผ่นตัวกรองด้านล่าง (กรองตามหมวด ไซส์ สี และช่วงราคา)
  void _openFilterSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (_) => const _FilterBottomSheet(),
    );
  }

  /// เปิดแผ่นเลือกการเรียงลำดับสินค้า
  void _openSortSheet(BuildContext context) {
    final provider = context.read<ProductProvider>();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Text(
                  'เรียงลำดับตาม',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              const Divider(),
              ...ProductSortOption.values.map((option) {
                final selected = provider.sortOption == option;
                return ListTile(
                  title: Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                      color: selected ? AppTheme.primaryRed : AppTheme.black,
                    ),
                  ),
                  trailing: selected
                      ? const Icon(Icons.check, color: AppTheme.primaryRed)
                      : null,
                  onTap: () {
                    provider.setSortOption(option);
                    Navigator.pop(sheetContext);
                  },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  /// นับจำนวนตัวกรองย่อยที่กำลังใช้งาน (ไซส์ สี ราคา)
  int _extraFilterCount(ProductProvider provider) {
    int count = 0;
    if (provider.selectedSize != null) count++;
    if (provider.selectedColor != null) count++;
    if (provider.priceRange != PriceRangeOption.all) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    // ซิงค์กล่องข้อความเมื่อมีการกดล้างตัวกรองจากจุดอื่น
    if (_searchController.text != provider.searchQuery) {
      _searchController.value = TextEditingValue(
        text: provider.searchQuery,
        selection: TextSelection.collapsed(offset: provider.searchQuery.length),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ค้นหาสินค้า'),
        actions: [
          if (provider.hasActiveFilters)
            TextButton(
              onPressed: () {
                _searchController.clear();
                provider.clearFilters();
              },
              child: const Text(
                'ล้างทั้งหมด',
                style: TextStyle(color: AppTheme.primaryRed, fontSize: 13),
              ),
            ),
        ],
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(ProductProvider provider) {
    if (provider.isLoading) {
      return const LoadingView(message: 'กำลังโหลดสินค้า...');
    }
    if (provider.errorMessage != null) {
      return ErrorStateView(
        message: provider.errorMessage!,
        onRetry: () => provider.loadProducts(),
      );
    }

    final results = provider.filteredProducts;
    final extraCount = _extraFilterCount(provider);

    return Column(
      children: [
        // ช่องพิมพ์คำค้นหา
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: TextField(
            controller: _searchController,
            onChanged: provider.setSearchQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'ค้นหาชื่อสินค้า เนื้อผ้า หรือหมวดหมู่...',
              prefixIcon: const Icon(Icons.search, color: AppTheme.mutedGray),
              suffixIcon: provider.searchQuery.isNotEmpty
                  ? IconButton(
                      tooltip: 'ล้างคำค้นหา',
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        provider.setSearchQuery('');
                      },
                    )
                  : null,
            ),
          ),
        ),

        // แถบเลือกหมวดหมู่แบบเลื่อนแนวนอน
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _CategoryPill(
                label: 'ทั้งหมด',
                selected: provider.selectedCategory == null,
                onTap: () => provider.setCategory(null),
              ),
              const SizedBox(width: 8),
              ...ProductProvider.categories.map(
                (cat) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _CategoryPill(
                    label: cat,
                    selected: provider.selectedCategory == cat,
                    onTap: () => provider.setCategory(cat),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // แถบปุ่มกรองขั้นสูง + เรียงลำดับ + จำนวนผลลัพธ์
        Container(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppTheme.borderGray),
              bottom: BorderSide(color: AppTheme.borderGray),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _openFilterSheet(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.tune, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          extraCount > 0 ? 'ตัวกรอง ($extraCount)' : 'ตัวกรอง',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: extraCount > 0
                                ? AppTheme.primaryRed
                                : AppTheme.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(width: 1, height: 24, color: AppTheme.borderGray),
              Expanded(
                child: InkWell(
                  onTap: () => _openSortSheet(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 11,
                      horizontal: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.swap_vert, size: 18),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            provider.sortOption.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // แสดงแท็กตัวกรองที่เลือกอยู่ (ถ้ามี) และจำนวนสินค้าที่พบ
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              Text(
                'พบ ${results.length} รายการ',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.mutedGray,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (provider.selectedSize != null)
                        _ActiveFilterTag(
                          label: 'ไซส์ ${provider.selectedSize}',
                          onRemove: () => provider.setSize(null),
                        ),
                      if (provider.selectedColor != null)
                        _ActiveFilterTag(
                          label: 'สี ${provider.selectedColor}',
                          onRemove: () => provider.setColor(null),
                        ),
                      if (provider.priceRange != PriceRangeOption.all)
                        _ActiveFilterTag(
                          label: provider.priceRange.label,
                          onRemove: () =>
                              provider.setPriceRange(PriceRangeOption.all),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ตารางสินค้า 2 คอลัมน์
        Expanded(
          child: results.isEmpty
              ? EmptyStateView(
                  icon: Icons.search_off,
                  title: 'ไม่พบสินค้าที่ตรงกับเงื่อนไข',
                  subtitle:
                      'ลองเปลี่ยนคำค้นหาหรือล้างตัวกรองเพื่อดูสินค้าทั้งหมด',
                  actionLabel: 'ล้างตัวกรอง',
                  onAction: () {
                    _searchController.clear();
                    provider.clearFilters();
                  },
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: results.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 18,
                    mainAxisExtent: 286,
                  ),
                  itemBuilder: (context, index) {
                    final product = results[index];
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

class _CategoryPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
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
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? AppTheme.white : AppTheme.black,
          ),
        ),
      ),
    );
  }
}

class _ActiveFilterTag extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _ActiveFilterTag({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGray,
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.black),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 13, color: AppTheme.darkGray),
          ),
        ],
      ),
    );
  }
}

/// แผ่นตัวกรองสินค้าแบบละเอียด (หมวดหมู่ ไซส์ สี ช่วงราคา)
class _FilterBottomSheet extends StatelessWidget {
  const _FilterBottomSheet();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final sizes = provider.availableSizes;
    final colors = provider.availableColors;

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        builder: (context, scrollController) {
          return Column(
            children: [
              // ส่วนหัวแผ่นตัวกรอง
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'ตัวกรองสินค้า',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(),
              // เนื้อหาตัวกรองทั้งหมด
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'หมวดหมู่',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _SelectBox(
                          label: 'ทั้งหมด',
                          selected: provider.selectedCategory == null,
                          onTap: () => provider.setCategory(null),
                        ),
                        ...ProductProvider.categories.map(
                          (c) => _SelectBox(
                            label: c,
                            selected: provider.selectedCategory == c,
                            onTap: () => provider.setCategory(c),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    const Text(
                      'ไซส์',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _SelectBox(
                          label: 'ทุกไซส์',
                          selected: provider.selectedSize == null,
                          onTap: () => provider.setSize(null),
                        ),
                        ...sizes.map(
                          (s) => _SelectBox(
                            label: s,
                            selected: provider.selectedSize == s,
                            onTap: () => provider.setSize(
                              provider.selectedSize == s ? null : s,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    const Text(
                      'สี',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _SelectBox(
                          label: 'ทุกสี',
                          selected: provider.selectedColor == null,
                          onTap: () => provider.setColor(null),
                        ),
                        ...colors.map(
                          (col) => _SelectBox(
                            label: col,
                            selected: provider.selectedColor == col,
                            onTap: () => provider.setColor(
                              provider.selectedColor == col ? null : col,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    const Text(
                      'ช่วงราคา',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: PriceRangeOption.values
                          .map(
                            (range) => _SelectBox(
                              label: range.label,
                              selected: provider.priceRange == range,
                              onTap: () => provider.setPriceRange(range),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
              const Divider(),
              // ปุ่มด้านล่าง: ล้างตัวกรอง และ ดูผลลัพธ์
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => provider.clearFilters(),
                        child: const Text('ล้างตัวกรอง'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'ดูผลลัพธ์ (${provider.filteredProducts.length})',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SelectBox extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SelectBox({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.black : AppTheme.white,
          border: Border.all(
            color: selected ? AppTheme.black : AppTheme.borderGray,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppTheme.white : AppTheme.black,
          ),
        ),
      ),
    );
  }
}
