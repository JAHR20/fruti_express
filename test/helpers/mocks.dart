import 'package:fruti_express_jahr_admin/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/repositories/address_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockAddressRepository extends Mock implements AddressRepository {}

class MockAddressRemoteDataSource extends Mock
    implements AddressRemoteDataSource {}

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
