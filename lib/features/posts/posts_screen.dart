import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/providers/api_client_provider.dart';
import '../../l10n/app_localizations.dart';
import '../chat/chat_provider.dart';
import 'models/post_model.dart';
import 'posts_provider.dart';

class PostsScreen extends ConsumerStatefulWidget {
  const PostsScreen({super.key});

  @override
  ConsumerState<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends ConsumerState<PostsScreen> {
  final TextEditingController _searchController = TextEditingController();

  int _selectedTab = 0;

  String? _selectedCategory;
  String? _selectedGovernorate;
  String? _selectedCity;
  DateTimeRange? _selectedDateRange;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateRange(DateTimeRange range) {
    return '${_formatDate(range.start)} - ${_formatDate(range.end)}';
  }

  List<PostModel> _filterPosts(List<PostModel> posts) {
    final query = _searchController.text.trim().toLowerCase();

    return posts.where((post) {
      final matchesTab =
          _selectedTab == 0 ||
          (_selectedTab == 1 && post.type == PostType.lost) ||
          (_selectedTab == 2 && post.type == PostType.found);

      final matchesSearch =
          query.isEmpty ||
          post.title.toLowerCase().contains(query) ||
          post.description.toLowerCase().contains(query) ||
          post.city.toLowerCase().contains(query) ||
          post.area.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == null || post.category == _selectedCategory;

      final matchesGovernorate =
          _selectedGovernorate == null ||
          post.governorate == _selectedGovernorate;

      final matchesCity = _selectedCity == null || post.city == _selectedCity;

      final postDate = DateUtils.dateOnly(post.date);

      final matchesDateRange =
          _selectedDateRange == null ||
          (!postDate.isBefore(DateUtils.dateOnly(_selectedDateRange!.start)) &&
              !postDate.isAfter(DateUtils.dateOnly(_selectedDateRange!.end)));

      return matchesTab &&
          matchesSearch &&
          matchesCategory &&
          matchesGovernorate &&
          matchesCity &&
          matchesDateRange &&
          !post.isCompleted;
    }).toList();
  }

  void _showFilters(AppLocalizations l10n, List<PostModel> posts) {
    final governorates = posts.map((post) => post.governorate).toSet().toList()
      ..sort();

    final categories = posts.map((post) => post.category).toSet().toList()
      ..sort();

    String? draftGovernorate = _selectedGovernorate;
    String? draftCity = _selectedCity;
    String? draftCategory = _selectedCategory;
    DateTimeRange? draftDateRange = _selectedDateRange;

    List<String> getCities() {
      if (draftGovernorate == null) {
        return [];
      }

      return posts
          .where((post) => post.governorate == draftGovernorate)
          .map((post) => post.city)
          .toSet()
          .toList()
        ..sort();
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final cities = getCities();
            final theme = Theme.of(context);

            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  MediaQuery.of(context).viewInsets.bottom + 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.filters,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              draftGovernorate = null;
                              draftCity = null;
                              draftCategory = null;
                              draftDateRange = null;
                            });
                          },
                          child: Text(l10n.clearFilters),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Text(l10n.governorate, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      initialValue: draftGovernorate,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.location_city_rounded),
                      ),
                      hint: Text(l10n.governorate),
                      items: governorates.map((governorate) {
                        return DropdownMenuItem<String>(
                          value: governorate,
                          child: Text(governorate),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setModalState(() {
                          draftGovernorate = value;
                          draftCity = null;
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    Text(l10n.city, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      initialValue: draftCity,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                      hint: Text(l10n.city),
                      disabledHint: Text(l10n.city),
                      items: cities.map((city) {
                        return DropdownMenuItem<String>(
                          value: city,
                          child: Text(city),
                        );
                      }).toList(),
                      onChanged: draftGovernorate == null
                          ? null
                          : (value) {
                              setModalState(() {
                                draftCity = value;
                              });
                            },
                    ),

                    const SizedBox(height: 20),

                    Text(l10n.category, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      initialValue: draftCategory,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      hint: Text(l10n.category),
                      items: categories.map((category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(_categoryLabel(l10n, category)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setModalState(() {
                          draftCategory = value;
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    Text(l10n.date, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),

                    OutlinedButton.icon(
                      onPressed: () async {
                        final now = DateTime.now();

                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(now.year + 5),
                          initialDateRange: draftDateRange,
                          helpText: l10n.selectDateRange,
                          saveText: l10n.applyFilters,
                          cancelText: MaterialLocalizations.of(
                            context,
                          ).cancelButtonLabel,
                        );

                        if (picked != null) {
                          setModalState(() {
                            draftDateRange = picked;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: Expanded(
                        child: Text(
                          draftDateRange == null
                              ? l10n.selectDateRange
                              : _formatDateRange(draftDateRange!),
                          textAlign: TextAlign.start,
                        ),
                      ),
                    ),

                    if (draftDateRange != null)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          onPressed: () {
                            setModalState(() {
                              draftDateRange = null;
                            });
                          },
                          icon: const Icon(Icons.close_rounded, size: 16),
                          label: Text(l10n.clearFilters),
                        ),
                      ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          setState(() {
                            _selectedGovernorate = draftGovernorate;
                            _selectedCity = draftCity;
                            _selectedCategory = draftCategory;
                            _selectedDateRange = draftDateRange;
                          });

                          Navigator.pop(sheetContext);
                        },
                        child: Text(l10n.applyFilters),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActiveFilterChips(AppLocalizations l10n) {
    final chips = <Widget>[];

    if (_selectedGovernorate != null) {
      chips.add(
        InputChip(
          label: Text(_selectedGovernorate!),
          onDeleted: () {
            setState(() {
              _selectedGovernorate = null;
              _selectedCity = null;
            });
          },
        ),
      );
    }

    if (_selectedCity != null) {
      chips.add(
        InputChip(
          label: Text(_selectedCity!),
          onDeleted: () {
            setState(() {
              _selectedCity = null;
            });
          },
        ),
      );
    }

    if (_selectedCategory != null) {
      chips.add(
        InputChip(
          label: Text(_categoryLabel(l10n, _selectedCategory!)),
          onDeleted: () {
            setState(() {
              _selectedCategory = null;
            });
          },
        ),
      );
    }

    if (_selectedDateRange != null) {
      chips.add(
        InputChip(
          label: Text(_formatDateRange(_selectedDateRange!)),
          onDeleted: () {
            setState(() {
              _selectedDateRange = null;
            });
          },
        ),
      );
    }

    if (chips.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 8, runSpacing: 4, children: chips),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final postsAsync = ref.watch(postsProvider);

    return postsAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.browse)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(title: Text(l10n.browse)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Could not load posts.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(postsProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (posts) {
        final filteredPosts = _filterPosts(posts);

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.browse),
            actions: [
              IconButton(
                tooltip: l10n.filters,
                onPressed: () => _showFilters(l10n, posts),
                icon: const Icon(Icons.tune_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: l10n.search,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildTabs(l10n, theme),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.resultsCount(filteredPosts.length),
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _showFilters(l10n, posts),
                            icon: const Icon(Icons.filter_list_rounded),
                            label: Text(l10n.filters),
                          ),
                        ],
                      ),
                      _buildActiveFilterChips(l10n),
                    ],
                  ),
                ),
              ),
              if (filteredPosts.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(l10n, theme),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PostCard(
                          post: filteredPosts[index],
                          categoryLabel: _categoryLabel(
                            l10n,
                            filteredPosts[index].category,
                          ),
                          l10n: l10n,
                        ),
                      );
                    }, childCount: filteredPosts.length),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabs(AppLocalizations l10n, ThemeData theme) {
    final tabs = [l10n.all, l10n.lost, l10n.found];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final selected = _selectedTab == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTab = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.surface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 5,
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  tabs[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(l10n.noPostsFound, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              l10n.noPostsHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PostCard extends ConsumerWidget {
  final PostModel post;
  final String categoryLabel;
  final AppLocalizations l10n;

  const PostCard({
    super.key,
    required this.post,
    required this.categoryLabel,
    required this.l10n,
  });

  Future<void> _openChat(BuildContext context, WidgetRef ref) async {
    final currentUserId = ref.read(currentChatUserIdProvider);
    final ownerId = post.ownerId;

    if (ownerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not identify the post owner.')),
      );
      return;
    }

    if (currentUserId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please log in first.')));
      return;
    }

    if (currentUserId == ownerId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You can't message yourself.")),
      );
      return;
    }

    try {
      final conversationId = await ref
          .read(chatRepositoryProvider)
          .createConversation(ownerId);

      ref.invalidate(conversationsProvider);

      if (!context.mounted) return;

      context.push('/chat/$conversationId/$ownerId');
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open conversation: ${e.toString()}')),
      );
    }
  }

  void _openPublicProfile(BuildContext context) {
    if (post.ownerId == null) return;

    context.push('/users/${post.ownerId}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isLost = post.type == PostType.lost;

    final likeStatusAsync = ref.watch(postLikeStatusProvider(post.id));
    final likesCountAsync = ref.watch(postLikesCountProvider(post.id));
    final isLiked = likeStatusAsync.value ?? false;
    final likesCount = likesCountAsync.value ?? post.likesCount;
    final isLikeLoading = ref.watch(likeActionLoadingProvider(post.id));

    final statusColor = isLost ? AppTheme.warning : AppTheme.information;

    final statusLabel = isLost ? l10n.lost : l10n.found;

    final currentUserId = ref.watch(currentChatUserIdProvider);
    final isOwnPost =
        currentUserId != null &&
        post.ownerId != null &&
        currentUserId == post.ownerId;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Post owner information
            if (post.ownerId != null) ...[
              InkWell(
                onTap: () => _openPublicProfile(context),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                        backgroundImage:
                            post.ownerProfileImage != null &&
                                post.ownerProfileImage!.isNotEmpty
                            ? NetworkImage(post.ownerProfileImage!)
                            : null,
                        child:
                            post.ownerProfileImage == null ||
                                post.ownerProfileImage!.isEmpty
                            ? const Icon(Icons.person_outline_rounded)
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.ownerName?.isNotEmpty == true
                                  ? post.ownerName!
                                  : 'F!en User',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'View profile',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isLost
                            ? Icons.search_rounded
                            : Icons.check_circle_outline_rounded,
                        size: 15,
                        color: statusColor,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(categoryLabel, style: theme.textTheme.bodySmall),
              ],
            ),

            if (post.localImagePath != null || post.imageUrl != null) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: double.infinity,
                  height: 180,
                  child: post.localImagePath != null
                      ? Image.file(
                          File(post.localImagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                size: 40,
                              ),
                            );
                          },
                        )
                      : Image.network(
                          Uri.parse(
                            ref.read(apiClientProvider).baseUrl,
                          ).resolve(post.imageUrl!).toString(),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                size: 40,
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],

            const SizedBox(height: 14),

            Text(post.title, style: theme.textTheme.titleMedium),

            const SizedBox(height: 6),

            Text(
              post.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 17,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${post.area}, ${post.city}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                IconButton(
                  onPressed: isLikeLoading
                      ? null
                      : () async {
                          ref
                                  .read(
                                    likeActionLoadingProvider(post.id).notifier,
                                  )
                                  .state =
                              true;

                          try {
                            final api = ref.read(apiClientProvider);

                            if (isLiked) {
                              await api.delete('/api/posts/${post.id}/like');
                            } else {
                              await api.postVoid('/api/posts/${post.id}/like');
                            }

                            ref.invalidate(postLikeStatusProvider(post.id));
                            ref.invalidate(postLikesCountProvider(post.id));
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Could not update like: $e'),
                                ),
                              );
                            }
                          } finally {
                            ref
                                    .read(
                                      likeActionLoadingProvider(
                                        post.id,
                                      ).notifier,
                                    )
                                    .state =
                                false;
                          }
                        },
                  icon: Icon(
                    isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 20,
                    color: isLiked
                        ? Colors.red
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
                const SizedBox(width: 3),
                Text(likesCount.toString(), style: theme.textTheme.bodySmall),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  '${post.date.day}/${post.date.month}/${post.date.year}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),

            // Message button
            if (post.ownerId != null && !isOwnPost) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _openChat(context, ref),
                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                  label: const Text('Message'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
