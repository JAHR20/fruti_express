import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/cart/data/datasources/cart_local_datasource_impl.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fakes.dart';

const _cartKey = 'FRUTI_EXPRESS_CART_CACHE';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(CartLocalDataSourceImpl, SharedPreferences)> build([
    Map<String, Object> initial = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(initial);
    final prefs = await SharedPreferences.getInstance();
    return (CartLocalDataSourceImpl(sharedPreferences: prefs), prefs);
  }

  test('sin nada guardado devuelve un carrito vacío', () async {
    final (dataSource, _) = await build();

    expect(await dataSource.getCart(), isEmpty);
  });

  test('lo que se guarda se vuelve a leer igual', () async {
    final (dataSource, _) = await build();
    final items = [
      buildCartItem(),
      buildCartItem(
        productId: 'p2',
        name: 'Plátano',
        quantity: 500,
        unitPrice: 3000,
        measurementUnit: MeasurementUnit.gram,
      ),
    ];

    await dataSource.saveCart(items);

    expect(await dataSource.getCart(), items);
  });

  test('se guarda como una lista JSON bajo su clave', () async {
    final (dataSource, prefs) = await build();

    await dataSource.saveCart([buildCartItem(), buildCartItem(productId: 'p2')]);

    final stored = jsonDecode(prefs.getString(_cartKey)!) as List;
    expect(stored, hasLength(2));
  });

  test('guardar de nuevo reemplaza el carrito anterior', () async {
    final (dataSource, _) = await build();
    await dataSource.saveCart([buildCartItem(), buildCartItem(productId: 'p2')]);

    await dataSource.saveCart([buildCartItem(productId: 'p3')]);

    final items = await dataSource.getCart();
    expect(items.map((i) => i.productId), ['p3']);
  });

  test('clearCart borra el carrito guardado', () async {
    final (dataSource, prefs) = await build();
    await dataSource.saveCart([buildCartItem()]);

    await dataSource.clearCart();

    expect(prefs.getString(_cartKey), isNull);
    expect(await dataSource.getCart(), isEmpty);
  });

  test('un JSON dañado lanza un error de formato', () async {
    final (dataSource, _) = await build({_cartKey: 'esto no es json'});

    expect(() => dataSource.getCart(), throwsA(isA<FormatException>()));
  });
}