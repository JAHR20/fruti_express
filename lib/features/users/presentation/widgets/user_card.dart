import 'package:fruti_express_jahr_admin/features/users/presentation/widgets/deactivate_customer_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/extensions/profile_permissions_extension.dart';
import 'branch_dialog.dart';
import 'role_badge.dart';

class UserCard extends StatelessWidget {
  final AppUser targetUser;
  final AppUser currentUser;
  final BranchCubit branchCubit;
  final bool isProcessing;

  final Function(bool) onStatusChanged;
  final Function(UserRole, String?) onRoleChanged;
  final Function(String) onDeactivateCustomer;

  const UserCard({
    super.key,
    required this.targetUser,
    required this.currentUser,
    required this.branchCubit,
    this.isProcessing = false,
    required this.onStatusChanged,
    required this.onRoleChanged,
    required this.onDeactivateCustomer,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Solo el admin cambia roles y estados, y nunca los de su propia cuenta.
    final canManage = currentUser.isAdmin && currentUser.id != targetUser.id;
    final canDeactivateCustomer =
        currentUser.canDeactivateCustomer(targetUser) && targetUser.active;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      color: colorScheme.surface,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 48,
            height: 48,
            color: colorScheme.surfaceContainerHighest,
            child:
                targetUser.profile.avatarUrl != null &&
                    targetUser.profile.avatarUrl!.isNotEmpty
                ? Image.network(
                    targetUser.profile.avatarUrl!,
                    fit: BoxFit.cover,
                  )
                : Icon(Icons.person, color: colorScheme.onSurfaceVariant),
          ),
        ),
        title: Text(
          targetUser.profile.firstName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              targetUser.email,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            RoleBadge(role: targetUser.role),
          ],
        ),
        trailing: isProcessing
            ? SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: colorScheme.secondary,
                  ),
                ),
              )
            : canManage
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    activeTrackColor: colorScheme.primaryFixedDim,
                    value: targetUser.active,
                    activeThumbColor: colorScheme.primary,
                    onChanged: onStatusChanged,
                  ),
                  PopupMenuButton<UserRole>(
                    icon: Icon(
                      Icons.shield_outlined,
                      size: 30,
                      color: colorScheme.secondaryContainer,
                    ),
                    tooltip: 'Cambiar Rol',
                    onSelected: (UserRole newRole) async {
                      if (newRole == UserRole.manager ||
                          newRole == UserRole.deliveryPerson) {
                        final String? selectedBranchId =
                            await showDialog<String>(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => BranchDialog(
                                role: newRole,
                                branchCubit: branchCubit,
                                currentUser: currentUser,
                              ),
                            );

                        if (selectedBranchId == null) return;
                        if (!context.mounted) return;

                        onRoleChanged(newRole, selectedBranchId);
                      } else {
                        onRoleChanged(newRole, null);
                      }
                    },
                    itemBuilder: (BuildContext context) => const [
                      PopupMenuItem(
                        value: UserRole.admin,
                        child: Text('Hacer Admin'),
                      ),
                      PopupMenuItem(
                        value: UserRole.manager,
                        child: Text('Hacer Encargado'),
                      ),
                      PopupMenuItem(
                        value: UserRole.deliveryPerson,
                        child: Text('Asignar Repartidor'),
                      ),
                      PopupMenuItem(
                        value: UserRole.customer,
                        child: Text('Cambiar a Cliente'),
                      ),
                    ],
                  ),
                ],
              )
            : canDeactivateCustomer
            ? OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  backgroundColor: colorScheme.errorContainer.withValues(
                    alpha: 0.25,
                  ),
                  side: BorderSide(
                    color: colorScheme.error.withValues(alpha: 0.6),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.block, size: 16),
                label: const Text(
                  'Desactivar',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                onPressed: () async {
                  final reason = await showDialog<String>(
                    context: context,
                    builder: (_) => const DeactivateCustomerDialog(),
                  );
                  if (reason == null) return;
                  if (!context.mounted) return;
                  onDeactivateCustomer(reason);
                },
              )
            : !targetUser.active
            ? Text('Desactivado', style: TextStyle(color: colorScheme.error))
            : null,
      ),
    );
  }
}
