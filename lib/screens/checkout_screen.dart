import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_views.dart';

/// หน้าชำระเงินแบบจำลอง (Mock Checkout Screen)
/// ไม่มีการตัดเงินจริง ใช้สำหรับจำลองขั้นตอนสั่งซื้อครบวงจรในการบ้าน
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  String _selectedPaymentMethod = 'promptpay';
  bool _isSubmitting = false;

  static const List<Map<String, String>> _paymentMethods = [
    {
      'id': 'promptpay',
      'title': 'พร้อมเพย์ QR',
      'subtitle': 'สแกน QR Code ผ่านแอปธนาคารได้ทุกธนาคาร',
    },
    {
      'id': 'card',
      'title': 'บัตรเครดิต / เดบิต',
      'subtitle': 'รองรับ Visa, Mastercard และ JCB',
    },
    {
      'id': 'cod',
      'title': 'เก็บเงินปลายทาง',
      'subtitle': 'ชำระเงินเมื่อได้รับสินค้าที่บ้าน',
    },
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder(CartProvider cart) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    // หน่วงเวลาสั้นๆ เพื่อแสดงสถานะกำลังประมวลผลจำลอง
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final paidTotal = cart.totalPrice;
    final itemCount = cart.totalItemCount;
    final recipient = _nameController.text.trim();
    final orderNumber =
        'UQ-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    await cart.clearCart();
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    // แสดงหน้าต่างยืนยันคำสั่งซื้อสำเร็จ
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: AppTheme.primaryRed,
              size: 56,
            ),
            const SizedBox(height: 14),
            const Text(
              'สั่งซื้อสำเร็จ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'หมายเลขคำสั่งซื้อ: $orderNumber',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.darkGray,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'ผู้รับ: $recipient\nจำนวน $itemCount ชิ้น • ยอดรวม ${AppTheme.formatBaht(paidTotal)}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.mutedGray,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'ขอบคุณที่เลือกช้อปกับ UNIQLO ทางร้านกำลังเตรียมจัดส่งสินค้าให้คุณ',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppTheme.darkGray),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                context.go('/');
              },
              child: const Text('กลับสู่หน้าแรก'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    if (cart.isEmpty && !_isSubmitting) {
      return Scaffold(
        appBar: AppBar(title: const Text('ชำระเงิน')),
        body: EmptyStateView(
          icon: Icons.shopping_bag_outlined,
          title: 'ไม่มีสินค้าสำหรับชำระเงิน',
          subtitle: 'กรุณาเพิ่มสินค้าลงตะกร้าก่อนดำเนินการชำระเงิน',
          actionLabel: 'กลับหน้าแรก',
          onAction: () => context.go('/'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('ชำระเงิน')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. ข้อมูลการจัดส่ง
            const Text(
              '1. ข้อมูลที่อยู่จัดส่ง',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'ชื่อ-นามสกุลผู้รับ',
                hintText: 'เช่น สมชาย ใจดี',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'กรุณากรอกชื่อ-นามสกุลผู้รับ';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'เบอร์โทรศัพท์',
                hintText: 'เช่น 0812345678',
              ),
              validator: (v) {
                final cleaned = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (cleaned.length < 9) {
                  return 'กรุณากรอกเบอร์โทรศัพท์อย่างน้อย 9 หลัก';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'ที่อยู่จัดส่ง',
                hintText: 'บ้านเลขที่ ถนน แขวง/ตำบล เขต/อำเภอ จังหวัด รหัสไปรษณีย์',
              ),
              validator: (v) {
                if (v == null || v.trim().length < 8) {
                  return 'กรุณากรอกที่อยู่จัดส่งให้ครบถ้วน';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 20),

            // 2. วิธีชำระเงิน
            const Text(
              '2. เลือกวิธีชำระเงิน',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ..._paymentMethods.map((method) {
              final isSelected = _selectedPaymentMethod == method['id'];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: () => setState(
                    () => _selectedPaymentMethod = method['id']!,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      border: Border.all(
                        color:
                            isSelected ? AppTheme.black : AppTheme.borderGray,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          size: 20,
                          color:
                              isSelected ? AppTheme.primaryRed : AppTheme.mutedGray,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                method['title']!,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                method['subtitle']!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.mutedGray,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),

            // 3. สรุปรายการสั่งซื้อ
            const Text(
              '3. สรุปรายการสั่งซื้อ',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ...cart.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.productName} (${item.colorName}/${item.size}) x${item.quantity}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.darkGray,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      AppTheme.formatBaht(item.subtotal),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'ค่าจัดส่ง',
                    style: TextStyle(fontSize: 13, color: AppTheme.darkGray),
                  ),
                ),
                Text(
                  cart.shippingFee == 0
                      ? 'ฟรี'
                      : AppTheme.formatBaht(cart.shippingFee),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: cart.shippingFee == 0
                        ? AppTheme.primaryRed
                        : AppTheme.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'ยอดชำระสุทธิ',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  AppTheme.formatBaht(cart.totalPrice),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.white,
          border: Border(top: BorderSide(color: AppTheme.borderGray)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: SafeArea(
          top: false,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryRed,
              foregroundColor: AppTheme.white,
            ),
            onPressed: _isSubmitting ? null : () => _submitOrder(cart),
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.white,
                    ),
                  )
                : Text(
                    'ยืนยันคำสั่งซื้อ (${AppTheme.formatBaht(cart.totalPrice)})',
                  ),
          ),
        ),
      ),
    );
  }
}
