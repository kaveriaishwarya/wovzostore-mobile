import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../../data/models/promotion_model.dart';
import '../bloc/merchant_promotion_detail_cubit.dart';
import '../bloc/merchant_promotion_detail_state.dart';
import '../bloc/merchant_promotions_cubit.dart';

class MerchantPromotionFormScreen extends StatefulWidget {
  final String? promotionId;
  final bool couponsOnly;
  final MerchantPromotionDetailCubit? cubit;
  final MerchantPromotionsCubit? listCubit;
  final void Function(String id)? onSaved;

  const MerchantPromotionFormScreen({
    super.key,
    this.promotionId,
    this.couponsOnly = false,
    this.cubit,
    this.listCubit,
    this.onSaved,
  });

  @override
  State<MerchantPromotionFormScreen> createState() =>
      _MerchantPromotionFormScreenState();
}

class _MerchantPromotionFormScreenState
    extends State<MerchantPromotionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final MerchantPromotionDetailCubit _cubit;

  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _discountValueController = TextEditingController();
  final _minOrderController = TextEditingController(text: '0');
  final _maxDiscountController = TextEditingController();
  final _usageLimitController = TextEditingController();
  final _priorityController = TextEditingController(text: '0');
  final _customerGroupsController = TextEditingController();

  late PromotionType _promotionType;
  DiscountType _discountType = DiscountType.percentage;
  DateTime? _startsAt;
  DateTime? _endsAt;
  bool _stackable = false;
  bool _activateImmediately = false;
  bool _isInitialized = false;
  int _existingUsageCount = 0;

  bool get isEditMode => widget.promotionId != null;

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubit ?? sl<MerchantPromotionDetailCubit>();
    _promotionType = widget.couponsOnly
        ? PromotionType.couponCode
        : PromotionType.automatic;

    if (isEditMode) {
      _cubit.loadPromotion(widget.promotionId!);
    } else {
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _discountValueController.dispose();
    _minOrderController.dispose();
    _maxDiscountController.dispose();
    _usageLimitController.dispose();
    _priorityController.dispose();
    _customerGroupsController.dispose();
    super.dispose();
  }

  void _populateFromModel(PromotionModel promo) {
    if (_isInitialized) return;
    _isInitialized = true;
    _codeController.text = promo.promotionCode;
    _nameController.text = promo.name;
    _descriptionController.text = promo.description ?? '';
    _promotionType = promo.promotionType;
    _discountType = promo.discountType;
    _discountValueController.text = promo.discountValue.toString();
    _minOrderController.text = promo.minimumOrderAmount.toString();
    _maxDiscountController.text =
        promo.maximumDiscountAmount?.toString() ?? '';
    _usageLimitController.text = promo.usageLimit?.toString() ?? '';
    _priorityController.text = promo.priority.toString();
    _customerGroupsController.text =
        promo.applicableCustomerGroups.join(', ');
    _startsAt = promo.startsAtUtc?.toLocal();
    _endsAt = promo.endsAtUtc?.toLocal();
    _stackable = promo.stackable;
    _existingUsageCount = promo.usageCount;
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final initial =
        (isStart ? _startsAt : _endsAt) ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;

    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _startsAt = combined;
      } else {
        _endsAt = combined;
      }
    });
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return 'Not set';
    return DateFormat('MMM d, y • hh:mm a').format(dt);
  }

  void _refreshListIfRegistered() {
    if (widget.listCubit != null) {
      widget.listCubit!.loadPromotions();
    } else if (sl.isRegistered<MerchantPromotionsCubit>()) {
      sl<MerchantPromotionsCubit>().loadPromotions();
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_startsAt != null && _endsAt != null && _endsAt!.isBefore(_startsAt!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End date & time cannot be earlier than start date & time.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final minOrder = double.tryParse(_minOrderController.text.trim()) ?? 0;
    final maxDiscount = _maxDiscountController.text.trim().isEmpty
        ? null
        : double.tryParse(_maxDiscountController.text.trim());
    final usageLimit = _usageLimitController.text.trim().isEmpty
        ? null
        : int.tryParse(_usageLimitController.text.trim());
    final priority = int.tryParse(_priorityController.text.trim()) ?? 0;

    if (isEditMode) {
      final ok = await _cubit.updatePromotion(
        widget.promotionId!,
        UpdatePromotionRequest(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          minimumOrderAmount: minOrder,
          maximumDiscountAmount: maxDiscount,
          usageLimit: usageLimit,
          startsAtUtc: _startsAt?.toUtc(),
          endsAtUtc: _endsAt?.toUtc(),
          priority: priority,
          stackable: _stackable,
        ),
      );
      if (ok && mounted) {
        _refreshListIfRegistered();
        if (widget.onSaved != null) {
          widget.onSaved!(widget.promotionId!);
        } else {
          Navigator.of(context).pop();
        }
      }
    } else {
      final discountVal = _discountType == DiscountType.freeShipping
          ? 0.0
          : double.tryParse(_discountValueController.text.trim()) ?? 0.0;
      final groups = _customerGroupsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final newId = await _cubit.createPromotion(
        CreatePromotionRequest(
          promotionCode: _codeController.text.trim().toUpperCase(),
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          promotionType: _promotionType,
          discountType: _discountType,
          discountValue: discountVal,
          maximumDiscountAmount:
              _discountType == DiscountType.percentage ? maxDiscount : null,
          minimumOrderAmount: minOrder,
          usageLimit: usageLimit,
          startsAtUtc: _startsAt?.toUtc(),
          endsAtUtc: _endsAt?.toUtc(),
          priority: priority,
          stackable: _stackable,
          applicableCustomerGroups: groups.isEmpty ? null : groups,
        ),
        activateImmediately: _activateImmediately,
      );

      if (newId != null && mounted) {
        _refreshListIfRegistered();
        if (widget.onSaved != null) {
          widget.onSaved!(newId);
        } else {
          Navigator.of(context).pop();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final entityLabel = widget.couponsOnly ? 'Coupon' : 'Promotion';
    final title = isEditMode ? 'Edit $entityLabel' : 'Create $entityLabel';

    return BlocProvider<MerchantPromotionDetailCubit>.value(
      value: _cubit,
      child: BlocConsumer<MerchantPromotionDetailCubit,
          MerchantPromotionDetailState>(
        listener: (context, state) {
          if (state.promotion != null && isEditMode) {
            setState(() => _populateFromModel(state.promotion!));
          }
        },
        builder: (context, state) {
          if (isEditMode && state.isLoading && !_isInitialized) {
            return Scaffold(
              appBar: AppBar(title: Text(title)),
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  if (state.errorMessage != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(
                        state.errorMessage!,
                        style: const TextStyle(color: Color(0xFFB91C1C)),
                      ),
                    ),
                  TextFormField(
                    controller: _codeController,
                    enabled: !isEditMode,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: '${widget.couponsOnly ? 'Coupon' : 'Promotion'} Code *',
                      hintText: 'e.g. SAVE20',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if (isEditMode) return null;
                      final trimmed = (val ?? '').trim().toUpperCase();
                      if (trimmed.isEmpty) return 'Code is required.';
                      if (trimmed.length > 50) {
                        return 'Code must not exceed 50 characters.';
                      }
                      if (!RegExp(r'^[A-Z0-9_-]+$').hasMatch(trimmed)) {
                        return 'Use only letters, numbers, hyphens, and underscores.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  if (!widget.couponsOnly) ...[
                    DropdownButtonFormField<PromotionType>(
                      initialValue: _promotionType,
                      decoration: const InputDecoration(
                        labelText: 'Promotion Type *',
                        border: OutlineInputBorder(),
                      ),
                      items: PromotionType.values
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text(t.label),
                              ))
                          .toList(),
                      onChanged: isEditMode
                          ? null
                          : (val) {
                              if (val != null) {
                                setState(() => _promotionType = val);
                              }
                            },
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name *',
                      hintText: 'e.g. Festive Sale 20%',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      final trimmed = (val ?? '').trim();
                      if (trimmed.isEmpty) return 'Name is required.';
                      if (trimmed.length > 150) {
                        return 'Name must not exceed 150 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if ((val ?? '').length > 500) {
                        return 'Description must not exceed 500 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  if (!isEditMode) ...[
                    DropdownButtonFormField<DiscountType>(
                      initialValue: _discountType,
                      decoration: const InputDecoration(
                        labelText: 'Discount Type *',
                        border: OutlineInputBorder(),
                      ),
                      items: DiscountType.values
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(d.label),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _discountType = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    if (_discountType != DiscountType.freeShipping) ...[
                      TextFormField(
                        controller: _discountValueController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: _discountType == DiscountType.percentage
                              ? 'Discount Percentage (%) *'
                              : 'Flat Discount Amount (\u20B9) *',
                          prefixText: _discountType == DiscountType.flat
                              ? '\u20B9 '
                              : null,
                          suffixText: _discountType == DiscountType.percentage
                              ? '%'
                              : null,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (val) {
                          if (_discountType == DiscountType.freeShipping) {
                            return null;
                          }
                          final parsed = double.tryParse((val ?? '').trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Discount value must be greater than 0.';
                          }
                          if (_discountType == DiscountType.percentage &&
                              parsed > 100) {
                            return 'Percentage discount cannot exceed 100%.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _minOrderController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Min Order (\u20B9)',
                            prefixText: '\u20B9 ',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            final parsed =
                                double.tryParse((val ?? '').trim());
                            if (parsed == null || parsed < 0) {
                              return 'Cannot be negative.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _maxDiscountController,
                          enabled: _discountType == DiscountType.percentage,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Max Cap (\u20B9)',
                            prefixText: '\u20B9 ',
                            hintText: 'No cap',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if ((val ?? '').trim().isEmpty) return null;
                            final parsed =
                                double.tryParse(val!.trim());
                            if (parsed == null || parsed < 0) {
                              return 'Cannot be negative.';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _usageLimitController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Total Usage Limit',
                            hintText: 'Unlimited',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if ((val ?? '').trim().isEmpty) return null;
                            final parsed = int.tryParse(val!.trim());
                            if (parsed == null || parsed < 1) {
                              return 'Must be at least 1.';
                            }
                            if (isEditMode && parsed < _existingUsageCount) {
                              return 'Cannot be < $_existingUsageCount.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _priorityController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Priority',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (int.tryParse((val ?? '').trim()) == null) {
                              return 'Enter an integer.';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Start Date & Time'),
                    subtitle: Text(_formatDateTime(_startsAt)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_startsAt != null)
                          IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _startsAt = null),
                          ),
                        IconButton(
                          icon: const Icon(Icons.calendar_today_outlined),
                          onPressed: () => _pickDateTime(isStart: true),
                        ),
                      ],
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('End Date & Time'),
                    subtitle: Text(_formatDateTime(_endsAt)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_endsAt != null)
                          IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _endsAt = null),
                          ),
                        IconButton(
                          icon: const Icon(Icons.calendar_today_outlined),
                          onPressed: () => _pickDateTime(isStart: false),
                        ),
                      ],
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Stackable'),
                    subtitle: const Text('Allow combining with other promotions'),
                    value: _stackable,
                    onChanged: (val) => setState(() => _stackable = val),
                  ),
                  if (!isEditMode) ...[
                    TextFormField(
                      controller: _customerGroupsController,
                      decoration: const InputDecoration(
                        labelText: 'Customer Groups (comma-separated)',
                        hintText: 'e.g. VIP, LoyalCustomers',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Activate Immediately'),
                      subtitle: const Text(
                        'If off, created as Draft and can be activated later',
                      ),
                      value: _activateImmediately,
                      onChanged: (val) =>
                          setState(() => _activateImmediately = val),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: state.isSubmitting ? null : _submit,
                      child: state.isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(isEditMode
                              ? 'Save Changes'
                              : 'Create $entityLabel'),
                    ),
                  ),
                ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
