import 'package:fruti_express_jahr_admin/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/repositories/address_repository.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/banners/data/datasources/promo_banner_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/repositories/promo_banner_repository.dart';
import 'package:fruti_express_jahr_admin/features/branches/data/datasources/branch_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/repositories/branch_repository.dart';
import 'package:fruti_express_jahr_admin/features/cart/domain/entities/cart_item.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:fruti_express_jahr_admin/features/categories/data/datasources/category_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/entities/category.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/repositories/category_repository.dart';
import 'package:fruti_express_jahr_admin/features/categories/presentation/cubits/category_cubit.dart';
import 'package:fruti_express_jahr_admin/features/inventory/data/datasources/inventory_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/services/contact_service.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/customer_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/driver_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/payments/presentation/cubits/payment_verification_cubit.dart';
import 'package:fruti_express_jahr_admin/features/products/data/datasources/product_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/repositories/product_repository.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_cubit.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/datasources/shipping_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/repositories/shipping_repository.dart';
import 'package:fruti_express_jahr_admin/features/users/data/datasources/user_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/repositories/user_repository.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/edit_profile_cubit.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockAddressRepository extends Mock implements AddressRepository {}

class MockAddressRemoteDataSource extends Mock
    implements AddressRemoteDataSource {}

class MockShippingRemoteDataSource extends Mock
    implements ShippingRemoteDataSource {}

class MockShippingRepository extends Mock implements ShippingRepository {}

class MockInventoryRepository extends Mock implements InventoryRepository {}

class MockInventoryRemoteDataSource extends Mock
    implements InventoryRemoteDataSource {}

class MockProductRepository extends Mock implements ProductRepository {}

class MockCategoryRepository extends Mock implements CategoryRepository {}

class MockProductRemoteDataSource extends Mock
    implements ProductRemoteDataSource {}

class MockBranchRepository extends Mock implements BranchRepository {}

class MockBranchRemoteDatasource extends Mock
    implements BranchRemoteDatasource {}

class MockCategoryRemoteDataSource extends Mock
    implements CategoryRemoteDataSource {}

class MockUserRepository extends Mock implements UserRepository {}

class MockUserRemoteDatasource extends Mock implements UserRemoteDatasource {}

class MockPromoBannerRepository extends Mock implements PromoBannerRepository {}

class MockPromoBannerRemoteDataSource extends Mock
    implements PromoBannerRemoteDataSource {}

class MockPaymentVerificationCubit extends Mock
    implements PaymentVerificationCubit {}

class MockCartCubit extends Mock implements CartCubit {}

class MockOrder extends Mock implements Order {}

class MockProduct extends Mock implements Product {}

class FakeCartItem extends Fake implements CartItem {}

class MockCategoryCubit extends Mock implements CategoryCubit {}

class MockCustomerProductsCubit extends Mock implements CustomerProductsCubit {}

class MockCategory extends Mock implements Category {}

class MockContactService extends Mock implements ContactService {}

class MockDriverOrdersCubit extends Mock implements DriverOrdersCubit {}

class MockAuthCubit extends Mock implements AuthCubit {}

class MockEditProfileCubit extends Mock implements EditProfileCubit {}

class MockCustomerOrdersCubit extends Mock implements CustomerOrdersCubit {}

SupabaseClient buildMockSupabaseClient() {
  final client = MockSupabaseClient();
  final auth = MockGoTrueClient();

  when(() => client.auth).thenReturn(auth);
  when(() => auth.currentUser).thenReturn(null);
  when(() => auth.currentSession).thenReturn(null);
  when(
    () => auth.onAuthStateChange,
  ).thenAnswer((_) => const Stream<AuthState>.empty());

  return client;
}

class _MockUserWithRole extends Mock implements AppUser {}

AppUser buildUserWithRole(UserRole role, {String? branchId}) {
  final user = _MockUserWithRole();
  when(() => user.role).thenReturn(role);
  when(() => user.branchId).thenReturn(branchId);
  return user;
}
