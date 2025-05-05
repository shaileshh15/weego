import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';

/// Extension to provide user role and school ID functionality for bloc classes
extension UserRoleExtension<Event, State> on Bloc<Event, State> {
  /// Get the current user role using the provided UserRoleUseCase
  UserRole getUserRole(UserRoleUseCase roleUseCase) {
    return roleUseCase.execute(UserRoleInput()).role;
  }

  /// Get the appropriate school ID based on user role
  int? getSchoolId(UserRoleUseCase roleUseCase) {
    final role = getUserRole(roleUseCase);
    print("User Role $role");
    switch (role) {
      case UserRole.admin:
      case UserRole.parent:
      case UserRole.driver:
        return 2;
      case UserRole.schoolAdmin:
        return null;
    }
  }
}
