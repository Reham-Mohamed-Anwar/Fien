import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/providers/api_client_provider.dart';
import '../chat/chat_provider.dart';
import 'match_model.dart';

class MatchRepository {
  final ApiClient _api;

  MatchRepository(this._api);

  Future<MatchModel> getMatch(int matchId) async =>
      MatchModel.fromJson(await _api.get('/api/matches/$matchId'));

  Future<List<MatchModel>> getMatchesWith(int otherUserId) async {
    final response = await _api.getList('/api/matches/with/$otherUserId');

    return response
        .map((json) => MatchModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> requestHandover(int matchId) =>
      _api.post('/api/matches/$matchId/handover');

  Future<void> confirmReceipt(int matchId) =>
      _api.post('/api/matches/$matchId/handover/confirm');

  Future<void> rejectHandover(int matchId) =>
      _api.post('/api/matches/$matchId/handover/reject');
}

final matchRepositoryProvider = Provider<MatchRepository>(
  (ref) => MatchRepository(ref.watch(apiClientProvider)),
);

// The other user can act at any time, so open screens refresh themselves.
void _refreshPeriodically(Ref ref) {
  final timer = Timer.periodic(
    const Duration(seconds: 10),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
}

/// One match, or null when it does not exist or belongs to other users.
final matchDetailsProvider = FutureProvider.autoDispose
    .family<MatchModel?, int>((ref, matchId) async {
      if (ref.watch(currentChatUserIdProvider) == null) return null;

      final repository = ref.watch(matchRepositoryProvider);
      _refreshPeriodically(ref);

      try {
        return await repository.getMatch(matchId);
      } on ApiException catch (e) {
        if (e.statusCode == 404 || e.statusCode == 403) return null;
        rethrow;
      }
    });

/// Open and confirmed matches with another user, for the chat with them.
final matchesWithUserProvider = FutureProvider.autoDispose
    .family<List<MatchModel>, int>((ref, otherUserId) async {
      if (ref.watch(currentChatUserIdProvider) == null) return [];

      final repository = ref.watch(matchRepositoryProvider);
      _refreshPeriodically(ref);

      return repository.getMatchesWith(otherUserId);
    });
