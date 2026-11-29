import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart'
    as di;
import 'package:fruti_express_jahr_admin/core/logging/app_logger.dart';
import 'package:fruti_express_jahr_admin/core/services/location/location_service.dart';
import 'package:fruti_express_jahr_admin/core/services/postali/postali_service.dart';
import 'package:fruti_express_jahr_admin/core/services/storage/storage_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/di_test_setup.dart';

void main() {
  setUp(() async => initTestDi());
  tearDown(() async => di.sl.reset());

  group('init (DI global)', () {
    test('registra las dependencias compartidas', () {
      expect(di.sl<SupabaseClient>(), isA<SupabaseClient>());
      expect(() => di.sl<LocationService>(), returnsNormally);
      expect(() => di.sl<StorageService>(), returnsNormally);
      expect(() => di.sl<PostaliService>(), returnsNormally);
      expect(() => di.sl<AppLogger>(), returnsNormally);
    });
  });
}