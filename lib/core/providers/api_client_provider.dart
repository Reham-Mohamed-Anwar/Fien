
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final api = ApiClient();
  ref.onDispose(api.dispose);
  return api;
});

final adminApiClientProvider = Provider<ApiClient>((ref) {
  final api = ApiClient();
  ref.onDispose(api.dispose);
  return api;
});
