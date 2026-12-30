import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'data/product_repository.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/product_provider.dart';
import 'router.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SackwearApp());
}

/// จุดเริ่มต้นของแอป SACKWEAR
/// เชื่อม Provider ทั้ง 3 ตัว (สินค้า, ตะกร้า, รายการโปรด) ไว้ระดับบนสุดของแอป
class SackwearApp extends StatelessWidget {
  const SackwearApp({super.key});

  @override
  Widget build(BuildContext context) {
    final productRepository = LocalProductRepository();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductProvider(productRepository)..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (_) => CartProvider()..loadCart(),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider()..loadFavorites(),
        ),
      ],
      child: MaterialApp.router(
        title: 'SACKWEAR',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: appRouter,
      ),
    );
  }
}
