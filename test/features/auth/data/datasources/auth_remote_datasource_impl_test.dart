import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/auth/data/datasources/auth_remote_datasource_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../helpers/mocks.dart';

class MockFunctionsClient extends Mock implements FunctionsClient {}

void main() {
  late MockSupabaseClient supabase;
  late MockFunctionsClient functions;
  late AuthRemoteDataSourceImpl dataSource;

  setUp(() {
    supabase = MockSupabaseClient();
    functions = MockFunctionsClient();
    when(() => supabase.functions).thenReturn(functions);
    dataSource = AuthRemoteDataSourceImpl(supabase);
  });

  group('deleteAccount', () {
    test('llama a delete-account con la confirmación ELIMINAR', () async {
      when(() => functions.invoke('delete-account', body: {'confirm': 'ELIMINAR'}))
          .thenAnswer((_) async => FunctionResponse(status: 200));

      await dataSource.deleteAccount();

      verify(() => functions.invoke(
            'delete-account',
            body: {'confirm': 'ELIMINAR'},
          )).called(1);
    });

    test('deja pasar el error de la función para que el repositorio lo traduzca', () async {
      when(() => functions.invoke('delete-account', body: {'confirm': 'ELIMINAR'}))
          .thenThrow(FunctionException(status: 409));

      expect(
        () => dataSource.deleteAccount(),
        throwsA(isA<FunctionException>()),
      );
    });
  });
}