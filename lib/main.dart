import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/constant/theme.dart';
import 'app/data/mitra_data_service.dart';
import 'app/providers/routing_provider.dart';
import 'app/routes/app_pages.dart';
import 'app/services/auth_service.dart';
import 'app/services/catalog_service.dart';

Future<void> main() async {
  // Inisialisasi Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Supabase
  await Supabase.initialize(
    url: 'https://yjmhqpsovlhanglpepmz.supabase.co',
    publishableKey: 'sb_publishable_Xmd3JULqid9uzVNWxRbHnA_hc44haXC',
  );

  // Dependency Injection GetX
  Get.put(AuthService(), permanent: true);
  Get.put(CatalogService(), permanent: true);
  Get.put(MitraDataService(), permanent: true);
  Get.put(RoutingProvider(), permanent: true);

  runApp(
    GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Application',
      theme: AppTheme.light,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      transitionDuration: const Duration(milliseconds: 260),
      customTransition: _AppPageTransition(),
    ),
  );
}

/// Transisi halaman: fade halus + geser sedikit ke atas.
class _AppPageTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: curve ?? Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, .035),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
