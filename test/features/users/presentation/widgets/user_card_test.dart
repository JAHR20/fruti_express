import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/theme/app_colors_extension.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/widgets/user_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

class _MockBranchCubit extends Mock implements BranchCubit {}

void main() {
  late List<bool> statusCalls;
  late List<(UserRole, String?)> roleCalls;
  late List<String> deactivateCalls;

  final admin = buildAppUser(id: 'a1', role: UserRole.admin);
  final otherAdmin = buildAppUser(id: 'a2', role: UserRole.admin);
  final manager = buildAppUser(
    id: 'm1',
    role: UserRole.manager,
    branchId: 'b1',
  );
  final otherManager = buildAppUser(
    id: 'm2',
    role: UserRole.manager,
    branchId: 'b1',
  );
  final courier = buildAppUser(
    id: 'd1',
    role: UserRole.deliveryPerson,
    branchId: 'b1',
  );
  final customer = buildAppUser(id: 'c1');

  setUp(() {
    statusCalls = [];
    roleCalls = [];
    deactivateCalls = [];
  });

  // RoleBadge exige la extensión de colores en el tema.
  final theme = ThemeData(
    extensions: const <ThemeExtension<dynamic>>[
      AppColorsExtension(logistics: Color(0xFF2196F3)),
    ],
  );

  Future<void> pumpCard(
    WidgetTester tester, {
    required AppUser current,
    required AppUser target,
    bool isProcessing = false,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: UserCard(
            targetUser: target,
            currentUser: current,
            branchCubit: _MockBranchCubit(),
            isProcessing: isProcessing,
            onStatusChanged: statusCalls.add,
            onRoleChanged: (role, branchId) => roleCalls.add((role, branchId)),
            onDeactivateCustomer: deactivateCalls.add,
          ),
        ),
      ),
    );
  }

  final deactivateButton = find.text('Desactivar');
  final dialog = find.byType(AlertDialog);
  final dialogConfirm = find.descendant(
    of: dialog,
    matching: find.byType(FilledButton),
  );

  group('datos de la tarjeta', () {
    testWidgets('muestra el nombre y el correo', (tester) async {
      await pumpCard(tester, current: admin, target: customer);

      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('c1@correo.com'), findsOneWidget);
    });

    const badges = {
      UserRole.admin: 'ADMIN',
      UserRole.manager: 'ENCARGADO',
      UserRole.deliveryPerson: 'REPARTIDOR',
      UserRole.customer: 'CLIENTE',
    };
    for (final entry in badges.entries) {
      testWidgets('la insignia de ${entry.key.name} dice ${entry.value}', (
        tester,
      ) async {
        await pumpCard(
          tester,
          current: admin,
          target: buildAppUser(id: 'x1', role: entry.key),
        );

        expect(find.text(entry.value), findsOneWidget);
      });
    }
  });

  group('admin', () {
    testWidgets('ve el interruptor y el menú de rol de otro usuario', (
      tester,
    ) async {
      await pumpCard(tester, current: admin, target: customer);

      expect(find.byType(Switch), findsOneWidget);
      expect(find.byTooltip('Cambiar Rol'), findsOneWidget);
      expect(deactivateButton, findsNothing);
    });

    testWidgets('no tiene controles sobre su propia tarjeta', (tester) async {
      await pumpCard(tester, current: admin, target: admin);

      expect(find.byType(Switch), findsNothing);
      expect(find.byTooltip('Cambiar Rol'), findsNothing);
      expect(deactivateButton, findsNothing);
    });

    testWidgets('el interruptor refleja el estado del usuario', (
      tester,
    ) async {
      await pumpCard(
        tester,
        current: admin,
        target: customer.copyWith(active: false),
      );

      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    });

    testWidgets('el interruptor avisa el nuevo estado', (tester) async {
      await pumpCard(tester, current: admin, target: customer);

      await tester.tap(find.byType(Switch));
      await tester.pump();

      expect(statusCalls, [false]);
    });

    const roleOptions = {
      'Hacer Admin': UserRole.admin,
      'Cambiar a Cliente': UserRole.customer,
    };
    for (final entry in roleOptions.entries) {
      testWidgets('"${entry.key}" avisa el rol sin pedir sucursal', (
        tester,
      ) async {
        await pumpCard(tester, current: admin, target: otherManager);

        await tester.tap(find.byTooltip('Cambiar Rol'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(entry.key));
        await tester.pumpAndSettle();

        expect(roleCalls, [(entry.value, null)]);
      });
    }
  });

  group('encargado', () {
    testWidgets('ve el botón Desactivar en un cliente activo', (tester) async {
      await pumpCard(tester, current: manager, target: customer);

      expect(deactivateButton, findsOneWidget);
      expect(find.byType(Switch), findsNothing);
      expect(find.byTooltip('Cambiar Rol'), findsNothing);
    });

    for (final target in [courier, otherManager, otherAdmin]) {
      testWidgets('no ve controles sobre un ${target.role.name}', (
        tester,
      ) async {
        await pumpCard(tester, current: manager, target: target);

        expect(deactivateButton, findsNothing);
        expect(find.byType(Switch), findsNothing);
        expect(find.byTooltip('Cambiar Rol'), findsNothing);
        expect(find.text('Desactivado'), findsNothing);
      });
    }

    testWidgets('un cliente desactivado muestra la etiqueta y no el botón', (
      tester,
    ) async {
      await pumpCard(
        tester,
        current: manager,
        target: customer.copyWith(active: false),
      );

      expect(find.text('Desactivado'), findsOneWidget);
      expect(deactivateButton, findsNothing);
    });

    testWidgets('un cliente activo no muestra la etiqueta', (tester) async {
      await pumpCard(tester, current: manager, target: customer);

      expect(find.text('Desactivado'), findsNothing);
    });
  });

  group('diálogo de desactivar cliente', () {
    testWidgets('el botón Desactivar abre el diálogo', (tester) async {
      await pumpCard(tester, current: manager, target: customer);

      await tester.tap(deactivateButton);
      await tester.pumpAndSettle();

      expect(dialog, findsOneWidget);
      expect(find.text('Desactivar cliente'), findsOneWidget);
    });

    testWidgets('sin motivo, el botón de confirmar está desactivado', (
      tester,
    ) async {
      await pumpCard(tester, current: manager, target: customer);
      await tester.tap(deactivateButton);
      await tester.pumpAndSettle();

      expect(tester.widget<FilledButton>(dialogConfirm).onPressed, isNull);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();

      expect(tester.widget<FilledButton>(dialogConfirm).onPressed, isNull);
    });

    testWidgets('con motivo, confirmar lo envía sin espacios sobrantes', (
      tester,
    ) async {
      await pumpCard(tester, current: manager, target: customer);
      await tester.tap(deactivateButton);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '  Cancela sin avisar  ');
      await tester.pump();
      expect(tester.widget<FilledButton>(dialogConfirm).onPressed, isNotNull);

      await tester.tap(dialogConfirm);
      await tester.pumpAndSettle();

      expect(deactivateCalls, ['Cancela sin avisar']);
      expect(dialog, findsNothing);
    });

    testWidgets('cancelar cierra el diálogo y no desactiva', (tester) async {
      await pumpCard(tester, current: manager, target: customer);
      await tester.tap(deactivateButton);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Motivo escrito');
      await tester.pump();

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(dialog, findsNothing);
      expect(deactivateCalls, isEmpty);
    });
  });

  group('otros casos', () {
    testWidgets('mientras procesa muestra el indicador y oculta los controles', (
      tester,
    ) async {
      await pumpCard(
        tester,
        current: admin,
        target: customer,
        isProcessing: true,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(Switch), findsNothing);
      expect(find.byTooltip('Cambiar Rol'), findsNothing);
    });

    testWidgets('procesando también oculta el botón del encargado', (
      tester,
    ) async {
      await pumpCard(
        tester,
        current: manager,
        target: customer,
        isProcessing: true,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(deactivateButton, findsNothing);
    });

    testWidgets('un cliente no tiene controles sobre otro usuario', (
      tester,
    ) async {
      await pumpCard(
        tester,
        current: customer,
        target: buildAppUser(id: 'c2'),
      );

      expect(find.byType(Switch), findsNothing);
      expect(deactivateButton, findsNothing);
      expect(find.byTooltip('Cambiar Rol'), findsNothing);
    });
  });
}