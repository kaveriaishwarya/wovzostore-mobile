import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../data/datasources/checkout_remote_datasource.dart';
import '../../data/models/customer_address_model.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, this.dataSource});

  final CheckoutRemoteDataSource? dataSource;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late final CheckoutRemoteDataSource _dataSource;
  final TextEditingController _couponController = TextEditingController();

  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isCouponLoading = false;
  String? _errorMessage;
  String? _couponError;

  List<CustomerAddressModel> _addresses = [];
  CustomerAddressModel? _selectedAddress;
  Map<String, dynamic>? _checkoutSession;

  String _paymentMethod = 'Online'; // 'Online' or 'COD'

  @override
  void initState() {
    super.initState();
    _dataSource = widget.dataSource ?? CheckoutRemoteDataSourceImpl(dio: sl<Dio>());
    _loadData();
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final addresses = await _dataSource.getAddresses();
      final session = await _dataSource.getOrCreateCheckout();

      setState(() {
        _addresses = addresses;
        _checkoutSession = session;
        if (addresses.isNotEmpty) {
          _selectedAddress = addresses.firstWhere(
            (a) => a.isDefault,
            orElse: () => addresses.first,
          );
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _addNewAddressDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final line1Ctrl = TextEditingController();
    final line2Ctrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final stateCtrl = TextEditingController();
    final pinCodeCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add New Delivery Address',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name *', border: OutlineInputBorder()),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone Number *', border: OutlineInputBorder()),
                  keyboardType: TextInputType.phone,
                  validator: (v) => v == null || v.trim().length < 10 ? 'Enter valid 10-digit number' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: line1Ctrl,
                  decoration: const InputDecoration(labelText: 'Address Line 1 *', border: OutlineInputBorder()),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: line2Ctrl,
                  decoration: const InputDecoration(labelText: 'Address Line 2 (Optional)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: cityCtrl,
                        decoration: const InputDecoration(labelText: 'City *', border: OutlineInputBorder()),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: stateCtrl,
                        decoration: const InputDecoration(labelText: 'State *', border: OutlineInputBorder()),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: pinCodeCtrl,
                  decoration: const InputDecoration(labelText: 'PIN Code *', border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || v.trim().length < 6 ? 'Enter 6-digit PIN' : null,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      try {
                        final created = await _dataSource.addAddress({
                          'label': 'Delivery',
                          'fullName': nameCtrl.text.trim(),
                          'phoneNumber': phoneCtrl.text.trim(),
                          'line1': line1Ctrl.text.trim(),
                          'line2': line2Ctrl.text.trim().isNotEmpty ? line2Ctrl.text.trim() : null,
                          'city': cityCtrl.text.trim(),
                          'state': stateCtrl.text.trim(),
                          'pinCode': pinCodeCtrl.text.trim(),
                          'country': 'India',
                          'isDefault': true,
                        });
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                        }
                        if (mounted) {
                          setState(() {
                            _addresses.add(created);
                            _selectedAddress = created;
                          });
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to save address: $e'), backgroundColor: Colors.red),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                    child: const Text('Save Address', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  }

  Future<void> _handlePlaceOrder() async {
    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or add a delivery address'), backgroundColor: Colors.orange),
      );
      return;
    }

    if (_checkoutSession == null) return;
    final checkoutId = _checkoutSession!['id'] as String;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      // 1. Update shipping address on checkout session
      await _dataSource.updateShippingAddress(
        checkoutId: checkoutId,
        address: _selectedAddress!,
      );

      // 2. Complete checkout session
      await _dataSource.completeCheckout(checkoutId);

      // 3. Place order
      final orderData = await _dataSource.placeOrder(checkoutId);
      final orderId = orderData['id'] as String? ?? '';
      final orderNumber = orderData['orderNumber'] as String? ?? 'Pending';
      final grandTotal = (orderData['summary']?['grandTotal'] as num?)?.toDouble() ?? 0.0;

      // 4. Handle Payment
      if (_paymentMethod == 'Online') {
        final paymentDto = await _dataSource.initiatePayment(
          orderId: orderId,
          method: 1, // Online
          provider: 2, // Razorpay
        );

        final attempts = paymentDto['attempts'] as List<dynamic>?;
        final latestAttempt = attempts != null && attempts.isNotEmpty ? attempts.last as Map<String, dynamic> : null;
        final gatewayOrderId = latestAttempt?['gatewayOrderId'] as String?;

        if (gatewayOrderId != null && mounted) {
          final paymentId = paymentDto['id'] as String;
          final outcome = await showDialog<String>(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              title: const Text('Development Payment Simulator'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Order: $orderNumber\nPayable: ₹${grandTotal.toStringAsFixed(2)}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop('success'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                    child: const Text('Simulate Success'),
                  ),
                  const SizedBox(height: 6),
                  ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop('fail'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                    child: const Text('Simulate Failure'),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop('cancel'),
                    child: const Text('Simulate Cancel'),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop('pending'),
                    child: const Text('Simulate Pending'),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop('invalid'),
                    child: const Text('Simulate Invalid Signature'),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop('expire'),
                    child: const Text('Simulate Expired Attempt'),
                  ),
                ],
              ),
            ),
          );

          if (outcome == 'fail') {
            try {
              await _dataSource.verifyPayment(
                paymentId: paymentId,
                gatewayOrderId: gatewayOrderId,
                gatewayPaymentId: 'pay_fail_${DateTime.now().millisecondsSinceEpoch}',
                gatewaySignature: 'sig_fail_${DateTime.now().millisecondsSinceEpoch}',
              );
            } catch (_) {}
            setState(() => _isSubmitting = false);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Simulated payment failed. Retry from Order Details.'), backgroundColor: Colors.red),
              );
              context.go('/orders/$orderId');
            }
            return;
          } else if (outcome == 'cancel') {
            await _dataSource.cancelPayment(paymentId);
            setState(() => _isSubmitting = false);
            if (mounted) context.go('/orders/$orderId');
            return;
          } else if (outcome == 'expire') {
            await _dataSource.expirePayment(paymentId);
            setState(() => _isSubmitting = false);
            if (mounted) context.go('/orders/$orderId');
            return;
          } else if (outcome == 'pending') {
            setState(() => _isSubmitting = false);
            if (mounted) context.go('/orders/$orderId');
            return;
          } else if (outcome == 'invalid') {
            try {
              await _dataSource.verifyPayment(
                paymentId: paymentId,
                gatewayOrderId: gatewayOrderId,
                gatewayPaymentId: 'pay_invalid_${DateTime.now().millisecondsSinceEpoch}',
                gatewaySignature: 'invalid_sig',
              );
            } catch (_) {}
            setState(() => _isSubmitting = false);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Invalid payment signature rejected by backend.'), backgroundColor: Colors.red),
              );
              context.go('/orders/$orderId');
            }
            return;
          }

          await _dataSource.verifyPayment(
            paymentId: paymentId,
            gatewayOrderId: gatewayOrderId,
            gatewayPaymentId: 'pay_mock_${DateTime.now().millisecondsSinceEpoch}',
            gatewaySignature: 'sig_mock_${DateTime.now().millisecondsSinceEpoch}',
          );
        } else if (gatewayOrderId != null) {
          await _dataSource.verifyPayment(
            paymentId: paymentDto['id'] as String,
            gatewayOrderId: gatewayOrderId,
            gatewayPaymentId: 'pay_mock_${DateTime.now().millisecondsSinceEpoch}',
            gatewaySignature: 'sig_mock_${DateTime.now().millisecondsSinceEpoch}',
          );
        }
      }

      setState(() => _isSubmitting = false);

      if (mounted) {
        context.go('/checkout/success', extra: {
          'orderId': orderId,
          'orderNumber': orderNumber,
          'total': grandTotal,
          'paymentMethod': _paymentMethod,
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order failed: $_errorMessage'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String _extractCouponError(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final detail = data['detail'] as String?;
        if (detail != null && detail.trim().isNotEmpty) {
          return detail.trim();
        }
        final errors = data['errors'];
        if (errors is Map<String, dynamic>) {
          for (final entry in errors.values) {
            if (entry is List && entry.isNotEmpty) {
              return entry.first.toString();
            }
          }
        }
        final title = data['title'] as String?;
        if (title != null && title.trim().isNotEmpty) {
          return title.trim();
        }
      }
      return 'Unable to apply coupon. Please try again.';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _handleApplyCoupon() async {
    final code = _couponController.text.trim();
    if (code.isEmpty) {
      setState(() => _couponError = 'Please enter a coupon code.');
      return;
    }
    if (code.length > 50) {
      setState(() => _couponError = 'Coupon code must not exceed 50 characters.');
      return;
    }
    final checkoutId = _checkoutSession?['id'] as String?;
    if (checkoutId == null || checkoutId.isEmpty) return;

    setState(() {
      _isCouponLoading = true;
      _couponError = null;
    });

    try {
      final updated = await _dataSource.applyCoupon(
        checkoutId: checkoutId,
        couponCode: code,
      );
      if (!mounted) return;
      setState(() {
        _checkoutSession = updated;
        _couponController.clear();
        _isCouponLoading = false;
      });
      final applied = updated['appliedCouponCode'] as String? ?? code.toUpperCase();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Coupon "$applied" applied!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _couponError = _extractCouponError(e);
        _isCouponLoading = false;
      });
    }
  }

  Future<void> _handleRemoveCoupon() async {
    final checkoutId = _checkoutSession?['id'] as String?;
    if (checkoutId == null || checkoutId.isEmpty) return;

    setState(() {
      _isCouponLoading = true;
      _couponError = null;
    });

    try {
      final updated = await _dataSource.removeCoupon(checkoutId);
      if (!mounted) return;
      setState(() {
        _checkoutSession = updated;
        _isCouponLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Coupon removed')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _couponError = _extractCouponError(e);
        _isCouponLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null && _checkoutSession == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _loadData, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final items = (_checkoutSession?['items'] as List<dynamic>?) ?? [];
    final summary = (_checkoutSession?['summary'] as Map<String, dynamic>?) ?? _checkoutSession;
    final appliedCouponCode = _checkoutSession?['appliedCouponCode'] as String?;
    final subtotal = (summary?['subtotal'] as num?)?.toDouble() ?? 0.0;
    final productSavings = (summary?['discountTotal'] as num?)?.toDouble() ?? 0.0;
    final couponDiscount = (summary?['couponDiscount'] as num?)?.toDouble() ?? 0.0;
    final shippingFee = (summary?['shippingFee'] as num?)?.toDouble() ?? 0.0;
    final taxAmount = (summary?['taxAmount'] as num?)?.toDouble() ?? 0.0;
    final total = (summary?['grandTotal'] as num?)?.toDouble() ?? 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Delivery Address Card
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.location_on, color: Color(0xFF2563EB)),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Delivery Address',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () async {
                                await context.push('/addresses');
                                if (mounted) _loadData();
                              },
                              child: const Text('Manage'),
                            ),
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: _addNewAddressDialog,
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Add New'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    if (_addresses.isEmpty)
                      const Text('No saved addresses. Please add a delivery address.')
                    else ...[
                      DropdownButtonFormField<CustomerAddressModel>(
                        initialValue: _selectedAddress,
                        decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                        items: _addresses.map((a) {
                          return DropdownMenuItem(
                            value: a,
                            child: Text('${a.label}: ${a.fullName} (${a.city})', overflow: TextOverflow.ellipsis),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() => _selectedAddress = val);
                        },
                      ),
                      if (_selectedAddress != null) ...[
                        const SizedBox(height: 12),
                        Text(_selectedAddress!.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(_selectedAddress!.phoneNumber, style: TextStyle(color: Colors.grey.shade700)),
                        Text(_selectedAddress!.formattedAddress, style: TextStyle(color: Colors.grey.shade700)),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Payment Method Card
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.payment, color: Color(0xFF2563EB)),
                        SizedBox(width: 8),
                        Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const Divider(height: 20),
                    // ignore: deprecated_member_use
                    RadioListTile<String>(
                      value: 'Online',
                      // ignore: deprecated_member_use
                      groupValue: _paymentMethod,
                      title: const Text('Online Payment (Razorpay / UPI / Cards)'),
                      subtitle: const Text('Fast & secure payment gateway'),
                      // ignore: deprecated_member_use
                      onChanged: (val) => setState(() => _paymentMethod = val!),
                    ),
                    // ignore: deprecated_member_use
                    RadioListTile<String>(
                      value: 'COD',
                      // ignore: deprecated_member_use
                      groupValue: _paymentMethod,
                      title: const Text('Cash on Delivery (COD)'),
                      subtitle: const Text('Pay with cash when package arrives'),
                      // ignore: deprecated_member_use
                      onChanged: (val) => setState(() => _paymentMethod = val!),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Order Items Summary Card
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Order Items', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('${items.length} items', style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
                    const Divider(height: 20),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const Divider(height: 16),
                      itemBuilder: (context, idx) {
                        final it = items[idx];
                        return Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(it['productName'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                                  if (it['variantName'] != null && (it['variantName'] as String).isNotEmpty)
                                    Text(it['variantName'], style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                  Text('Qty: ${it['quantity']}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                ],
                              ),
                            ),
                            Text('₹${((it['lineTotal'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        );
                      },
                    ),
                    const Divider(height: 24),
                    const Text(
                      'Promo / Coupon Code',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    if (appliedCouponCode != null && appliedCouponCode.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          border: Border.all(color: Colors.green.shade200),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.local_offer_outlined, size: 18, color: Colors.green),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Applied: $appliedCouponCode',
                                style: TextStyle(
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: (_isCouponLoading || _isSubmitting) ? null : _handleRemoveCoupon,
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red.shade700,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(_isCouponLoading ? 'Removing...' : 'Remove'),
                            ),
                          ],
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _couponController,
                              enabled: !_isCouponLoading && !_isSubmitting,
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(
                                hintText: 'Enter coupon code',
                                border: OutlineInputBorder(),
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                              onSubmitted: (_) => _handleApplyCoupon(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 40,
                            child: ElevatedButton(
                              onPressed: (_isCouponLoading || _isSubmitting) ? null : _handleApplyCoupon,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF111827),
                                foregroundColor: Colors.white,
                              ),
                              child: _isCouponLoading
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Text('Apply'),
                            ),
                          ),
                        ],
                      ),
                    if (_couponError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _couponError!,
                        style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                      ),
                    ],
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Subtotal', style: TextStyle(color: Colors.grey.shade700)),
                        Text('₹${subtotal.toStringAsFixed(2)}'),
                      ],
                    ),
                    if (productSavings > 0) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Product Savings (Included)', style: TextStyle(color: Colors.green)),
                          Text('₹${productSavings.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green)),
                        ],
                      ),
                    ],
                    if (couponDiscount > 0) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            appliedCouponCode != null && appliedCouponCode.isNotEmpty
                                ? 'Coupon Discount ($appliedCouponCode)'
                                : 'Coupon Discount',
                            style: const TextStyle(color: Colors.green),
                          ),
                          Text('-₹${couponDiscount.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green)),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Shipping Fee', style: TextStyle(color: Colors.grey.shade700)),
                        Text(shippingFee == 0 ? 'Free' : '₹${shippingFee.toStringAsFixed(2)}'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tax', style: TextStyle(color: Colors.grey.shade700)),
                        Text('₹${taxAmount.toStringAsFixed(2)}'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('₹${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E40AF))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              offset: const Offset(0, -3),
              blurRadius: 8,
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _handlePlaceOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: _isSubmitting
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text('Place Order • ₹${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ),
    );
  }
}
