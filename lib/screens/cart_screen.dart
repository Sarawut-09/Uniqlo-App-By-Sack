import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_views.dart';

/// หน้าตะกร้าสินค้า (Cart Screen)
/// ปรับจำนวน เพิ่ม/ลด ลบรายการ ดูสรุปยอดรวม และไปหน้าชำระเงินจำลอง
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  /// กล่องยืนยันก่อนล้างสินค้าทั้งหมดในตะกร้า
  Future<void> _confirmClearCart(BuildContext context, CartProvider cart) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text(
          'ล้างตะกร้าสินค้า',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: const Text('คุณต้องการลบสินค้าทั้งหมดออกจากตะกร้าใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'ลบทั้งหมด',
              style: TextStyle(color: AppTheme.primaryRed),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cart.clearCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          cart.totalItemCount > 0
              ? 'ตะกร้าสินค้า (${cart.totalItemCount})'
              : 'ตะกร้าสินค้า',
        ),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () => _confirmClearCart(context, cart),
              child: const Text(
                'ล้างตะกร้า',
                style: TextStyle(color: AppTheme.mutedGray, fontSize: 13),
              ),
            ),
        ],
      ),
      body: _buildBody(context, cart),
      bottomNavigationBar: cart.isLoaded && !cart.isEmpty
          ? _buildCheckoutBar(context, cart)
          : null,
    );
  }

  Widget _buildBody(BuildContext context, CartProvider cart) {
    if (!cart.isLoaded) {
      return const LoadingView(message: 'กำลังโหลดตะกร้าสินค้า...');
    }

    if (cart.isEmpty) {
      return EmptyStateView(
        icon: Icons.shopping_bag_outlined,
        title: 'ตะกร้าสินค้าของคุณยังว่างอยู่',
        subtitle: 'เลือกชมเสื้อผ้า LifeWear แล้วเพิ่มรายการที่ถูกใจลงตะกร้าได้เลย',
        actionLabel: 'เลือกซื้อสินค้า',
        onAction: () => context.go('/search'),
      );
    }

    final remainingForFreeShipping =
        CartProvider.freeShippingThreshold - cart.subtotalPrice;

    return Column(
      children: [
        // แถบแจ้งสิทธิ์จัดส่งฟรี
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: AppTheme.surfaceGray,
          child: Row(
            children: [
              Icon(
                remainingForFreeShipping <= 0
                    ? Icons.local_shipping
                    : Icons.local_shipping_outlined,
                size: 18,
                color: remainingForFreeShipping <= 0
                    ? AppTheme.primaryRed
                    : AppTheme.black,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  remainingForFreeShipping <= 0
                      ? 'คุณได้รับสิทธิ์จัดส่งฟรีแล้ว!'
                      : 'ซื้อเพิ่มอีก ${AppTheme.formatBaht(remainingForFreeShipping)} เพื่อรับสิทธิ์จัดส่งฟรี',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(),

        // รายการสินค้าในตะกร้า
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: cart.items.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final item = cart.items[index];
              return _CartItemTile(
                item: item,
                onTapProduct: () => context.push('/product/${item.productId}'),
                onDecrease: () =>
                    cart.updateQuantity(item.uniqueKey, item.quantity - 1),
                onIncrease: () =>
                    cart.updateQuantity(item.uniqueKey, item.quantity + 1),
                onRemove: () {
                  cart.removeItem(item.uniqueKey);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('ลบ "${item.productName}" ออกจากตะกร้าแล้ว'),
                      ),
                    );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCheckoutBar(BuildContext context, CartProvider cart) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.white,
        border: Border(top: BorderSide(color: AppTheme.borderGray)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SummaryRow(
              label: 'ยอดรวมสินค้า (${cart.totalItemCount} ชิ้น)',
              value: AppTheme.formatBaht(cart.subtotalPrice),
            ),
            const SizedBox(height: 6),
            _SummaryRow(
              label: 'ค่าจัดส่ง',
              value: cart.shippingFee == 0
                  ? 'ฟรี'
                  : AppTheme.formatBaht(cart.shippingFee),
              valueColor:
                  cart.shippingFee == 0 ? AppTheme.primaryRed : AppTheme.black,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(),
            ),
            _SummaryRow(
              label: 'ยอดชำระสุทธิ',
              value: AppTheme.formatBaht(cart.totalPrice),
              isTotal: true,
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: AppTheme.white,
              ),
              onPressed: () => context.push('/checkout'),
              child: const Text('ดำเนินการชำระเงิน'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onTapProduct;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onRemove;

  const _CartItemTile({
    required this.item,
    required this.onTapProduct,
    required this.onDecrease,
    required this.onIncrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // รูปสินค้าตามสีที่เลือก
          GestureDetector(
            onTap: onTapProduct,
            child: Container(
              width: 88,
              height: 110,
              color: AppTheme.surfaceGray,
              child: Image.asset(
                item.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: AppTheme.mutedGray,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // ข้อมูลสินค้า + ปุ่มเพิ่มลดจำนวน
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: onTapProduct,
                        child: Text(
                          item.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'ลบรายการนี้',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: AppTheme.mutedGray,
                      ),
                      onPressed: onRemove,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // แสดงสีและไซส์ที่เลือก
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppTheme.parseHexColor(item.colorHex),
                        border: Border.all(color: AppTheme.borderGray),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'สี ${item.colorName}  |  ไซส์ ${item.size}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedGray,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // แถวปุ่มปรับจำนวน และราคารวมต่อรายการ
                Row(
                  children: [
                    _QuantityStepper(
                      quantity: item.quantity,
                      onDecrease: onDecrease,
                      onIncrease: onIncrease,
                    ),
                    const Spacer(),
                    Text(
                      AppTheme.formatBaht(item.subtotal),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ปุ่มเพิ่ม-ลดจำนวนสินค้าแบบเหลี่ยม
class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _QuantityStepper({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onDecrease,
            child: const SizedBox(
              width: 32,
              height: 32,
              child: Icon(Icons.remove, size: 16),
            ),
          ),
          Container(
            width: 34,
            height: 32,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              border: Border.symmetric(
                vertical: BorderSide(color: AppTheme.borderGray),
              ),
            ),
            child: Text(
              '$quantity',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          InkWell(
            onTap: onIncrease,
            child: const SizedBox(
              width: 32,
              height: 32,
              child: Icon(Icons.add, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 15 : 13,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
              color: isTotal ? AppTheme.black : AppTheme.darkGray,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
            color: valueColor ?? AppTheme.black,
          ),
        ),
      ],
    );
  }
}
