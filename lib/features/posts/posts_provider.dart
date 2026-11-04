import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final api = ApiClient();

  ref.onDispose(() {
    api.dispose();
  });

  return api;
});

final postsProvider =
    FutureProvider<List<dynamic>>((ref) async {
  final api = ref.watch(apiClientProvider);

  final response = await api.get('/posts');

return response['posts'] as List<dynamic>;
});