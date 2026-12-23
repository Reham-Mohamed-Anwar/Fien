import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/api_client_provider.dart';
import '../models/category_model.dart';
import '../models/post_model.dart';
import '../posts_provider.dart';
import 'categories_provider.dart';
import 'governorates_provider.dart';

/// A post together with the form options its saved values stand for.
class EditablePost {
  final PostModel post;
  final CategoryModel? category;
  final Governorate? governorate;
  final AdministrativeUnit? city;
  final String? buildingNumber;
  final String? landmark;

  const EditablePost({
    required this.post,
    this.category,
    this.governorate,
    this.city,
    this.buildingNumber,
    this.landmark,
  });
}

/// Loads everything the edit form needs, or null when the post is gone.
final editablePostProvider = FutureProvider.autoDispose
    .family<EditablePost?, int>((ref, postId) async {
      final post = await ref.watch(postDetailsProvider(postId).future);
      if (post == null) return null;

      final categories = await ref.watch(categoriesProvider.future);
      final governorates = await ref.watch(governoratesProvider.future);
      final location = post.locationId == null
          ? const <String, dynamic>{}
          : await ref
                .watch(apiClientProvider)
                .get('/api/locations/${post.locationId}');

      final governorate = governorates
          .where(
            (g) => g.nameAr == post.governorate || g.nameEn == post.governorate,
          )
          .firstOrNull;
      final units = governorate == null
          ? const <AdministrativeUnit>[]
          : await ref.watch(administrativeUnitsProvider(governorate.id).future);

      return EditablePost(
        post: post,
        category: categories
            .where((c) => c.categoryId == post.categoryId)
            .firstOrNull,
        governorate: governorate,
        city: units
            .where((unit) => unit.id == location['administrativeUnitId'])
            .firstOrNull,
        buildingNumber: location['buildingNumber'] as String?,
        landmark: location['landmark'] as String?,
      );
    });
