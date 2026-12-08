import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/enums/delivery_method.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/addresses/presentation/cubits/address_cubit.dart';
import 'package:fruti_express_jahr_admin/features/addresses/presentation/cubits/address_state.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_state.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_state.dart';
import 'package:fruti_express_jahr_admin/features/delivery_preferences/domain/use_cases/get_selected_address_use_case.dart';
import 'package:fruti_express_jahr_admin/features/delivery_preferences/domain/use_cases/save_selected_address_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_cubit.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/entities/covering_branch.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/find_covering_branch_use_case.dart';
import 'package:fruti_express_jahr_admin/features/shipping/presentation/cubits/customer_coordinator_cubit.dart';
import 'package:fruti_express_jahr_admin/features/shipping/presentation/cubits/customer_coordinator_state.dart';
import 'package:fruti_express_jahr_admin/features/shipping/presentation/cubits/customer_shipping_cubit.dart';
import 'package:fruti_express_jahr_admin/features/shipping/presentation/cubits/customer_shipping_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

class _MockCart extends Mock implements CartCubit {}

class _MockCartState extends Mock implements CartState {}

class _MockProducts extends Mock implements CustomerProductsCubit {}

class _MockBranches extends Mock implements BranchCubit {}

class _MockShipping extends Mock implements CustomerShippingCubit {}

class _MockAddresses extends Mock implements AddressCubit {}

class _MockGetSelected extends Mock implements GetSelectedAddressUseCase {}

class _MockSaveSelected extends Mock implements SaveSelectedAddressUseCase {}

class _MockBranch extends Mock implements Branch {}

