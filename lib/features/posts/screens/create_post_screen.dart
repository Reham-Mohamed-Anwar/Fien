import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/providers/api_client_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/network/api_client.dart';
import '../../matches/match_provider.dart';
import '../../profile/providers/public_user_profile_provider.dart';
import '../category_labels.dart';
import '../models/post_model.dart';
import '../providers/edit_post_provider.dart';
import '../widgets/info_banner.dart';
import '../posts_provider.dart';
import '../providers/governorates_provider.dart';
import '../models/category_model.dart';
import '../providers/categories_provider.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  final PostType initialType;

  /// The post to edit, or null to create a new one.
  final EditablePost? editing;

  const CreatePostScreen({
    super.key,
    this.initialType = PostType.lost,
    this.editing,
  });

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();

  late PostType _selectedType;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImage;
  String? _existingImage;

  CategoryModel? _selectedCategory;
  Governorate? _selectedGovernorate;
  AdministrativeUnit? _selectedAdministrativeUnit;
  DateTime? _selectedDate;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;

    final editing = widget.editing;
    if (editing == null) return;

    final post = editing.post;
    _selectedType = post.type;
    _titleController.text = post.title;
    _descriptionController.text = post.description;
    _areaController.text = post.area;
    _selectedCategory = editing.category;
    _selectedGovernorate = editing.governorate;
    _selectedAdministrativeUnit = editing.city;
    _selectedDate = post.date;
    if (post.imageUrl?.isNotEmpty ?? false) _existingImage = post.imageUrl;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image != null && mounted) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e, stackTrace) {
      debugPrint('IMAGE PICKER ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Image picker error: $e'),
          duration: const Duration(seconds: 8),
        ),
      );
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _existingImage = null;
    });
  }

  EditablePost? get _editing => widget.editing;

  bool get _isSensitive => _selectedCategory?.sensitive ?? false;

  bool get _locationChanged =>
      _editing == null ||
      _selectedGovernorate?.id != _editing!.governorate?.id ||
      _selectedAdministrativeUnit?.id != _editing!.city?.id ||
      _areaController.text.trim() != _editing!.post.area.trim();

  // Older posts may have a location without a city from the current list. It is
  // kept as it is unless the user changes it.
  bool get _needsCity =>
      _selectedAdministrativeUnit == null && _locationChanged;

  Future<String?> _saveImage() async {
    // The server refuses images for sensitive items.
    if (_isSensitive) return null;
    if (_selectedImage == null) return _existingImage;

    final uploadResponse = await ref
        .read(apiClientProvider)
        .uploadFile('/api/images/upload', file: _selectedImage!);

    final imageReference = uploadResponse['imageReference'] as String?;

    if (imageReference == null || imageReference.trim().isEmpty) {
      throw Exception('The server did not return a valid image reference.');
    }

    return imageReference;
  }

  Future<int> _saveLocation() async {
    if (!_locationChanged && _editing!.post.locationId != null) {
      return _editing!.post.locationId!;
    }

    final sameCity = _selectedAdministrativeUnit!.id == _editing?.city?.id;

    final locationResponse = await ref
        .read(apiClientProvider)
        .post(
          '/api/locations/post-location',
          body: {
            'administrativeUnitId': _selectedAdministrativeUnit!.id,
            'street': _areaController.text.trim(),
            'buildingNumber': sameCity ? _editing?.buildingNumber : null,
            'landmark': sameCity ? _editing?.landmark : null,
            'latitude': null,
            'longitude': null,
          },
        );

    final locationId = locationResponse['id'];

    if (locationId is! num) {
      throw Exception('The server did not return a valid location ID.');
    }

    return locationId.toInt();
  }

  Future<void> _submitPost() async {
    if (_isSubmitting) return;

    final isValid = _formKey.currentState!.validate();

    if (!isValid ||
        _selectedDate == null ||
        _selectedCategory == null ||
        _needsCity) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // The feed must be refreshed even if the user left during the upload.
    final container = ProviderScope.containerOf(context, listen: false);
    final l10n = AppLocalizations.of(context)!;
    final editing = _editing;

    try {
      final api = ref.read(apiClientProvider);
      final imageReference = await _saveImage();
      final locationId = await _saveLocation();

      final body = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'postDate': _selectedDate!.toIso8601String().split('T').first,
        'categoryId': _selectedCategory!.categoryId,
        'locationId': locationId,
        'imageReference': imageReference,
      };

      if (editing == null) {
        await api.post(
          '/api/posts',
          body: {
            'type': _selectedType == PostType.lost ? 'LOST' : 'FOUND',
            ...body,
          },
        );
      } else {
        await api.put('/api/posts/${editing.post.id}', body: body);
      }

      container.invalidate(postsProvider);
      container.invalidate(myPostsProvider);
      if (editing != null) {
        container.invalidate(postDetailsProvider(editing.post.id));
        container.invalidate(matchDetailsProvider);
        container.invalidate(matchesWithUserProvider);
        final ownerId = editing.post.ownerId;
        if (ownerId != null) {
          container.invalidate(publicUserPostsProvider(ownerId));
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            editing != null
                ? l10n.postUpdated
                : 'Post published successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      // The button stays disabled until this screen is gone, so the same post
      // cannot be submitted twice.
      if (editing == null) {
        context.go('/home');
      } else {
        context.pop();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _isSubmitting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            editing == null
                ? 'Failed to publish post: $e'
                : _updateError(l10n, e),
          ),
          duration: const Duration(seconds: 8),
        ),
      );
    }
  }

  String _updateError(AppLocalizations l10n, Object error) {
    return switch (error) {
      ApiException(statusCode: 403) => l10n.notYourPost,
      ApiException(statusCode: 404) => l10n.postUnavailable,
      ApiException(statusCode: 409) => l10n.completedPostNotEditable,
      _ => l10n.postUpdateFailed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final governoratesAsync = ref.watch(governoratesProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    final administrativeUnitsAsync = _selectedGovernorate == null
        ? null
        : ref.watch(administrativeUnitsProvider(_selectedGovernorate!.id));

    final languageCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? l10n.createPost : l10n.editPost),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          // Not a ListView: it drops fields that are scrolled away, and the
          // form would then be sent without validating them.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Heading
                if (_editing == null) ...[
                  Text(
                    l10n.createPost,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    l10n.homeIntro,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Post type (fixed once the post is published)
                if (_editing == null) ...[
                  Text('Post type', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _PostTypeCard(
                          title: l10n.lost,
                          icon: Icons.search_off_rounded,
                          color: AppTheme.warning,
                          selected: _selectedType == PostType.lost,
                          onTap: () {
                            setState(() {
                              _selectedType = PostType.lost;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _PostTypeCard(
                          title: l10n.found,
                          icon: Icons.check_circle_outline_rounded,
                          color: AppTheme.information,
                          selected: _selectedType == PostType.found,
                          onTap: () {
                            setState(() {
                              _selectedType = PostType.found;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ] else ...[
                  Text(
                    '${_selectedType == PostType.lost ? l10n.lost : l10n.found}'
                    ' · ${categoryLabel(l10n, _editing!.post.category)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Category
                _FieldLabel(label: l10n.category),
                const SizedBox(height: 8),

                categoriesAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (error, stack) => Text(
                    'Could not load categories: $error',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  data: (categories) {
                    return DropdownButtonFormField<CategoryModel>(
                      initialValue: _selectedCategory,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      hint: Text(l10n.category),
                      items: categories.map((category) {
                        return DropdownMenuItem<CategoryModel>(
                          value: category,
                          child: Text(
                            categoryLabel(l10n, category.categoryName),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return l10n.requiredField;
                        }
                        return null;
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),

                if (_isSensitive) ...[
                  InfoBanner(
                    color: AppTheme.warning,
                    icon: Icons.warning_amber_rounded,
                    title: l10n.sensitiveWarningTitle,
                    message:
                        '${l10n.sensitiveWarning}\n${l10n.sensitivePublic}',
                  ),
                  const SizedBox(height: 16),
                ],

                // Title
                _FieldLabel(label: l10n.title),
                const SizedBox(height: 8),

                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  maxLength: 80,
                  decoration: InputDecoration(
                    hintText: l10n.title,
                    prefixIcon: const Icon(Icons.title_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.requiredField;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Description
                _FieldLabel(label: l10n.description),
                const SizedBox(height: 8),

                TextFormField(
                  controller: _descriptionController,
                  textInputAction: TextInputAction.newline,
                  minLines: 4,
                  maxLines: 6,
                  maxLength: 500,
                  decoration: InputDecoration(
                    hintText: l10n.description,
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.requiredField;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Date
                _FieldLabel(label: l10n.date),
                const SizedBox(height: 8),

                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(
                    _selectedDate == null
                        ? l10n.date
                        : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                  ),
                ),
                const SizedBox(height: 24),

                // Image - Optional
                _FieldLabel(label: l10n.itemImageOptional),
                const SizedBox(height: 8),

                if (_isSensitive)
                  InputDecorator(
                    decoration: InputDecoration(
                      enabled: false,
                      prefixIcon: const Icon(Icons.no_photography_outlined),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest,
                    ),
                    child: Text(l10n.photoUnavailable),
                  )
                else if (_selectedImage == null && _existingImage == null)
                  InkWell(
                    onTap: _pickImage,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      height: 170,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.colorScheme.outline,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 42,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Add a photo',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Choose an image from your gallery',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: _selectedImage != null
                            ? Image.file(
                                _selectedImage!,
                                width: double.infinity,
                                height: 220,
                                fit: BoxFit.cover,
                              )
                            : Image.network(
                                Uri.parse(
                                  ref.read(apiClientProvider).baseUrl,
                                ).resolve(_existingImage!).toString(),
                                width: double.infinity,
                                height: 220,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const SizedBox(
                                  height: 220,
                                  child: Center(
                                    child: Icon(
                                      Icons.broken_image_outlined,
                                      size: 40,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: IconButton.filled(
                          onPressed: _removeImage,
                          tooltip: 'Remove image',
                          icon: const Icon(Icons.delete_outline_rounded),
                          style: IconButton.styleFrom(
                            backgroundColor: theme.colorScheme.error,
                            foregroundColor: theme.colorScheme.onError,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: FilledButton.tonalIcon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Change image'),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 24),

                // Governorate
                Text(l10n.governorate, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),

                governoratesAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (error, stack) => Text(
                    l10n.couldNotLoadPosts,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  data: (governorates) {
                    return DropdownButtonFormField<Governorate>(
                      key: const ValueKey('governorate-dropdown'),
                      initialValue: _selectedGovernorate,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                      hint: Text(l10n.governorate),
                      items: governorates.map((governorate) {
                        return DropdownMenuItem<Governorate>(
                          value: governorate,
                          child: Text(governorate.localizedName(languageCode)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedGovernorate = value;
                          _selectedAdministrativeUnit = null;
                          _cityController.clear();
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return l10n.requiredField;
                        }
                        return null;
                      },
                    );
                  },
                ),

                const SizedBox(height: 16),

                // City / Administrative Unit
                _FieldLabel(label: l10n.city),
                const SizedBox(height: 8),

                if (_selectedGovernorate == null)
                  DropdownButtonFormField<AdministrativeUnit>(
                    key: const ValueKey('no-governorate'),
                    initialValue: null,
                    isExpanded: true,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.place_outlined),
                      hintText: l10n.city,
                    ),
                    items: const [],
                    onChanged: null,
                    validator: (value) {
                      if (value == null) {
                        return l10n.requiredField;
                      }
                      return null;
                    },
                  )
                else
                  administrativeUnitsAsync!.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (error, stack) => Text(
                      l10n.couldNotLoadPosts,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    data: (units) {
                      final selectableUnits = units.where((unit) {
                        final type = unit.unitType.toUpperCase();

                        return type == 'CITY' ||
                            type == 'MARKAZ' ||
                            type == 'MARKAZ_AND_CITY' ||
                            type == 'QISM';
                      }).toList();

                      return DropdownButtonFormField<AdministrativeUnit>(
                        key: ValueKey(_selectedGovernorate!.id),
                        initialValue: _selectedAdministrativeUnit,
                        isExpanded: true,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.place_outlined),
                          hintText: _locationChanged
                              ? l10n.city
                              : _editing!.post.city,
                        ),
                        items: selectableUnits.map((unit) {
                          return DropdownMenuItem<AdministrativeUnit>(
                            value: unit,
                            child: Text(unit.localizedName(languageCode)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedAdministrativeUnit = value;
                            _cityController.text =
                                value?.localizedName(languageCode) ?? '';
                          });
                        },
                        validator: (value) {
                          if (_needsCity) {
                            return l10n.requiredField;
                          }
                          return null;
                        },
                      );
                    },
                  ),

                const SizedBox(height: 16),

                // Area
                _FieldLabel(label: l10n.area),
                const SizedBox(height: 8),

                TextFormField(
                  controller: _areaController,
                  decoration: InputDecoration(
                    hintText: l10n.area,
                    prefixIcon: const Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.requiredField;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // Publish button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('submit-post'),
                    onPressed: _isSubmitting ? null : _submitPost,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _editing == null
                                ? Icons.publish_rounded
                                : Icons.check_rounded,
                          ),
                    label: Text(
                      _editing != null
                          ? (_isSubmitting
                                ? l10n.savingChanges
                                : l10n.saveChanges)
                          : _isSubmitting
                          ? 'Publishing...'
                          : 'Publish Post',
                    ),
                  ),
                ),
                if (_editing != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _isSubmitting ? null : () => context.pop(),
                      child: Text(l10n.cancelAction),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: _selectedDate != null && _selectedDate!.year < 2020
          ? _selectedDate!
          : DateTime(2020),
      lastDate: now,
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }
}

class _PostTypeCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _PostTypeCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.12)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : theme.colorScheme.outline,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: selected ? color : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;

  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
