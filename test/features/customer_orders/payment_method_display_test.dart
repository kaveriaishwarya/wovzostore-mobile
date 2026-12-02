import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/customer_orders/presentation/utils/order_enum_labels.dart';

void main() {
  group('OrderEnumLabels paymentMethod', () {
    test('maps Online (1 and string) to Online', () {
      expect(OrderEnumLabels.paymentMethod(1), 'Online');
      expect(OrderEnumLabels.paymentMethod('Online'), 'Online');
    });

    test('maps CashOnDelivery (2 and string) to Cash on Delivery', () {
      expect(OrderEnumLabels.paymentMethod(2), 'Cash on Delivery');
      expect(OrderEnumLabels.paymentMethod('CashOnDelivery'), 'Cash on Delivery');
    });

    test('keeps paymentStatus independent of paymentMethod', () {
      expect(OrderEnumLabels.paymentStatus('Paid'), 'Paid');
      expect(OrderEnumLabels.paymentStatus('Failed'), 'Failed');
      expect(OrderEnumLabels.paymentStatus('Pending'), 'Pending');
    });
  });
}
