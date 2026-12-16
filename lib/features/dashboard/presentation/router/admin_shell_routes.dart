import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_state.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/presentation/cubits/dashboard_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/extensions/profile_permissions_extension.dart';
import 'package:go_router/go_router.dart';
import '../pages/admin_shell_page.dart';
import '../pages/admin_dashboard_page.dart';

abstract class AdminShellRoutes {
  static const String dashboardPath = '/dashboard';
  static const String dashboardName = 'admin-dashboard';

  static RouteBase buildRoute(List<RouteBase> childRoutes) {
    return ShellRoute(
      builder: (context, state, child) {
        return AdminShellPage(child: child);
      },
      routes: [
        GoRoute(
          path: dashboardPath,
          name: dashboardName,
                    builder: (context, state) {
            final user = (sl<AuthCubit>().state as AuthAuthenticated).user;
            return MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => sl<DashboardCubit>()),
                if (user.isAdmin) BlocProvider(create: (_) => sl<BranchCubit>()),
              ],
              child: AdminDashboardPage(currentUser: user),
            );
          },
        ),
        ...childRoutes, 
      ],
    );
  }
}