import '../../data/models/notification_model.dart';

class NotificationNavigator {
  /// Resolves a backend notification's `actionUrl` / `referenceType` / `referenceId`
  /// to a supported Merchant Mobile `GoRouter` route, or `null` when the target
  /// screen is not available in the mobile app.
  static String? resolveRoute(NotificationModel notification) {
    final actionUrl = notification.actionUrl?.trim();
    if (actionUrl != null && actionUrl.isNotEmpty) {
      if (_isSupportedMobileRoute(actionUrl)) {
        return actionUrl;
      }
    }

    final refType = notification.referenceType?.toLowerCase();
    final refId = notification.referenceId;
    switch (refType) {
      case 'order':
        return (refId != null && refId.isNotEmpty)
            ? '/business/orders/$refId'
            : '/business/orders';
      case 'return':
        return (refId != null && refId.isNotEmpty)
            ? '/business/returns/$refId'
            : '/business/returns';
      case 'inventory':
        return '/business/analytics/inventory';
      case 'product':
        return '/business/products';
      case 'customer':
        return (refId != null && refId.isNotEmpty)
            ? '/business/customers/$refId'
            : '/business/customers';
      case 'supportticket':
        return (refId != null && refId.isNotEmpty)
            ? '/business/support/$refId'
            : '/business/support';
      case 'review':
      default:
        return null;
    }
  }

  static bool _isSupportedMobileRoute(String path) {
    if (path == '/business/dashboard' ||
        path == '/business/orders' ||
        path == '/business/returns' ||
        path == '/business/support' ||
        path == '/business/products' ||
        path == '/business/customers' ||
        path == '/business/analytics' ||
        path == '/business/analytics/inventory' ||
        path == '/business/settings' ||
        path == '/business/staff') {
      return true;
    }

    final orderDetail = RegExp(r'^/business/orders/[^/]+$');
    final returnDetail = RegExp(r'^/business/returns/[^/]+$');
    final supportDetail = RegExp(r'^/business/support/[^/]+$');
    final customerDetail = RegExp(r'^/business/customers/[^/]+$');
    return orderDetail.hasMatch(path) ||
        returnDetail.hasMatch(path) ||
        supportDetail.hasMatch(path) ||
        customerDetail.hasMatch(path);
  }
}