void main() {
  late _MockCart cart;
  late _MockCartState cartState;
  late _MockProducts products;
  late _MockBranches branches;
  late _MockShipping shipping;
  late _MockAddresses addresses;
  late _MockGetSelected getSelected;
  late _MockSaveSelected saveSelected;
  late MockShippingRepository repository;
  late _MockBranch branch;
  late StreamController<AddressState> addressStream;
  late StreamController<BranchState> branchStream;
  late CustomerCoordinatorCubit cubit;

  final address = buildAddress();
  final other = buildAddress(id: 'a2');
  const offer = CoveringBranch(
    branchId: 'b1',
    distanceKm: 1,
    shippingCost: 2000,
  );

  setUp(() {
    cart = _MockCart();
    cartState = _MockCartState();
    products = _MockProducts();
    branches = _MockBranches();
    shipping = _MockShipping();
    addresses = _MockAddresses();
    getSelected = _MockGetSelected();
    saveSelected = _MockSaveSelected();
    repository = MockShippingRepository();
    branch = _MockBranch();
    addressStream = StreamController<AddressState>.broadcast(sync: true);
    branchStream = StreamController<BranchState>.broadcast(sync: true);

    when(() => branch.id).thenReturn('b1');
    when(() => branch.active).thenReturn(true);
    when(() => cart.state).thenReturn(cartState);
    when(() => cartState.selectedAddress).thenReturn(null);
    when(() => cartState.deliveryMethod)
        .thenReturn(DeliveryMethod.homeDelivery);
    when(() => branches.state).thenReturn(BranchState(branches: [branch]));
    when(() => branches.stream).thenAnswer((_) => branchStream.stream);
    when(() => shipping.state).thenReturn(
      CustomerShippingState(configs: [buildShippingConfig()]),
    );
    when(() => shipping.stream).thenAnswer((_) => const Stream.empty());
    when(() => shipping.loadBranchConfigurations([branch]))
        .thenAnswer((_) async {});
    when(() => addresses.state).thenReturn(const AddressState());
    when(() => addresses.stream).thenAnswer((_) => addressStream.stream);
    when(() => products.loadProductsByBranch('b1')).thenAnswer((_) async {});
    when(() => getSelected.call()).thenAnswer((_) async => null);
    when(() => saveSelected.call(any())).thenAnswer((_) async {});
    when(
      () => repository.findCoveringBranches(
        latitude: address.latitude,
        longitude: address.longitude,
        zipCode: address.zipCode,
      ),
    ).thenReturn(TaskEither.right([offer]));
  });

  tearDown(() async {
    await cubit.close();
    await addressStream.close();
    await branchStream.close();
  });

  CustomerCoordinatorCubit build() => cubit = CustomerCoordinatorCubit(
    cartCubit: cart,
    customerProductsCubit: products,
    branchCubit: branches,
    customerShippingCubit: shipping,
    addressCubit: addresses,
    getSelectedAddressUseCase: getSelected,
    saveSelectedAddressUseCase: saveSelected,
    findCoveringBranchUseCase: FindCoveringBranchUseCase(repository),
  );

  void stubCovering(TaskEither<Failure, List<CoveringBranch>> response) {
    when(
      () => repository.findCoveringBranches(
        latitude: address.latitude,
        longitude: address.longitude,
        zipCode: address.zipCode,
      ),
    ).thenReturn(response);
  }

  void signIn() {
    when(() => addresses.state).thenReturn(
      AddressState(userId: 'u1', addresses: [address, other]),
    );
  }

  void signOut() {
    when(() => addresses.state).thenReturn(const AddressState());
    addressStream.add(const AddressState());
  }

  test('asigna la sucursal que cubre la dirección', () async {
    build().changeAddressManually(address);
    await pumpEventQueue();

    verify(() => cart.setDeliveryAddress(address)).called(1);
    verify(() => cart.setActiveBranch('b1')).called(1);
    verify(() => cart.setShippingRules(baseRate: 2000, freeThreshold: null))
        .called(1);
  });

  test('avisa si no hay cobertura', () async {
    stubCovering(TaskEither.right([]));
    final states = <CustomerCoordinatorState>[];
    build().stream.listen(states.add);

    cubit.changeAddressManually(address);
    await pumpEventQueue();

    expect(states, [
      const CustomerCoordinatorState.processing(),
      CustomerCoordinatorState.outOfCoverage(address),
      const CustomerCoordinatorState.idle(),
    ]);
    verifyNever(() => cart.setDeliveryAddress(address));
  });

  test('elegir recoger cancela la validación pendiente', () async {
    final response = Completer<Either<Failure, List<CoveringBranch>>>();
    stubCovering(TaskEither(() => response.future));
    build().changeAddressManually(address);

    cubit.confirmPickup(branch);
    response.complete(right([offer]));
    await pumpEventQueue();

    verifyNever(() => cart.setDeliveryAddress(address));
    verifyNever(() => cart.setDeliveryMethod(DeliveryMethod.homeDelivery));
  });

  test('cerrar sesión cancela la validación y queda en idle', () async {
    final response = Completer<Either<Failure, List<CoveringBranch>>>();
    stubCovering(TaskEither(() => response.future));
    build().changeAddressManually(address);

    signOut();
    response.complete(right([offer]));
    await pumpEventQueue();

    expect(cubit.state, const CustomerCoordinatorState.idle());
    verifyNever(() => cart.setDeliveryAddress(address));
  });

  test('selecciona la dirección guardada', () async {
    signIn();
    when(() => getSelected.call()).thenAnswer((_) async => 'a1');

    build();
    await pumpEventQueue();

    verify(() => cart.setDeliveryAddress(address)).called(1);
  });

  test('vuelve a seleccionar en la siguiente sesión', () async {
    signIn();
    build();
    await pumpEventQueue();

    signOut();
    signIn();
    addressStream.add(addresses.state);
    await pumpEventQueue();

    verify(() => cart.setDeliveryAddress(address)).called(2);
  });

  test('ignora la dirección guardada si se cierra sesión', () async {
    signIn();
    final savedId = Completer<String?>();
    when(() => getSelected.call()).thenAnswer((_) => savedId.future);
    build();

    signOut();
    savedId.complete('a1');
    await pumpEventQueue();

    verifyNever(() => cart.setDeliveryAddress(address));
  });

  test('revalida si la sucursal activa se desactiva', () async {
    when(() => cartState.selectedAddress).thenReturn(address);
    when(() => cartState.branchId).thenReturn('b1');
    when(() => branch.active).thenReturn(false);
    build();

    branchStream.add(BranchState(branches: [branch]));
    await pumpEventQueue();

    verify(() => cart.clearActiveBranch()).called(1);
  });
}