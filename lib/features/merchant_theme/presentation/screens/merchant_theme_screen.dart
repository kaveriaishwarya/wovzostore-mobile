import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../data/models/store_theme_models.dart';
import '../cubit/merchant_theme_cubit.dart';
import '../cubit/merchant_theme_state.dart';

class MerchantThemeScreen extends StatefulWidget {
  final MerchantThemeCubit? cubit;

  const MerchantThemeScreen({super.key, this.cubit});

  @override
  State<MerchantThemeScreen> createState() => _MerchantThemeScreenState();
}

class _MerchantThemeScreenState extends State<MerchantThemeScreen> {
  late final MerchantThemeCubit _cubit;
  final _displayNameCtrl = TextEditingController();
  final _logoUrlCtrl = TextEditingController();
  final _primaryColorCtrl = TextEditingController();
  final _accentColorCtrl = TextEditingController();
  final _backgroundColorCtrl = TextEditingController();
  String? _lastSyncedSignature;

  static const List<String> _colorSwatches = [
    '#111111',
    '#0F172A',
    '#15803D',
    '#27272A',
    '#B76E79',
    '#2563EB',
    '#84CC16',
    '#D6C7B2',
    '#FFFFFF',
    '#FCF9F5',
    '#FAF9F6',
  ];

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubit ?? sl<MerchantThemeCubit>();
    _cubit.loadThemeWorkspace();
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _logoUrlCtrl.dispose();
    _primaryColorCtrl.dispose();
    _accentColorCtrl.dispose();
    _backgroundColorCtrl.dispose();
    if (widget.cubit == null) {
      _cubit.close();
    }
    super.dispose();
  }

  void _syncControllers(ThemeConfigurationModel draft) {
    final signature =
        '${draft.themeId}|${draft.storeDisplayName}|${draft.logoUrl}|${draft.primaryColor}|${draft.accentColor}|${draft.backgroundColor}';
    if (_lastSyncedSignature == signature) return;
    _lastSyncedSignature = signature;
    _displayNameCtrl.text = draft.storeDisplayName ?? '';
    _logoUrlCtrl.text = draft.logoUrl ?? '';
    _primaryColorCtrl.text = draft.primaryColor;
    _accentColorCtrl.text = draft.accentColor;
    _backgroundColorCtrl.text = draft.backgroundColor;
  }

  Color _parseHex(String hex, Color fallback) {
    final cleaned = hex.replaceFirst('#', '').trim();
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    }
    return fallback;
  }

  Future<void> _confirmPublish() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Publish Storefront Theme'),
        content: const Text(
          'Publishing will replace your currently live customer storefront design. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Publish'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _cubit.publishTheme();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Store Appearance'),
        ),
        body: BlocConsumer<MerchantThemeCubit, MerchantThemeState>(
          listener: (context, state) {
            if (state.feedbackMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.feedbackMessage!)),
              );
            }
            if (state.errorMessage != null && state.editingDraft != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Colors.red.shade700,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.status == MerchantThemeStatus.loading &&
                state.editingDraft == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == MerchantThemeStatus.error &&
                state.editingDraft == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.errorMessage ?? 'Failed to load theme workspace'),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _cubit.loadThemeWorkspace,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final draft = state.editingDraft;
            if (draft == null) {
              return const Center(child: Text('No theme configuration available.'));
            }
            _syncControllers(draft);

            final themeState = state.themeState;
            final isBusy = state.status == MerchantThemeStatus.saving;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Published status card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(
                            themeState?.isPublished == true
                                ? Icons.check_circle
                                : Icons.pending_outlined,
                            color: themeState?.isPublished == true
                                ? Colors.green
                                : Colors.orange,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  themeState?.isPublished == true
                                      ? 'Live Theme: ${themeState!.publishedConfiguration.themeId.toUpperCase()}'
                                      : 'Using Default Theme (Not Published Yet)',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                if (state.hasLocalEdits ||
                                    themeState?.hasUnpublishedChanges == true)
                                  const Text(
                                    'Unpublished draft changes pending',
                                    style: TextStyle(fontSize: 12, color: Colors.orange),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Theme gallery
                  const Text(
                    'Select Storefront Theme',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...state.themes.map((theme) {
                    final isSelected = draft.themeId == theme.themeId;
                    final isLive = themeState?.isPublished == true &&
                        themeState?.publishedConfiguration.themeId == theme.themeId;
                    final primary = _parseHex(
                      theme.defaultConfiguration.primaryColor,
                      Colors.black,
                    );
                    final accent = _parseHex(
                      theme.defaultConfiguration.accentColor,
                      Colors.blue,
                    );

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected ? accent : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: primary,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                theme.name,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            if (isLive)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Published',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          theme.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: ElevatedButton(
                          onPressed: isBusy ? null : () => _cubit.selectTheme(theme),
                          child: Text(isSelected ? 'Selected' : 'Select'),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 16),
                  const Text(
                    'Storefront Preview',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Mobile preview reflects theme palette and branding; full desktop section builder is available in Admin Web.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),

                  // Faithful Mobile Storefront Preview Card
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: _parseHex(draft.backgroundColor, Colors.white),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              (draft.storeDisplayName?.isNotEmpty == true)
                                  ? draft.storeDisplayName!
                                  : 'Storefront (${draft.themeId.toUpperCase()})',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: _parseHex(draft.primaryColor, Colors.black),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _parseHex(draft.accentColor, Colors.blue),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Text(
                                'Shop',
                                style: TextStyle(color: Colors.white, fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                _parseHex(draft.primaryColor, Colors.black),
                                _parseHex(draft.accentColor, Colors.blue),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${draft.themeId.toUpperCase()} COLLECTION',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Featured Storefront Hero',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),
                  const Text(
                    'Customize Branding & Colours',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _displayNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Store Display Name',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => _cubit.updateCustomization(storeDisplayName: v),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _logoUrlCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Logo URL (optional)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => _cubit.updateCustomization(logoUrl: v),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _primaryColorCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Primary Hex',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) =>
                              _cubit.updateCustomization(primaryColor: v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _accentColorCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Accent Hex',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) =>
                              _cubit.updateCustomization(accentColor: v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _colorSwatches.map((hex) {
                      return InkWell(
                        onTap: () => _cubit.updateCustomization(accentColor: hex),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: _parseHex(hex, Colors.grey),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black26),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: isBusy ? null : _cubit.saveDraft,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save Draft'),
                      ),
                      OutlinedButton.icon(
                        onPressed: isBusy ? null : _cubit.previewTheme,
                        icon: const Icon(Icons.visibility_outlined),
                        label: const Text('Preview'),
                      ),
                      if (themeState?.canRevert == true)
                        OutlinedButton.icon(
                          onPressed: isBusy ? null : _cubit.revertTheme,
                          icon: const Icon(Icons.undo),
                          label: const Text('Revert'),
                        ),
                      ElevatedButton.icon(
                        onPressed: isBusy ? null : _confirmPublish,
                        icon: const Icon(Icons.cloud_upload_outlined),
                        label: const Text('Publish'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
