import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/api_client_provider.dart';
import '../models/category_model.dart';

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final api = ref.watch(apiClientProvider);

  final response = await api.getList('/api/categories');

  return response
      .map(
        (item) => CategoryModel.fromJson(
          item as Map<String, dynamic>,
        ),
      )
      .toList();
});
