import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:fruti_express_jahr_admin/features/cart/data/repositories_impl/cart_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

class MockCartLocalDataSource extends Mock implements CartLocalDataSource {}

void main() {
  late MockCartLocalDataSource local;
  late CartRepositoryImpl repository;

  setUp(() {
    local = MockCartLocalDataSource();
    repository = CartRepositoryImpl(localDataSource: local);
  });

  group('getCart', () {
    test('devuelve lo que guardó el datasource', () async {
      final items = [buildCartItem()];
      when(() => local.getCart()).thenAnswer((_) async => items);

      expect(await repository.getCart(), items);
    });

    test('si el datasource falla, devuelve un carrito vacío en vez de fallar', () async {
      when(() => local.getCart()).thenThrow(const FormatException('json roto'));

      expect(await repository.getCart(), isEmpty);
    });
  });

  group('saveCart', () {
    test('delega en el datasource', () async {
      final items = [buildCartItem()];
      when(() => local.saveCart(items)).thenAnswer((_) async {});

      await repository.saveCart(items);

      verify(() => local.saveCart(items)).called(1);
    });

    test('si guardar falla, el error se propaga', () async {
      final items = [buildCartItem()];
      when(() => local.saveCart(items)).thenThrow(Exception('sin espacio'));

      expect(() => repository.saveCart(items), throwsException);
    });
  });

  test('clearCart delega en el datasource', () async {
    when(() => local.clearCart()).thenAnswer((_) async {});

    await repository.clearCart();

    verify(() => local.clearCart()).called(1);
  });
}