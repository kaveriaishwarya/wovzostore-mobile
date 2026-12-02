import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../store_context/presentation/bloc/store_context_cubit.dart';
import '../../../store_context/presentation/bloc/store_context_state.dart';
import '../bloc/merchant_onboarding_cubit.dart';
import '../bloc/merchant_onboarding_state.dart';

class MerchantOnboardingScreen extends StatefulWidget {
  final MerchantOnboardingCubit? cubit;
  final bool hasActiveStoreOverride;

  const MerchantOnboardingScreen({
    super.key,
    this.cubit,
    this.hasActiveStoreOverride = false,
  });

  @override
  State<MerchantOnboardingScreen> createState() =>
      _MerchantOnboardingScreenState();
}

class _MerchantOnboardingScreenState extends State<MerchantOnboardingScreen> {
  late final MerchantOnboardingCubit _cubit;
  final _storeNameCtrl = TextEditingController();
  final _storeSlugCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController(text: 'Fashion & Apparel');
  final _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubit ?? sl<MerchantOnboardingCubit>();
    bool hasStore = widget.hasActiveStoreOverride;
    if (!hasStore) {
      try {
        final storeState = context.read<StoreContextCubit>().state;
        hasStore = storeState is StoreContextLoaded &&
            storeState.availableStores.isNotEmpty;
      } catch (_) {
        hasStore = true;
      }
    }
    _cubit.load(hasActiveStore: hasStore);
  }

  @override
  void dispose() {
    _storeNameCtrl.dispose();
    _storeSlugCtrl.dispose();
    _categoryCtrl.dispose();
    _descCtrl.dispose();
    if (widget.cubit == null) {
      _cubit.close();
    }
    super.dispose();
  }

  String _slugify(String input) {
    return input
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  Future<void> _confirmPublish() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Publish Storefront'),
        content: const Text(
          'Publishing will make your selected theme and storefront visible to customers.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Confirm Publish'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _cubit.publishAndComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Store Setup & Onboarding')),
      body: BlocConsumer<MerchantOnboardingCubit, MerchantOnboardingState>(
        bloc: _cubit,
        listener: (context, state) {
          if (state is MerchantOnboardingLoaded) {
            if (state.status?.businessCategory != null &&
                _categoryCtrl.text == 'Fashion & Apparel') {
              _categoryCtrl.text = state.status!.businessCategory!;
            }
            if (state.status?.businessDescription != null &&
                _descCtrl.text.isEmpty) {
              _descCtrl.text = state.status!.businessDescription!;
            }
            if (state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message!)),
              );
            }
            if (state.error != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.error!),
                  backgroundColor: Colors.red.shade700,
                ),
              );
            }
          }
        },
        builder: (context, state) {
          if (state is MerchantOnboardingLoading ||
              state is MerchantOnboardingInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is MerchantOnboardingError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => _cubit.load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final loaded = state as MerchantOnboardingLoaded;
          final status = loaded.status;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (status == null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Create Your First Store',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _storeNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Store Name',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (val) {
                            if (_storeSlugCtrl.text.isEmpty) {
                              _storeSlugCtrl.text = _slugify(val);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _storeSlugCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Store Slug',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => _cubit.checkSlug(
                                _storeSlugCtrl.text.trim(),
                              ),
                              child: const Text('Check'),
                            ),
                          ],
                        ),
                        if (loaded.slugCheck != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            loaded.slugCheck!.isValidFormat &&
                                    loaded.slugCheck!.available
                                ? 'Slug "${loaded.slugCheck!.normalizedSlug}" is available'
                                : 'Slug "${loaded.slugCheck!.normalizedSlug}" is unavailable or invalid',
                            style: TextStyle(
                              color: loaded.slugCheck!.isValidFormat &&
                                      loaded.slugCheck!.available
                                  ? Colors.green.shade700
                                  : Colors.red.shade700,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: loaded.isSaving
                                ? null
                                : () async {
                                    StoreContextCubit? storeCubit;
                                    try {
                                      storeCubit =
                                          context.read<StoreContextCubit>();
                                    } catch (_) {}
                                    final ok = await _cubit.createStore(
                                      name: _storeNameCtrl.text.trim(),
                                      slug: _slugify(_storeSlugCtrl.text),
                                    );
                                    if (ok && storeCubit != null) {
                                      await storeCubit
                                          .loadStoresAndRestoreContext();
                                    }
                                  },
                            child: const Text('Create Store'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${status.storeName} (${status.storeSlug})',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Chip(
                              label: Text('${status.completionPercentage}% Ready'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: status.completionPercentage / 100.0,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Business Details',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _categoryCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Business Category',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _descCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Business Description',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: loaded.isSaving
                              ? null
                              : () => _cubit.saveBusinessInfo(
                                    businessCategory: _categoryCtrl.text.trim(),
                                    businessDescription: _descCtrl.text.trim(),
                                  ),
                          child: const Text('Save Business Details'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Select Storefront Theme',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: loaded.themes.map((theme) {
                            final selected =
                                loaded.selectedThemeId == theme.themeId;
                            return ChoiceChip(
                              label: Text(theme.name),
                              selected: selected,
                              onSelected: loaded.isSaving
                                  ? null
                                  : (_) => _cubit.selectTheme(theme),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Note: Full drag-and-drop GrapesJS homepage layout editing is available on the WOVZO Admin Web portal.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Launch Checklist',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...status.checklist.map(
                          (item) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              item.completed
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color:
                                  item.completed ? Colors.green : Colors.grey,
                            ),
                            title: Text(item.title),
                            subtitle: Text(item.description),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.rocket_launch),
                            label: Text(
                              status.isStorePublished
                                  ? 'Republish Storefront'
                                  : 'Publish Storefront',
                            ),
                            onPressed:
                                status.canPublish && !loaded.isSaving
                                    ? _confirmPublish
                                    : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
