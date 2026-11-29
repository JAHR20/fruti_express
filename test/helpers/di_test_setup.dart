import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart'
    as di;
import 'package:shared_preferences/shared_preferences.dart';

import 'mocks.dart';

/// Deja GetIt listo para los tests: motor de Flutter, preferencias y
/// variables de entorno falsas, y un cliente de Supabase simulado.
Future<void> initTestDi() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  dotenv.loadFromString(
    envString: [
      'MAPBOX_PUBLIC_TOKEN=test',
      'GOOGLE_WEB_CLIENT_ID=test',
      'APPLE_GOOGLE_OAUTH=test',
    ].join('\n'),
  );

  await di.sl.reset();
  await di.init(supabaseClient: buildMockSupabaseClient());
}
