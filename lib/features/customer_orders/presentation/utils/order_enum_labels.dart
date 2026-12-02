/// Maps backend integer or string enum values for orders and payments
/// into human-readable display labels.
class OrderEnumLabels {
  const OrderEnumLabels._();

  static String orderStatus(dynamic raw) {
    final normalized = _normalize(raw);
    switch (normalized) {
      case '0':
      case 'pending':
        return 'Pending';
      case '1':
      case 'placed':
        return 'Placed';
      case '2':
      case 'confirmed':
        return 'Confirmed';
      case '3':
      case 'packed':
        return 'Packed';
      case '4':
      case 'shipped':
        return 'Shipped';
      case '5':
      case 'outfordelivery':
        return 'Out for Delivery';
      case '6':
      case 'delivered':
        return 'Delivered';
      case '7':
      case 'processing':
        return 'Processing';
      case '10':
      case 'cancelled':
        return 'Cancelled';
      case '20':
      case 'returnrequested':
        return 'Return Requested';
      case '21':
      case 'returnapproved':
        return 'Return Approved';
      case '22':
      case 'returned':
        return 'Returned';
      case '30':
      case 'refundinitiated':
        return 'Refund Initiated';
      case '31':
      case 'refunded':
        return 'Refunded';
      default:
        return _fallback(raw, 'Pending');
    }
  }

  static String paymentStatus(dynamic raw) {
    final normalized = _normalize(raw);
    switch (normalized) {
      case '1':
      case 'pending':
        return 'Pending';
      case '2':
      case 'paid':
        return 'Paid';
      case '3':
      case 'failed':
        return 'Failed';
      case '4':
      case 'refunded':
        return 'Refunded';
      case '5':
      case 'partiallyrefunded':
        return 'Partially Refunded';
      case '6':
      case 'authorized':
        return 'Authorized';
      case '7':
      case 'captured':
        return 'Captured';
      case '8':
      case 'cancelled':
        return 'Cancelled';
      case '9':
      case 'refundpending':
        return 'Refund Pending';
      case '10':
      case 'expired':
        return 'Expired';
      default:
        return _fallback(raw, 'Pending');
    }
  }

  static String paymentMethod(dynamic raw) {
    final normalized = _normalize(raw);
    switch (normalized) {
      case '1':
      case 'online':
        return 'Online';
      case '2':
      case 'cashondelivery':
      case 'cod':
        return 'Cash on Delivery';
      case '3':
      case 'card':
        return 'Card';
      case '4':
      case 'upi':
        return 'UPI';
      case '5':
      case 'netbanking':
        return 'Net Banking';
      case '6':
      case 'wallet':
        return 'Wallet';
      default:
        return _fallback(raw, 'N/A');
    }
  }

  static String shipmentStatus(dynamic raw) {
    final normalized = _normalize(raw);
    switch (normalized) {
      case '0':
      case 'pending':
        return 'Pending';
      case '1':
      case 'packed':
        return 'Packed';
      case '2':
      case 'readyfordispatch':
        return 'Ready for Dispatch';
      case '3':
      case 'shipped':
        return 'Shipped';
      case '4':
      case 'intransit':
        return 'In Transit';
      case '5':
      case 'outfordelivery':
        return 'Out for Delivery';
      case '6':
      case 'delivered':
        return 'Delivered';
      case '7':
      case 'faileddelivery':
        return 'Failed Delivery';
      case '8':
      case 'returned':
        return 'Returned';
      case '9':
      case 'cancelled':
        return 'Cancelled';
      default:
        return _fallback(raw, 'Pending');
    }
  }

  static String returnStatus(dynamic raw) {
    final normalized = _normalize(raw);
    switch (normalized) {
      case '1':
      case 'requested':
      case 'pending':
      case 'returnrequested':
        return 'Requested';
      case '2':
      case 'approved':
        return 'Approved';
      case '3':
      case 'rejected':
        return 'Rejected';
      case '4':
      case 'received':
        return 'Received';
      case '5':
      case 'refundpending':
        return 'Refund Pending';
      case '6':
      case 'refunded':
        return 'Refunded';
      case '7':
      case 'cancelled':
        return 'Cancelled';
      default:
        return _fallback(raw, 'Requested');
    }
  }

  static String refundStatus(dynamic raw) {
    final normalized = _normalize(raw);
    switch (normalized) {
      case '0':
      case 'none':
        return 'None';
      case '1':
      case 'pending':
        return 'Pending';
      case '2':
      case 'completed':
        return 'Completed';
      case '3':
      case 'failed':
        return 'Failed';
      default:
        return _fallback(raw, 'Pending');
    }
  }

  static String _normalize(dynamic raw) {
    if (raw == null) return '';
    return raw.toString().trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
  }

  static String _fallback(dynamic raw, String defaultValue) {
    final text = raw?.toString().trim() ?? '';
    return text.isEmpty ? defaultValue : text;
  }
}
