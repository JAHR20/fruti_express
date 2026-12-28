import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_state.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/pages/complete_profile_page.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/user_profile.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/edit_profile_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/edit_profile_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthCubit auth;
  late MockEditProfileCubit edit;
  late StreamController<EditProfileState> states;

  const emptyProfile = UserProfile(
    id: 'u-1',
    firstName: '',
    paternalLastName: '',
  );
  final user = AppUser(
    id: 'u-1',
    email: 'ana@correo.com',
    role: UserRole.values.first,
    active: true,
    creationDate: DateTime(2026),
    profile: emptyProfile,
  );

  setUpAll(() {
    registerFallbackValue(user);
    registerFallbackValue(emptyProfile);
  });

  setUp(() {
    auth = MockAuthCubit();
    edit = MockEditProfileCubit();
    states = StreamController<EditProfileState>.broadcast();

    when(() => auth.state).thenReturn(AuthState.authenticated(user));
    when(() => auth.stream).thenAnswer((_) => const Stream.empty());
    when(() => auth.checkStatus()).thenAnswer((_) async {});
    when(() => auth.logout()).thenAnswer((_) async {});
    when(() => edit.state).thenReturn(const EditProfileState.initial());
    when(() => edit.stream).thenAnswer((_) => states.stream);
    when(
      () => edit.updateProfile(
        currentUser: any(named: 'currentUser'),
        profileToEdit: any(named: 'profileToEdit'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() => states.close());

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: auth),
          BlocProvider<EditProfileCubit>.value(value: edit),
        ],
        child: MaterialApp(home: CompleteProfilePage(currentUser: user)),
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await settle(tester);
  }

  testWidgets('exige nombre, apellido y teléfono', (tester) async {
    await pumpPage(tester);
    await tap(tester, 'Guardar y continuar');

    expect(find.text('Por favor ingresa un nombre'), findsOneWidget);
    expect(find.text('Por favor ingresa un apellido'), findsOneWidget);
    expect(find.text('Ingresa un número de teléfono'), findsOneWidget);
  });

  testWidgets('el teléfono debe tener 10 dígitos', (tester) async {
    await pumpPage(tester);
    await tester.enterText(find.byType(TextFormField).at(4), '921');
    await tap(tester, 'Guardar y continuar');

    expect(find.text('Deben ser 10 dígitos'), findsOneWidget);
  });

  testWidgets('guarda los datos del perfil', (tester) async {
    await pumpPage(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ana');
    await tester.enterText(fields.at(1), 'Cruz');
    await tester.enterText(fields.at(4), '9210000000');
    await tap(tester, 'Guardar y continuar');

    final profile =
        verify(
              () => edit.updateProfile(
                currentUser: user,
                profileToEdit: captureAny(named: 'profileToEdit'),
              ),
            ).captured.single
            as UserProfile;
    expect(profile.firstName, 'Ana');
    expect(profile.paternalLastName, 'Cruz');
    expect(profile.phone, '9210000000');
    expect(profile.maternalLastName, isNull);
  });

  testWidgets('mientras guarda muestra el indicador', (tester) async {
    when(() => edit.state).thenReturn(const EditProfileState.saving());
    await pumpPage(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Guardar y continuar'), findsNothing);
  });

  testWidgets('al guardar revisa la sesión', (tester) async {
    await pumpPage(tester);

    states.add(const EditProfileState.success());
    await settle(tester);

    verify(() => auth.checkStatus()).called(1);
  });

  testWidgets('muestra el error al guardar', (tester) async {
    await pumpPage(tester);

    states.add(const EditProfileState.error('No se pudo guardar'));
    await settle(tester);

    expect(find.text('No se pudo guardar'), findsOneWidget);
  });

  testWidgets('permite cerrar sesión', (tester) async {
    await pumpPage(tester);
    await tap(tester, 'Cerrar sesión');

    verify(() => auth.logout()).called(1);
  });
}