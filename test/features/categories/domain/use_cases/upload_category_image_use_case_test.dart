import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/services/storage/storage_service.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/upload_category_image_use_case.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements StorageService {}

void main() {
  late _MockStorage storage;
  late UploadCategoryImageUseCase useCase;
  final file = XFile('foto.jpg');

  setUp(() {
    storage = _MockStorage();
    useCase = UploadCategoryImageUseCase(storage);
  });

  void stubUpload() {
    when(
      () => storage.uploadImage(
        file: file,
        bucketName: 'categories',
        pathName: any(named: 'pathName'),
      ),
    ).thenAnswer((_) async => 'url');
  }

  test('sube la imagen con un nombre limpio y devuelve la URL', () async {
    stubUpload();

    final result = await useCase
        .execute(file: file, uniqueIdentifier: 'Frutas Frescas')
        .run();

    expect(result.toNullable(), 'url');
    final path =
        verify(
              () => storage.uploadImage(
                file: file,
                bucketName: 'categories',
                pathName: captureAny(named: 'pathName'),
              ),
            ).captured.single
            as String;
    expect(path, matches(RegExp(r'^frutas_frescas_\d+\.jpg$')));
  });

  test('conserva el error del servicio', () async {
    const failure = Failure.server(FailureCode.databaseError);
    when(
      () => storage.uploadImage(
        file: file,
        bucketName: 'categories',
        pathName: any(named: 'pathName'),
      ),
    ).thenThrow(failure);

    final result = await useCase
        .execute(file: file, uniqueIdentifier: 'Frutas')
        .run();

    expect(result.getLeft().toNullable(), failure);
  });

  test('convierte un error desconocido en un error genérico', () async {
    when(
      () => storage.uploadImage(
        file: file,
        bucketName: 'categories',
        pathName: any(named: 'pathName'),
      ),
    ).thenThrow(Exception('sin red'));

    final result = await useCase
        .execute(file: file, uniqueIdentifier: 'Frutas')
        .run();

    expect(
      result.getLeft().toNullable(),
      const Failure.server(FailureCode.genericError),
    );
  });
}