
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../models/post_model.dart';
import '../providers/browse_posts_provider.dart';
import '../providers/governorates_provider.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  final PostType initialType;

  const CreatePostScreen({
    super.key,
    this.initialType = PostType.lost,
  });

  @override
  ConsumerState<CreatePostScreen> createState() =>
      _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();

  late PostType _selectedType;

@override
void initState() {
  super.initState();
  _selectedType = widget.initialType;
}

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  File? _selectedImage;

  String? _selectedCategory;
  Governorate? _selectedGovernorate;
  DateTime? _selectedDate;

  final List<String> _categories = [
    'Bags',
    'Electronics',
    'Accessories',
    'Clothing',
    'Books & Stationery',
    'Keys & Others',
    'Identification',
    'Official Documents',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  // Pick image from gallery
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

  // Remove selected image
  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  // Publish post locally
  void _submitPost() {
   

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a date.'),
        ),
      );
      return;
    }

    if (_selectedGovernorate == null ||
        _selectedCategory == null) {
      return;
    }

    final existingPosts = ref.read(browsePostsProvider);

    final nextId = existingPosts.fold<int>(
          0,
          (currentMax, post) =>
              post.id > currentMax ? post.id : currentMax,
        ) +
        1;

    final newPost = PostModel(
      id: nextId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      type: _selectedType,
      category: _selectedCategory!,
      governorate: _selectedGovernorate!.nameEn,
      city: _cityController.text.trim(),
      area: _areaController.text.trim(),
      date: _selectedDate!,
      localImagePath: _selectedImage?.path,
    );

    ref.read(browsePostsProvider.notifier).addPost(newPost);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post published successfully!'),
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final governoratesAsync = ref.watch(governoratesProvider);
    final languageCode =
        Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createPost),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Heading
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

              // Post type
              Text(
                'Post type',
                style: theme.textTheme.titleMedium,
              ),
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

              // Category
              _FieldLabel(label: l10n.category),
              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                isExpanded: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                hint: Text(l10n.category),
                items: _categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(_categoryLabel(l10n, category)),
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

              // Image
              _FieldLabel(label: 'Item image'),
              const SizedBox(height: 8),

              if (_selectedImage == null)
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
                      child: Image.file(
                        _selectedImage!,
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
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
              Text(
                l10n.governorate,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),

              governoratesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (error, stack) => Text(
                  l10n.couldNotLoadPosts,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                  ),
                ),
                data: (governorates) {
                  return DropdownButtonFormField<Governorate>(
                    initialValue: _selectedGovernorate,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.location_city_outlined),
                    ),
                    hint: Text(l10n.governorate),
                    items: governorates.map((governorate) {
                      return DropdownMenuItem<Governorate>(
                        value: governorate,
                        child: Text(
                          governorate.localizedName(languageCode),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedGovernorate = value;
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

              // City
              _FieldLabel(label: l10n.city),
              const SizedBox(height: 8),

              TextFormField(
                controller: _cityController,
                decoration: InputDecoration(
                  hintText: l10n.city,
                  prefixIcon: const Icon(Icons.place_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.requiredField;
                  }
                  return null;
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
                  onPressed: _submitPost,
                  icon: const Icon(Icons.publish_rounded),
                  label: const Text('Publish Post'),
                ),
              ),
              const SizedBox(height: 24),
            ],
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
      firstDate: DateTime(2020),
      lastDate: now,
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  String _categoryLabel(AppLocalizations l10n, String category) {
    switch (category) {
      case 'Bags':
        return l10n.bags;
      case 'Electronics':
        return l10n.electronics;
      case 'Accessories':
        return l10n.accessories;
      case 'Clothing':
        return l10n.clothing;
      case 'Books & Stationery':
        return l10n.booksAndStationery;
      case 'Keys & Others':
        return l10n.keysAndOthers;
      case 'Identification':
        return l10n.identification;
      case 'Official Documents':
        return l10n.officialDocuments;
      default:
        return category;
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
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
    );
  }
}
