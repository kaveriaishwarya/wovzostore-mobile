/// User roles matching backend `AppRoles`.
enum AppRole {
  customer,
  support,
  storeManager,
  admin,
  superAdmin,
}

class AuthRoleHelper {
  static const allowedBusinessRoles = {
    AppRole.support,
    AppRole.storeManager,
    AppRole.admin,
    AppRole.superAdmin,
  };

  static const allowedAnalyticsRoles = {
    AppRole.storeManager,
    AppRole.admin,
    AppRole.superAdmin,
  };

  static const allowedSettingsRoles = {
    AppRole.admin,
    AppRole.superAdmin,
  };

  static const allowedStaffRoles = {
    AppRole.admin,
    AppRole.superAdmin,
  };

  /// Returns true if the provided role is authorized to access Merchant/Business routes.
  static bool canAccessBusiness(AppRole? role) {
    if (role == null) return false;
    return allowedBusinessRoles.contains(role);
  }

  /// Returns true if the provided role is authorized to view Analytics reports.
  static bool canAccessAnalytics(AppRole? role) {
    if (role == null) return false;
    return allowedAnalyticsRoles.contains(role);
  }

  /// Returns true if the provided role is authorized to view/edit Store Settings.
  static bool canAccessSettings(AppRole? role) {
    if (role == null) return false;
    return allowedSettingsRoles.contains(role);
  }

  /// Returns true if the provided role is authorized to view/manage Staff Members.
  static bool canAccessStaff(AppRole? role) {
    if (role == null) return false;
    return allowedStaffRoles.contains(role);
  }

  /// Parses role string from JWT claims.
  static AppRole? fromClaim(String? claim) {
    if (claim == null) return null;
    switch (claim.toLowerCase()) {
      case 'superadmin':
        return AppRole.superAdmin;
      case 'admin':
        return AppRole.admin;
      case 'storemanager':
        return AppRole.storeManager;
      case 'support':
        return AppRole.support;
      case 'customer':
        return AppRole.customer;
      default:
        return null;
    }
  }
}
