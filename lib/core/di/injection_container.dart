import 'package:fruti_express_jahr_admin/core/logging/app_logger.dart';
import 'package:fruti_express_jahr_admin/core/logging/console_logger.dart';
import 'package:fruti_express_jahr_admin/core/services/location/mapbox_service_impl.dart';
import 'package:fruti_express_jahr_admin/core/services/postali/postali_service.dart';
import 'package:fruti_express_jahr_admin/core/services/postali/postali_service_impl.dart';
import 'package:fruti_express_jahr_admin/core/services/storage/storage_service.dart';
import 'package:fruti_express_jahr_admin/core/services/storage/supabase_storage_impl.dart';
import 'package:fruti_express_jahr_admin/core/services/location/location_service.dart';
import 'package:fruti_express_jahr_admin/features/auth/di/auth_di.dart';
import 'package:fruti_express_jahr_admin/features/banners/di/banners_di.dart';
import 'package:fruti_express_jahr_admin/features/cart/di/cart_di.dart';
import 'package:fruti_express_jahr_admin/features/categories/di/categories_di.dart';
import 'package:fruti_express_jahr_admin/features/coupons/di/coupons_di.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/di/dashboard_di.dart';
import 'package:fruti_express_jahr_admin/features/delivery_preferences/di/delivery_preferences_di.dart';
import 'package:fruti_express_jahr_admin/features/addresses/di/address_di.dart';
import 'package:fruti_express_jahr_admin/features/payments/di/payments.dart';
import 'package:fruti_express_jahr_admin/features/refunds/di/refunds_injection.dart';
import 'package:fruti_express_jahr_admin/features/shipping/di/shipping_di.dart';
import 'package:fruti_express_jahr_admin/features/inventory/di/inventory_di.dart';
import 'package:fruti_express_jahr_admin/features/orders/di/orders_di.dart';
import 'package:fruti_express_jahr_admin/features/products/di/products_di.dart';
import 'package:fruti_express_jahr_admin/features/branches/di/branches_di.dart';
import 'package:fruti_express_jahr_admin/features/users/di/users_di.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final sl = GetIt.instance;

Future<void> init({SupabaseClient? supabaseClient}) async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  final client = supabaseClient ?? Supabase.instance.client;
  sl.registerLazySingleton(() => client);

  sl.registerLazySingleton<LocationService>(() => MapboxServiceImpl());

  sl.registerLazySingleton<StorageService>(() => SupabaseStorageImpl(sl()));

  sl.registerLazySingleton<PostaliService>(() => PostaliServiceImpl());

  sl.registerLazySingleton<AppLogger>(() => ConsoleLogger());

  // --- REGISTRO DE FEATURES ---
  initAuth(sl);
  initOrders(sl);
  initAddress(sl);
  initUsers(sl);
  initCategories(sl);
  initProducts(sl);
  initInventory(sl);
  initBranches(sl);
  initCart(sl);
  initBanners(sl);
  initShipping(sl);
  initDeliveryPreferences(sl);
  initCoupons(sl);
  initPayments(sl);
  initRefunds(sl);
  initDashboard(sl);
}
