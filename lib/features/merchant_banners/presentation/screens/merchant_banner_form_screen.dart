import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../../data/datasources/merchant_banners_remote_datasource.dart';
import '../../data/models/merchant_banner_model.dart';
import '../bloc/merchant_banner_detail_cubit.dart';
import '../bloc/merchant_banner_detail_state.dart';
import '../bloc/merchant_banners_cubit.dart';

class PickedBannerImage {
  final String path;
  final String name;
  final int sizeBytes;

  const PickedBannerImage({
    required this.path,
    required this.name,
    required this.sizeBytes,
  });
}

class MerchantBannerFormScreen extends StatefulWidget {
  final String? bannerId;
  final MerchantBannerDetailCubit? cubit;
  final MerchantBannersCubit? listCubit;
  final Future<PickedBannerImage?> Function()? imagePicker;
  final void Function(String id)? onSaved;

  const MerchantBannerFormScreen({
    super.key,
    this.bannerId,
    this.cubit,
    this.listCubit,
    this.imagePicker,
    this.onSaved,
  });

  @override
  State<MerchantBannerFormScreen> createState() =>
      _MerchantBannerFormScreenState();
}

class _MerchantBannerFormScreenState extends State<MerchantBannerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final MerchantBannerDetailCubit _cubit;

  final _titleController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _linkValueController = TextEditingController();
  final _sortOrderController = TextEditingController(text: '0');

  BannerLinkType _linkType = BannerLinkType.none;
  DateTime? _validFrom;
  DateTime? _validUntil;
  PickedBannerImage? _pickedImage;
  String? _imageValidationError;
  bool _isInitialized = false;

  bool get isEditMode => widget.bannerId != null;

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubit ?? sl<MerchantBannerDetailCubit>();
    if (isEditMode) {
      _cubit.loadBanner(widget.bannerId!);
    } else {
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _imageUrlController.dispose();
    _linkValueController.dispose();
    _sortOrderController.dispose();
    super.dispose();
  }

  void _populate(MerchantBannerModel banner) {
    if (_isInitialized) return;
    _isInitialized = true;
    _titleController.text = banner.title;
    _imageUrlController.text = banner.imageUrl;
    _linkType = banner.linkType;
    _linkValueController.text = banner.linkValue ?? '';
    _sortOrderController.text = banner.sortOrder.toString();
    _validFrom = banner.validFrom?.toLocal();
    _validUntil = banner.validUntil?.toLocal();
  }

  Future<void> _pickImage() async {
    PickedBannerImage? picked;
    if (widget.imagePicker != null) {
      picked = await widget.imagePicker!();
    } else {
      final picker = ImagePicker();
      final xFile = await picker.pickImage(source: ImageSource.gallery);
      if (xFile != null) {
        final len = await xFile.length();
        picked = PickedBannerImage(
          path: xFile.path,
          name: xFile.name,
          sizeBytes: len,
        );
      }
    }

    if (picked == null || !mounted) return;

    final err = MerchantBannersRemoteDataSourceImpl.validateImageFile(
      picked.name,
      picked.sizeBytes,
    );
    setState(() {
      if (err != null) {
        _imageValidationError = err;
        _pickedImage = null;
      } else {
        _imageValidationError = null;
        _pickedImage = picked;
      }
    });
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final initial = (isStart ? _validFrom : _validUntil) ?? DateTime.now();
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
        _validFrom = combined;
      } else {
        _validUntil = combined;
      }
    });
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return 'Not set';
    return DateFormat('MMM d, y • hh:mm a').format(dt);
  }

  void _refreshListIfRegistered() {
    if (widget.listCubit != null) {
      widget.listCubit!.loadBanners();
    } else if (sl.isRegistered<MerchantBannersCubit>()) {
      sl<MerchantBannersCubit>().loadBanners();
    }
  }

  Future<void> _submit() async {
    setState(() => _imageValidationError = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_pickedImage == null && _imageUrlController.text.trim().isEmpty) {
      setState(() {
        _imageValidationError =
            'Please upload a banner image or enter an image URL.';
      });
      return;
    }

    if (_validFrom != null &&
        _validUntil != null &&
        _validUntil!.isBefore(_validFrom!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Valid Until cannot be earlier than Valid From.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final sortOrder = int.tryParse(_sortOrderController.text.trim()) ?? 0;

    if (isEditMode) {
      final updated = await _cubit.updateBanner(
        widget.bannerId!,
        UpdateBannerRequest(
          id: widget.bannerId!,
          title: _titleController.text.trim(),
          imageUrl: _imageUrlController.text.trim(),
          linkType: _linkType,
          linkValue: _linkValueController.text.trim(),
          sortOrder: sortOrder,
          validFrom: _validFrom?.toUtc(),
          validUntil: _validUntil?.toUtc(),
        ),
        localImagePath: _pickedImage?.path,
        localImageName: _pickedImage?.name,
        localImageBytes: _pickedImage?.sizeBytes,
      );
      if (updated != null && mounted) {
        _refreshListIfRegistered();
        if (widget.onSaved != null) {
          widget.onSaved!(updated.id);
        } else {
          Navigator.of(context).pop();
        }
      }
    } else {
      final created = await _cubit.createBanner(
        CreateBannerRequest(
          title: _titleController.text.trim(),
          imageUrl: _imageUrlController.text.trim(),
          linkType: _linkType,
          linkValue: _linkValueController.text.trim(),
          sortOrder: sortOrder,
          validFrom: _validFrom?.toUtc(),
          validUntil: _validUntil?.toUtc(),
        ),
        localImagePath: _pickedImage?.path,
        localImageName: _pickedImage?.name,
        localImageBytes: _pickedImage?.sizeBytes,
      );
      if (created != null && mounted) {
        _refreshListIfRegistered();
        if (widget.onSaved != null) {
          widget.onSaved!(created.id);
        } else {
          Navigator.of(context).pop();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = isEditMode ? 'Edit Banner' : 'Create Banner';

    return BlocProvider<MerchantBannerDetailCubit>.value(
      value: _cubit,
      child: BlocConsumer<MerchantBannerDetailCubit, MerchantBannerDetailState>(
        listener: (context, state) {
          if (state.banner != null && isEditMode) {
            setState(() => _populate(state.banner!));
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
                    _buildImagePreview(context),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: state.isSubmitting ? null : _pickImage,
                            icon: const Icon(Icons.upload_file),
                            label: Text(_pickedImage != null
                                ? 'Change Image (${_pickedImage!.name})'
                                : isEditMode
                                    ? 'Replace Image'
                                    : 'Upload Image'),
                          ),
                        ),
                        if (_pickedImage != null) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Clear selected file',
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _pickedImage = null),
                          ),
                        ],
                      ],
                    ),
                    if (_imageValidationError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          _imageValidationError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _imageUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Or Banner Image URL',
                        hintText: 'https://example.com/banner.jpg',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        if (_pickedImage != null) return null;
                        final trimmed = (val ?? '').trim();
                        if (trimmed.isEmpty) {
                          return 'Image URL or uploaded file is required.';
                        }
                        if (trimmed.length > 500) {
                          return 'Image URL cannot exceed 500 characters.';
                        }
                        return null;
                      },
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Banner Title *',
                        hintText: 'e.g. Summer Clearance Sale',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        final trimmed = (val ?? '').trim();
                        if (trimmed.isEmpty) return 'Title is required.';
                        if (trimmed.length > 100) {
                          return 'Title cannot exceed 100 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<BannerLinkType>(
                      initialValue: _linkType,
                      decoration: const InputDecoration(
                        labelText: 'Target Link Type',
                        border: OutlineInputBorder(),
                      ),
                      items: BannerLinkType.values
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text(t.label),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _linkType = val);
                      },
                    ),
                    if (_linkType != BannerLinkType.none) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _linkValueController,
                        decoration: InputDecoration(
                          labelText: _linkType == BannerLinkType.externalUrl
                              ? 'External URL *'
                              : '${_linkType.label} ID *',
                          hintText: _linkType == BannerLinkType.externalUrl
                              ? 'https://example.com/promo'
                              : 'Enter ${_linkType.label.toLowerCase()} ID',
                          border: const OutlineInputBorder(),
                        ),
                        validator: (val) {
                          if (_linkType == BannerLinkType.none) return null;
                          final trimmed = (val ?? '').trim();
                          if (trimmed.isEmpty) {
                            return '${_linkType.label} target is required.';
                          }
                          if (trimmed.length > 500) {
                            return 'Link value cannot exceed 500 characters.';
                          }
                          if (_linkType == BannerLinkType.externalUrl) {
                            final uri = Uri.tryParse(trimmed);
                            if (uri == null ||
                                (!uri.isScheme('http') &&
                                    !uri.isScheme('https')) ||
                                uri.host.isEmpty) {
                              return 'Enter a valid http/https URL.';
                            }
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _sortOrderController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Display Order',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        final parsed = int.tryParse((val ?? '').trim());
                        if (parsed == null || parsed < 0) {
                          return 'Display order must be 0 or greater.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Valid From'),
                      subtitle: Text(_formatDateTime(_validFrom)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_validFrom != null)
                            IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () =>
                                  setState(() => _validFrom = null),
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
                      title: const Text('Valid Until'),
                      subtitle: Text(_formatDateTime(_validUntil)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_validUntil != null)
                            IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () =>
                                  setState(() => _validUntil = null),
                            ),
                          IconButton(
                            icon: const Icon(Icons.calendar_today_outlined),
                            onPressed: () => _pickDateTime(isStart: false),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: state.isSubmitting ? null : _submit,
                        child: state.isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(
                                isEditMode ? 'Save Changes' : 'Create Banner'),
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

  Widget _buildImagePreview(BuildContext context) {
    final theme = Theme.of(context);
    Widget child;
    if (_pickedImage != null) {
      final file = File(_pickedImage!.path);
      child = file.existsSync()
          ? Image.file(file, fit: BoxFit.cover)
          : Center(
              child: Text(
                'Selected: ${_pickedImage!.name}',
                style: theme.textTheme.bodyMedium,
              ),
            );
    } else if (_imageUrlController.text.trim().isNotEmpty) {
      child = Image.network(
        _imageUrlController.text.trim(),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.broken_image, size: 40),
        ),
      );
    } else {
      child = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 6),
            Text(
              'Banner Image Preview',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 16 / 6,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
        ),
        child: child,
      ),
    );
  }
}
