import 'package:flutter/foundation.dart';
import '../data/product_repository.dart';
import '../models/product.dart';

/// ตัวเลือกการเรียงลำดับสินค้าในหน้าค้นหา
enum ProductSortOption {
  recommended('แนะนำ'),
  priceLowToHigh('ราคา: ต่ำ - สูง'),
  priceHighToLow('ราคา: สูง - ต่ำ'),
  nameAZ('ชื่อสินค้า: ก - ฮ');

  final String label;
  const ProductSortOption(this.label);
}

/// ตัวเลือกช่วงราคาสำหรับกรองสินค้า
enum PriceRangeOption {
  all('ทุกช่วงราคา'),
  under500('ต่ำกว่า ฿500'),
  between500And1000('฿500 - ฿1,000'),
  over1000('มากกว่า ฿1,000');

  final String label;
  const PriceRangeOption(this.label);
}

/// Provider จัดการรายการสินค้าทั้งหมด สถานะการโหลด และตัวกรองในหน้าค้นหา
class ProductProvider extends ChangeNotifier {
  final ProductRepository _repository;

  ProductProvider(this._repository);

  static const List<String> categories = ['ผู้หญิง', 'ผู้ชาย', 'เด็ก', 'เบบี้'];

  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  // ค่าตัวกรองสำหรับหน้าค้นหา
  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedSize;
  String? _selectedColor;
  PriceRangeOption _priceRange = PriceRangeOption.all;
  ProductSortOption _sortOption = ProductSortOption.recommended;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get selectedSize => _selectedSize;
  String? get selectedColor => _selectedColor;
  PriceRangeOption get priceRange => _priceRange;
  ProductSortOption get sortOption => _sortOption;

  /// สินค้าแนะนำสำหรับแสดงในหน้าแรก
  List<Product> get featuredProducts =>
      _products.where((p) => p.isFeatured).toList();

  /// รวมรายการไซส์ที่มีทั้งหมดในสินค้า (ใช้แสดงตัวเลือกกรอง)
  List<String> get availableSizes {
    final set = <String>{};
    for (final p in _products) {
      set.addAll(p.sizes);
    }
    return set.toList();
  }

  /// รวมรายการชื่อสีที่มีทั้งหมดในสินค้า (ใช้แสดงตัวเลือกกรอง)
  List<String> get availableColors {
    final set = <String>{};
    for (final p in _products) {
      for (final c in p.colors) {
        set.add(c.name);
      }
    }
    return set.toList();
  }

  /// ตรวจสอบว่ามีการตั้งค่าตัวกรองใดๆ อยู่หรือไม่
  bool get hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedCategory != null ||
      _selectedSize != null ||
      _selectedColor != null ||
      _priceRange != PriceRangeOption.all;

  /// โหลดสินค้าทั้งหมดจาก Repository
  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _repository.getAllProducts();
    } catch (e) {
      _errorMessage = 'ไม่สามารถโหลดข้อมูลสินค้าได้ กรุณาลองใหม่อีกครั้ง';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ค้นหาสินค้าด้วยรหัสสินค้า (เช่น "W001")
  Product? findById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  /// รายการสินค้าหลังผ่านการค้นหา กรอง และเรียงลำดับ
  List<Product> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();

    final list = _products.where((product) {
      // กรองตามคำค้นหา (ชื่อสินค้า คำอธิบาย เนื้อผ้า หรือหมวด)
      if (query.isNotEmpty) {
        final match = product.name.toLowerCase().contains(query) ||
            product.description.toLowerCase().contains(query) ||
            product.material.toLowerCase().contains(query) ||
            product.category.toLowerCase().contains(query);
        if (!match) return false;
      }

      // กรองตามหมวดหมู่
      if (_selectedCategory != null && product.category != _selectedCategory) {
        return false;
      }

      // กรองตามไซส์
      if (_selectedSize != null && !product.sizes.contains(_selectedSize)) {
        return false;
      }

      // กรองตามสี
      if (_selectedColor != null &&
          !product.colors.any((c) => c.name == _selectedColor)) {
        return false;
      }

      // กรองตามช่วงราคา
      switch (_priceRange) {
        case PriceRangeOption.all:
          break;
        case PriceRangeOption.under500:
          if (product.price >= 500) return false;
          break;
        case PriceRangeOption.between500And1000:
          if (product.price < 500 || product.price > 1000) return false;
          break;
        case PriceRangeOption.over1000:
          if (product.price <= 1000) return false;
          break;
      }

      return true;
    }).toList();

    // เรียงลำดับผลลัพธ์
    switch (_sortOption) {
      case ProductSortOption.recommended:
        list.sort((a, b) {
          if (a.isFeatured == b.isFeatured) return a.id.compareTo(b.id);
          return a.isFeatured ? -1 : 1;
        });
        break;
      case ProductSortOption.priceLowToHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.priceHighToLow:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSortOption.nameAZ:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return list;
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSize(String? size) {
    _selectedSize = size;
    notifyListeners();
  }

  void setColor(String? color) {
    _selectedColor = color;
    notifyListeners();
  }

  void setPriceRange(PriceRangeOption range) {
    _priceRange = range;
    notifyListeners();
  }

  void setSortOption(ProductSortOption sort) {
    _sortOption = sort;
    notifyListeners();
  }

  /// ล้างตัวกรองทั้งหมดกลับเป็นค่าเริ่มต้น
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedSize = null;
    _selectedColor = null;
    _priceRange = PriceRangeOption.all;
    _sortOption = ProductSortOption.recommended;
    notifyListeners();
  }
}
