import 'package:injectable/injectable.dart';

enum AppRole { admin, manager, staff }

@lazySingleton
class PermissionManager {
  bool canAccessAdminDashboard(AppRole role) {
    return role == AppRole.admin || role == AppRole.manager;
  }

  bool canEditStaff(AppRole role) {
    return role == AppRole.admin;
  }

  bool canDeleteCustomer(AppRole role) {
    return role == AppRole.admin || role == AppRole.manager;
  }

  bool canViewRevenue(AppRole role) {
    return role != AppRole.staff;
  }
}
