import 'package:fruti_express_jahr_admin/core/enums/delivery_method.dart';
import 'package:fruti_express_jahr_admin/core/enums/payment_method_type.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/entities/address.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/entities/promo_banner.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/cart/domain/entities/cart_item.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/entities/category.dart';
import 'package:fruti_express_jahr_admin/features/coupons/domain/entities/coupon.dart';
import 'package:fruti_express_jahr_admin/features/coupons/domain/enums/discount_type.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/entities/inventory.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/create_order_params.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/entities/shipping_config.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/entities/shipping_rate.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/enums/shipping_strategy.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/user_profile.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';

Order buildOrder({String id = 'o1', int total = 5000}) => Order(
  id: id,
  branchId: 'b1',
  customerNameSnapshot: 'Ana',
  customerPhoneSnapshot: '5550000000',
  addressSnapshot: 'RECOGER EN SUCURSAL: Centro',
  subtotal: total,
  shippingCost: 0,
  appliedDiscounts: 0,
  total: total,
  status: OrderStatus.pendingPayment,
  createdAt: DateTime.utc(2026, 11, 30),
  deliveryMethod: DeliveryMethod.pickUp,
  items: const [],
);

CreateOrderItemParams buildItem({
  String productId = 'p1',
  String name = 'Manzana',
  int quantity = 2,
}) => CreateOrderItemParams(
  productId: productId,
  productNameSnapshot: name,
  quantity: quantity,
  unitPriceSnapshot: 2500,
  measurementUnit: MeasurementUnit.piece,
);

CreateOrderParams buildCreateOrderParams({
  List<CreateOrderItemParams>? items,
}) => CreateOrderParams(
  customerId: 'c1',
  branchId: 'b1',
  customerNameSnapshot: 'Ana',
  customerPhoneSnapshot: '5550000000',
  addressSnapshot: 'RECOGER EN SUCURSAL: Centro',
  subtotal: 5000,
  deliveryMethod: DeliveryMethod.pickUp,
  paymentMethod: PaymentMethodType.cashOnDelivery,
  customerLatitude: null,
  customerLongitude: null,
  addressId: null,
  shippingCost: 0,
  appliedDiscounts: 0,
  total: 5000,
  couponId: null,
  items: items ?? [buildItem()],
);

CartItem buildCartItem({
  String productId = 'p1',
  String name = 'Manzana',
  int unitPrice = 2500,
  int quantity = 2,
  MeasurementUnit measurementUnit = MeasurementUnit.piece,
  String branchId = 'b1',
}) => CartItem(
  productId: productId,
  name: name,
  unitPrice: unitPrice,
  quantity: quantity,
  measurementUnit: measurementUnit,
  branchId: branchId,
);

Coupon buildCoupon({
  String id = 'c1',
  String code = 'PROMO10',
  int discountValue = 10,
  int minPurchaseAmount = 0,
  DateTime? validFrom,
  DateTime? validUntil,
  int? usageLimit,
  int usedCount = 0,
  bool isActive = true,
}) => Coupon(
  id: id,
  code: code,
  // No importa el tipo para estas pruebas: se toma el primero del enum.
  discountType: DiscountType.values.first,
  discountValue: discountValue,
  minPurchaseAmount: minPurchaseAmount,
  validFrom: validFrom ?? DateTime.now().subtract(const Duration(days: 1)),
  validUntil: validUntil,
  usageLimit: usageLimit,
  usedCount: usedCount,
  isActive: isActive,
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 1, 1),
);

Address buildAddress({String id = 'a1'}) => Address(
  id: id,
  userId: 'u1',
  alias: 'Casa',
  street: 'Juárez',
  exteriorNumber: '10',
  neighborhood: 'Centro',
  zipCode: '64000',
  municipality: 'Monterrey',
  state: 'Nuevo León',
  createdAt: DateTime(2026),
  latitude: 25.68,
  longitude: -100.31,
);

ShippingRate buildShippingRate({
  String id = 'r1',
  double minDistanceKm = 0,
  double maxDistanceKm = 3,
  int cost = 2000,
  bool isActive = true,
}) => ShippingRate(
  id: id,
  branchId: 'b1',
  name: 'Zona $id',
  minDistanceKm: minDistanceKm,
  maxDistanceKm: maxDistanceKm,
  cost: cost,
  isActive: isActive,
  createdAt: DateTime(2026),
);

ShippingConfig buildShippingConfig({
  double maxRadiusKm = 6,
  int? minAmountForFreeShipping,
}) => ShippingConfig(
  id: 's1',
  branchId: 'b1',
  strategy: ShippingStrategy.values.first,
  maxRadiusKm: maxRadiusKm,
  minAmountForFreeShipping: minAmountForFreeShipping,
  createdAt: DateTime(2026),
);

Inventory buildInventory({int availableStock = 10, int? localPrice}) =>
    Inventory(
      productId: 'p1',
      branchId: 'b1',
      availableStock: availableStock,
      reservedStock: 0,
      localPrice: localPrice,
      updatedAt: DateTime(2026),
    );

Product buildProduct({bool isActive = true}) => Product(
  id: 'p1',
  categoryId: 'cat1',
  name: 'Manzana',
  currentPrice: 2500,
  measurementUnit: MeasurementUnit.piece,
  isActive: isActive,
  createdAt: DateTime(2026),
);

Branch buildBranch({bool active = true}) => Branch(
  id: 'b1',
  name: 'Centro',
  street: 'Juárez',
  exteriorNumber: '10',
  postalCode: '64000',
  neighborhood: 'Centro',
  municipality: 'Monterrey',
  state: 'Nuevo León',
  latitude: 25.68,
  longitude: -100.31,
  active: active,
  creationDate: DateTime(2026),
);


Category buildCategory({
  String id = 'cat1',
  String name = 'Frutas',
  bool isActive = true,
  String? parentCategoryId,
}) => Category(
  id: id,
  name: name,
  isActive: isActive,
  parentCategoryId: parentCategoryId,
  createdAt: DateTime(2026),
);

UserProfile buildUserProfile({String? maternalLastName}) => UserProfile(
  id: 'u1',
  firstName: 'Ana',
  paternalLastName: 'Pérez',
  maternalLastName: maternalLastName,
);

AppUser buildAppUser({
  String id = 'u1',
  UserRole role = UserRole.customer,
  String? branchId,
  bool active = true,
}) => AppUser(
  id: id,
  email: '$id@correo.com',
  role: role,
  active: active,
  branchId: branchId,
  creationDate: DateTime(2026),
  profile: buildUserProfile(),
);

PromoBanner buildPromoBanner({bool isActive = true, String? imageUrl}) =>
    PromoBanner(
      id: 'pb1',
      title: 'Verano',
      discount: '20%',
      subtitle: 'En frutas',
      startColor: '#0C700F',
      endColor: '#16A34A',
      imageUrl: imageUrl,
      isActive: isActive,
      sortOrder: 1,
      createdAt: DateTime(2026),
    );