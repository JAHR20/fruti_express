import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/upload_product_image_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockProductRepository repository;
  late UploadProductImageUseCase useCase;
  final file = File('foto.jpg');

  setUp(() {
    repository = MockProductRepository();
    useCase = UploadProductImageUseCase(repository: repository);
  });

  test('sube la imagen y devuelve la URL', () async {
    when(() => repository.uploadImage(file, 'manzana'))
        .thenReturn(TaskEither.right('url'));

    final result = await useCase.execute(file, ' manzana ').run();

    expect(result.toNullable(), 'url');
  });

  test('rechaza un nombre vacío', () async {
    final result = await useCase.execute(file, ' ').run();

    expect(result.isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}