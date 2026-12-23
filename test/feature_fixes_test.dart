import 'dart:convert';

import 'package:fien/core/network/api_client.dart';
import 'package:fien/core/providers/api_client_provider.dart';
import 'package:fien/core/providers/app_settings_provider.dart';
import 'package:fien/core/routing/app_router.dart';
import 'package:fien/features/admin/admin_provider.dart';
import 'package:fien/features/admin/repositories/admin_dashboard_repository.dart';
import 'package:fien/features/admin/screens/admin_dashboard_screen.dart';
import 'package:fien/features/chat/chat_details_screen.dart';
import 'package:fien/features/chat/chat_provider.dart';
import 'package:fien/features/chat/conversations_screen.dart';
import 'package:fien/features/home/home_screen.dart';
import 'package:fien/features/matches/match_details_screen.dart';
import 'package:fien/features/notifications/notifications_provider.dart';
import 'package:fien/features/posts/my_posts_screen.dart';
import 'package:fien/features/posts/posts_provider.dart';
import 'package:fien/features/posts/screens/create_post_screen.dart';
import 'package:fien/features/posts/screens/post_details_screen.dart';
import 'package:fien/main.dart';
import 'package:fien/shared/widgets/fien_logo.dart';
import 'package:fien/shared/widgets/governorate_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory stand-in for the Spring Boot API.
class FakeBackend {
  int currentUserId = 1;
  bool failPublishing = false;
  int? failUpdatingWith;
  bool failLogin = false;
  bool failDeleting = false;
  bool failGovernorates = false;
  String? governorate;
  final List<Map<String, dynamic>> saved = [];
  Map<String, dynamic>? match;
  final Set<int> likedBy = {};
  final List<String> requests = [];
  final List<Map<String, dynamic>> conversations = [];
  final List<Map<String, dynamic>> notifications = [];
  final List<Map<String, dynamic>> messages = [];
  final Map<int, Map<String, dynamic>> posts = {5: post(5, 'Black wallet')};

  static Map<String, dynamic> post(int id, String title) => {
    'postId': id,
    'title': title,
    'description': 'Description of $title',
    'type': 'LOST',
    'categoryName': 'Bags',
    'governorate': 'Cairo',
    'city': 'Nasr City',
    'street': 'Street',
    'postDate': '2026-01-01',
    'status': 'PUBLISHED',
    'ownerId': 2,
    'ownerName': 'Other User',
  };

  int count(String request) => requests.where((r) => r == request).length;

  http.Response _json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  /// The signed-in user (1) and user 2 with one match, like the real API.
  void startMatch({required bool finder}) => match = {
    'matchId': 3,
    'status': 'NOTIFIED',
    'lostPost': post(5, 'Black wallet')..['ownerId'] = finder ? 2 : 1,
    'foundPost': post(6, 'Found wallet')
      ..['type'] = 'FOUND'
      ..['ownerId'] = finder ? 1 : 2,
    'finder': finder,
    'otherUserId': 2,
    'otherUserName': 'Other User',
    'availableActions': ['RESPOND_TO_MATCH'],
  };

  http.Response _handleMatch(http.Request request) {
    final match = this.match!;
    if (request.method == 'GET') return _json(match);

    switch (request.url.path) {
      case '/api/matches/3/respond':
        match['myResponse'] = (jsonDecode(request.body) as Map)['response'];
        match['availableActions'] = [];
      case '/api/matches/3/handover':
        match['handoverStatus'] = 'PENDING';
        match['availableActions'] = [];
      case '/api/matches/3/handover/confirm':
        match['handoverStatus'] = 'COMPLETED';
        match['availableActions'] = [];
      case '/api/matches/3/handover/reject':
        match['handoverStatus'] = 'CANCELLED';
        match['availableActions'] = [];
    }
    return _json(match);
  }

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    requests.add('${request.method} $path');

    if (path == '/api/auth/csrf') {
      return _json({'token': 't', 'headerName': 'X-XSRF-TOKEN'});
    }
    if (path == '/api/posts' && request.method == 'POST') {
      if (failPublishing) return _json({'message': 'Server error'}, 500);
      saved.add(jsonDecode(request.body) as Map<String, dynamic>);
      // Newest first, like the real endpoint.
      final old = Map.of(posts);
      posts
        ..clear()
        ..[9] = post(9, 'Freshly published')
        ..addAll(old);
      return _json(posts[9]!, 201);
    }
    if (path == '/api/posts') return _json(posts.values.toList());
    if (path == '/api/posts/my-posts') {
      return _json(posts.values.where((p) => p['ownerId'] == 1).toList());
    }
    if (path == '/api/categories') {
      return _json([
        {'categoryId': 1, 'categoryName': 'Bags', 'sensitive': false},
        {'categoryId': 2, 'categoryName': 'Documents', 'sensitive': true},
        {'categoryId': 7, 'categoryName': 'Other', 'sensitive': false},
      ]);
    }
    if (path == '/api/locations/governorates') {
      if (failGovernorates) return _json({}, 500);
      return _json([
        {'id': 1, 'nameAr': 'القاهرة', 'nameEn': 'Cairo'},
        {'id': 9, 'nameAr': 'البحيرة', 'nameEn': 'Beheira'},
      ]);
    }
    if (path == '/api/locations/children/1') {
      return _json([
        {
          'id': 2,
          'nameAr': 'مدينة نصر',
          'nameEn': 'Nasr City',
          'unitType': 'CITY',
          'parentId': 1,
        },
      ]);
    }
    if (path == '/api/locations/post-location') return _json({'id': 3});
    if (path == '/api/locations/4') {
      return _json({'id': 4, 'administrativeUnitId': 2, 'landmark': 'Metro'});
    }
    if (path == '/api/matches/with/2') {
      return _json([?match]);
    }
    if (path.startsWith('/api/matches/3') && match != null) {
      return _handleMatch(request);
    }
    if (path == '/api/users/2') {
      return _json({'userId': 2, 'userName': 'Other User'});
    }
    if (path == '/api/users/2/posts') return _json([]);
    if (path == '/api/auth/register' || path == '/api/auth/login') {
      saved.add(jsonDecode(request.body) as Map<String, dynamic>);
      return failLogin
          ? _json({'message': 'Incorrect login details'}, 401)
          : _json({'userId': 1});
    }
    if (path == '/api/auth/profile') {
      if (request.method == 'PUT') {
        saved.add(jsonDecode(request.body) as Map<String, dynamic>);
      }
      return _json({
        'userId': 1,
        'userName': 'Phone User',
        'email': null,
        'phoneNum': '01012345678',
        'governorate': governorate,
      });
    }
    if (path == '/api/chat/conversations/with/2') return _json({'id': 7});
    if (path == '/api/chat/conversations') return _json(conversations);
    if (path == '/api/chat/conversations/7') return _json(conversation(unread: 1));
    if (path == '/api/chat/conversations/8') return _json({}, 403);
    if (path == '/api/chat/conversations/7/messages') return _json(messages);
    if (path == '/api/chat/conversations/7/last-seen') {
      for (final c in conversations) {
        c['unreadCount'] = 0;
      }
      return _json({});
    }
    if (path.startsWith('/api/notifications/')) {
      if (request.method == 'PATCH') {
        notifications.first['read'] = true;
        return _json(notifications.first);
      }
      return _json(notifications);
    }
    if (path.endsWith('/like/status')) {
      return _json({'liked': likedBy.contains(currentUserId)});
    }
    if (path.endsWith('/like/count')) {
      return _json({'likesCount': likedBy.length});
    }
    if (path.endsWith('/like')) {
      final changed = request.method == 'POST'
          ? likedBy.add(currentUserId)
          : likedBy.remove(currentUserId);
      return changed ? _json({}) : _json({'message': 'conflict'}, 409);
    }
    final postId = int.tryParse(path.replaceFirst('/api/posts/', ''));
    if (postId != null && posts.containsKey(postId)) {
      if (request.method == 'DELETE') {
        if (failDeleting) return _json({'message': 'Handover pending'}, 409);
        posts.remove(postId);
        return http.Response('', 204);
      }
      if (request.method == 'PUT') {
        if (failUpdatingWith != null) return _json({}, failUpdatingWith!);
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        saved.add(body);
        posts[postId]!.addAll(body);
      }
      return _json(posts[postId]!);
    }
    return _json({'message': 'Not found'}, 404);
  }
}

Future<ProviderContainer> pumpApp(
  WidgetTester tester,
  FakeBackend backend,
) async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      apiClientProvider.overrideWithValue(
        ApiClient(baseUrl: 'http://test', client: MockClient(backend.handle)),
      ),
    ],
  );
  container.read(currentChatUserIdProvider.notifier).state = 1;

  appRouter.go('/home');
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const FienApp()),
  );
  await settle(tester);

  return container;
}

/// Polling timers never settle, so advance a fixed amount of time instead.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> closeApp(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(const SizedBox());
  container.dispose();
  await tester.pump(const Duration(seconds: 1));
}

Map<String, dynamic> conversation({required int unread}) => {
  'conversationId': 7,
  'otherUserId': 2,
  'otherUserName': 'Other User',
  'lastMessage': 'Hi',
  'lastMessageAt': '2026-01-01T10:00:00',
  'unreadCount': unread,
};

Map<String, dynamic> message(int id) => {
  'id': id,
  'conversationId': 7,
  'senderId': 2,
  'content': 'Message $id',
  'sentAt': '2026-01-01T10:00:00',
};

Map<String, dynamic> matchNotification(int? postId) => {
  'id': 1,
  'recipientUserId': 1,
  'postId': postId,
  'matchId': 3,
  'type': 'AI_MATCH',
  'content': 'A possible match was found',
  'read': false,
  'createdAt': '2026-01-01T10:00:00',
};

Map<String, dynamic> messageNotification(int? conversationId) =>
    matchNotification(null)..addAll({
      'type': 'NEW_MESSAGE',
      'matchId': null,
      'conversationId': conversationId,
    });

/// Own post 5, with a location, an image and an older date.
FakeBackend backendWithOwnPost() {
  final backend = FakeBackend();
  backend.posts[5]!.addAll({
    'ownerId': 1,
    'categoryId': 1,
    'locationId': 4,
    'governorate': 'القاهرة',
    'imageReference': '/uploads/posts/a.jpg',
  });
  return backend;
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  // A field that was just filled scrolls itself back into view first.
  await settle(tester);
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await settle(tester);
}

Future<void> chooseCategory(WidgetTester tester, String name) async {
  await tapOn(
    tester,
    find.byWidgetPredicate((w) => w is DropdownButtonFormField).first,
  );
  await tapOn(tester, find.text(name).last);
}

Future<void> confirmDialog(WidgetTester tester) =>
    tapOn(tester, find.byKey(const ValueKey('confirm-action')));

Future<void> publishPost(
  WidgetTester tester, {
  String category = 'Bags',
}) async {
  appRouter.push('/create-post');
  await settle(tester);

  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'Freshly published');
  await tester.enterText(fields.at(1), 'Description');

  Future<void> choose(Finder dropdown, String option) async {
    await tester.ensureVisible(dropdown);
    await settle(tester);
    await tester.tap(dropdown);
    await settle(tester);
    await tester.tap(find.text(option).last);
    await settle(tester);
  }

  await choose(
    find.byWidgetPredicate((w) => w is DropdownButtonFormField).first,
    category,
  );
  await tester.ensureVisible(find.byIcon(Icons.calendar_month_outlined));
  await settle(tester);
  await tester.tap(find.byIcon(Icons.calendar_month_outlined));
  await settle(tester);
  await tester.tap(find.text('OK'));
  await settle(tester);
  await choose(find.byKey(const ValueKey('governorate-dropdown')), 'Cairo');
  await choose(find.byKey(const ValueKey(1)), 'Nasr City');
  await tester.enterText(find.byType(TextFormField).last, 'Main Street');

  final publish = find.text('Publish Post');
  await tester.ensureVisible(publish);
  await settle(tester);
  await tester.tap(publish);
  await tester.tap(publish, warnIfMissed: false);
  await settle(tester);
}

class FakeDashboardRepository implements AdminDashboardRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<Map<String, dynamic>> getStatistics() async => {
    for (final key in [
      'totalUsers',
      'totalLostPosts',
      'totalFoundPosts',
      'pendingPosts',
      'publishedPosts',
      'matchedPosts',
      'completedPosts',
      'totalAIMatches',
      'pendingAIMatches',
      'notifiedAIMatches',
      'confirmedAIMatches',
      'rejectedAIMatches',
    ])
      key: 1234567,
  };
}

void main() {
  // A tall phone screen, so the long form can be filled like on a device.
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views;
    view.first
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
  });

  testWidgets('Message on a public profile opens the chat', (tester) async {
    final backend = FakeBackend();
    final container = await pumpApp(tester, backend);

    appRouter.push('/users/2');
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Message'));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(backend.count('POST /api/chat/conversations/with/2'), 1);
    expect(find.byType(ChatDetailsScreen).hitTestable(), findsOneWidget);

    await closeApp(tester, container);
  });

  testWidgets('a match notification opens the matched post', (tester) async {
    final backend = FakeBackend()..notifications.add(matchNotification(5));
    final container = await pumpApp(tester, backend);

    appRouter.push('/notifications');
    await settle(tester);
    await tester.tap(find.byType(ListTile));
    await settle(tester);

    expect(find.byType(PostDetailsScreen), findsOneWidget);
    expect(find.text('Description of Black wallet'), findsOneWidget);
    expect(backend.count('PATCH /api/notifications/1/read'), 1);

    // The owner can be contacted straight from the matched post.
    await tester.tap(find.widgetWithText(FilledButton, 'Message'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(ChatDetailsScreen).hitTestable(), findsOneWidget);

    await closeApp(tester, container);
  });

  for (final state in ['foreground', 'background', 'closed']) {
    testWidgets('a message notification opens its chat: $state', (
      tester,
    ) async {
      final backend = FakeBackend();
      var container = await pumpApp(tester, backend);

      if (state == 'background') {
        for (final next in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(next);
        }
      } else if (state == 'closed') {
        await closeApp(tester, container);
      }

      backend.messages.add(message(1));
      backend.notifications.add(messageNotification(7));

      if (state == 'background') {
        for (final next in [
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(next);
        }
      } else if (state == 'closed') {
        container = await pumpApp(tester, backend);
      }

      // The open app finds the new notification by itself.
      await tester.pump(const Duration(seconds: 15));
      await settle(tester);
      appRouter.push('/notifications');
      await settle(tester);
      await tester.tap(find.byType(ListTile));
      await settle(tester);

      final chat = tester.widget<ChatDetailsScreen>(
        find.byType(ChatDetailsScreen).hitTestable(),
      );
      expect(chat.conversationId, 7);
      expect(chat.otherUserId, 2);
      expect(find.text(message(1)['content'] as String), findsOneWidget);
      expect(backend.count('PATCH /api/notifications/1/read'), 1);
      expect(backend.count('POST /api/chat/conversations/with/2'), 0);

      // Back returns to the notifications.
      appRouter.pop();
      await settle(tester);
      expect(find.byType(ChatDetailsScreen), findsNothing);
      expect(tester.takeException(), isNull);

      await closeApp(tester, container);
    });
  }

  testWidgets('a message notification without an accessible chat', (
    tester,
  ) async {
    final backend = FakeBackend()..notifications.add(messageNotification(8));
    final container = await pumpApp(tester, backend);

    appRouter.push('/notifications');
    await settle(tester);
    await tester.tap(find.byType(ListTile));
    await settle(tester);
    expect(
      find.text('This conversation is no longer available.'),
      findsOneWidget,
    );
    expect(find.byType(ChatDetailsScreen), findsNothing);
    appRouter.pop();

    // An old notification does not know its chat: the list is shown.
    backend.notifications.single['conversationId'] = null;
    container.invalidate(notificationsProvider);
    await settle(tester);
    await tester.tap(find.byType(ListTile));
    await settle(tester);
    expect(find.byType(ConversationsScreen).hitTestable(), findsOneWidget);

    await closeApp(tester, container);
  });

  for (final postId in [null, 404]) {
    testWidgets('a match with missing post $postId explains it', (
      tester,
    ) async {
      final backend = FakeBackend()
        ..notifications.add(matchNotification(postId));
      final container = await pumpApp(tester, backend);

      appRouter.push('/notifications');
      await settle(tester);
      await tester.tap(find.byType(ListTile));
      await settle(tester);

      expect(find.text('This post is no longer available.'), findsOneWidget);

      await closeApp(tester, container);
    });
  }

  testWidgets('the unread badge follows new and read messages', (tester) async {
    final backend = FakeBackend();
    final container = await pumpApp(tester, backend);
    Badge badge() => tester.widget<Badge>(find.byType(Badge).first);

    expect(badge().isLabelVisible, isFalse);

    backend.messages.add(message(1));
    backend.conversations.addAll([
      conversation(unread: 2),
      conversation(unread: 1)..['conversationId'] = 8,
    ]);
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
    expect(badge().isLabelVisible, isTrue);
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('3')),
      findsWidgets,
    );

    appRouter.push('/chat/7/2');
    await settle(tester);

    // A message that arrives while the chat is open is read, exactly once.
    final seenBefore = backend.count(
      'POST /api/chat/conversations/7/last-seen',
    );
    backend.messages.add(message(2));
    backend.conversations.first['unreadCount'] = 1;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(
      backend.count('POST /api/chat/conversations/7/last-seen'),
      seenBefore + 1,
    );

    appRouter.pop();
    await settle(tester);
    expect(badge().isLabelVisible, isFalse);

    await closeApp(tester, container);
  });

  testWidgets('likes belong to the signed-in user', (tester) async {
    final backend = FakeBackend();
    final container = await pumpApp(tester, backend);
    appRouter.go('/posts');
    await settle(tester);

    Future<void> tapHeart(IconData icon) async {
      await tester.ensureVisible(find.byIcon(icon));
      await settle(tester);
      await tester.tap(find.byIcon(icon));
      await settle(tester);
    }

    await tapHeart(Icons.favorite_border_rounded);
    expect(backend.likedBy, {1});
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    // Another account signs in on the same device.
    container.read(currentChatUserIdProvider.notifier).state = null;
    await settle(tester);
    backend.currentUserId = 2;
    container.read(currentChatUserIdProvider.notifier).state = 2;
    await settle(tester);

    await tapHeart(Icons.favorite_border_rounded);
    expect(backend.likedBy, {1, 2});

    await tapHeart(Icons.favorite_rounded);
    expect(backend.likedBy, {1});

    await closeApp(tester, container);
  });

  testWidgets('publishing returns Home and shows the new post', (tester) async {
    final backend = FakeBackend();
    // Items lost more recently must not hide the newly published post.
    for (final id in [6, 7, 8]) {
      backend.posts[id] = FakeBackend.post(id, 'Older post $id')
        ..['postDate'] = '2026-06-0$id';
    }
    final container = await pumpApp(tester, backend);

    await publishPost(tester);

    expect(backend.count('POST /api/posts'), 1);
    expect(find.byType(CreatePostScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Freshly published'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await closeApp(tester, container);
  });

  testWidgets('a failed publish stays on the form', (tester) async {
    final backend = FakeBackend()..failPublishing = true;
    final container = await pumpApp(tester, backend);

    await publishPost(tester);

    expect(find.byType(CreatePostScreen), findsOneWidget);
    expect(find.text('Publish Post'), findsOneWidget);
    expect(find.text('Freshly published'), findsOneWidget);

    await closeApp(tester, container);
  });

  for (final (size, textScale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(412, 915), 1.3),
    (const Size(1280, 800), 1.0),
  ]) {
    testWidgets('admin dashboard fits $size at text scale $textScale', (
      tester,
    ) async {
      tester.view.physicalSize = size;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adminDashboardRepositoryProvider.overrideWithValue(
              FakeDashboardRepository(),
            ),
          ],
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: const AdminDashboardScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(find.text('Rejected'), 200);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('"Other" can be chosen and filtered like any category', (
    tester,
  ) async {
    final backend = FakeBackend();
    final container = await pumpApp(tester, backend);
    expect(find.text('Other'), findsOneWidget);

    await publishPost(tester, category: 'Other');
    expect(backend.saved.single['categoryId'], 7);

    // Offered as a filter although no loaded post uses it.
    appRouter.go('/posts');
    await settle(tester);
    await tapOn(tester, find.byIcon(Icons.tune_rounded).last);
    await tapOn(
      tester,
      find.byWidgetPredicate((w) => w is DropdownButtonFormField).last,
    );
    expect(find.text('Other'), findsWidgets);
    expect(find.text('Sensitive Item'), findsWidgets);
    expect(find.text('Documents'), findsNothing);
    await tapOn(tester, find.text('Other').last);
    await tapOn(tester, find.text('Apply Filters'));
    expect(find.text('Black wallet'), findsNothing);

    await closeApp(tester, container);
  });

  testWidgets('sensitive items warn and cannot have a photo', (tester) async {
    final backend = FakeBackend();
    final container = await pumpApp(tester, backend);

    appRouter.push('/create-post');
    await settle(tester);
    expect(find.text('Protect personal information'), findsNothing);
    await chooseCategory(tester, 'Sensitive Item');
    expect(find.text('Protect personal information'), findsOneWidget);
    expect(find.text('Add a photo'), findsNothing);
    expect(find.text('Unavailable for this category'), findsOneWidget);
    appRouter.pop();
    await settle(tester);

    await publishPost(tester, category: 'Sensitive Item');
    expect(find.text('Post published successfully!'), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(backend.saved.single['categoryId'], 2);
    expect(backend.saved.single['imageReference'], isNull);

    await closeApp(tester, container);
  });

  testWidgets('a sensitive post is labelled and an old one can be published', (tester) async {
    final backend = backendWithOwnPost();
    backend.posts[5]!.addAll({
      'categoryName': 'Documents',
      'sensitive': true,
      'status': 'PENDING',
    });
    final container = await pumpApp(tester, backend);

    appRouter.push('/posts/5');
    await settle(tester);
    expect(find.text('Sensitive Item'), findsOneWidget);
    expect(find.text('Not published yet'), findsOneWidget);

    backend.posts[5]!['status'] = 'PUBLISHED';
    container.invalidate(postDetailsProvider(5));
    await settle(tester);
    expect(find.text('Not published yet'), findsNothing);
    expect(find.text('Protect personal information'), findsOneWidget);

    await closeApp(tester, container);
  });

  testWidgets('editing keeps what was not changed', (tester) async {
    final backend = backendWithOwnPost();
    final container = await pumpApp(tester, backend);

    appRouter.push('/posts/5');
    await settle(tester);
    await tapOn(tester, find.text('Edit post'));

    expect(find.byType(CreatePostScreen), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Brown wallet');
    await tapOn(tester, find.byKey(const ValueKey('submit-post')));

    expect(backend.saved.single, {
      'title': 'Brown wallet',
      'description': 'Description of Black wallet',
      'postDate': '2026-01-01',
      'categoryId': 1,
      'locationId': 4,
      'imageReference': '/uploads/posts/a.jpg',
    });
    expect(backend.count('POST /api/locations/post-location'), 0);

    // Back on the details, and the feed is up to date too.
    expect(find.byType(CreatePostScreen), findsNothing);
    expect(find.text('Post updated.'), findsOneWidget);
    expect(find.text('Brown wallet'), findsOneWidget);
    final feed = await container.read(postsProvider.future);
    expect(feed.single.title, 'Brown wallet');

    await closeApp(tester, container);
  });

  testWidgets('editing changes location and drops a forbidden photo', (
    tester,
  ) async {
    final backend = backendWithOwnPost();
    final container = await pumpApp(tester, backend);

    appRouter.push('/posts/5/edit');
    await settle(tester);
    await chooseCategory(tester, 'Sensitive Item');
    await tester.ensureVisible(find.byType(TextFormField).last);
    await tester.enterText(find.byType(TextFormField).last, 'New street');
    await tapOn(tester, find.byKey(const ValueKey('submit-post')));

    expect(backend.saved.single['categoryId'], 2);
    expect(backend.saved.single['imageReference'], isNull);
    expect(backend.saved.single['locationId'], 3);

    await closeApp(tester, container);
  });

  testWidgets('a failed edit keeps the form and explains why', (tester) async {
    final backend = backendWithOwnPost()..failUpdatingWith = 409;
    final container = await pumpApp(tester, backend);

    appRouter.push('/posts/5/edit');
    await settle(tester);

    // Required fields are checked before anything is sent.
    await tester.enterText(find.byType(TextFormField).first, ' ');
    await tapOn(tester, find.byKey(const ValueKey('submit-post')));
    expect(backend.count('PUT /api/posts/5'), 0);

    await tester.enterText(find.byType(TextFormField).first, 'New title');
    await tapOn(tester, find.byKey(const ValueKey('submit-post')));
    expect(find.text("A completed post can't be edited."), findsOneWidget);
    expect(find.byType(CreatePostScreen), findsOneWidget);
    expect(find.text('New title'), findsOneWidget);

    await closeApp(tester, container);
  });

  testWidgets("other users' and completed posts cannot be edited", (
    tester,
  ) async {
    final backend = FakeBackend();
    backend.posts[5]!.addAll({'locationId': 4, 'categoryId': 1});
    backend.posts[6] = FakeBackend.post(6, 'Returned')
      ..addAll({'ownerId': 1, 'locationId': 4, 'status': 'COMPLETED'});
    final container = await pumpApp(tester, backend);

    appRouter.push('/posts/5');
    await settle(tester);
    expect(find.text('Edit post'), findsNothing);
    appRouter.push('/posts/5/edit');
    await settle(tester);
    expect(find.byType(CreatePostScreen), findsNothing);
    expect(find.text('You can only edit your own posts.'), findsOneWidget);

    appRouter.push('/posts/6/edit');
    await settle(tester);
    expect(find.text("A completed post can't be edited."), findsOneWidget);

    await closeApp(tester, container);
  });

  testWidgets('the finder confirms the match and requests the handover', (
    tester,
  ) async {
    final backend = FakeBackend()..startMatch(finder: true);
    final container = await pumpApp(tester, backend);

    // From the chat with the other user.
    appRouter.push('/chat/7/2');
    await settle(tester);
    expect(find.text('Possible match'), findsOneWidget);
    await tapOn(tester, find.text('Found wallet'));
    expect(find.byType(MatchDetailsScreen), findsOneWidget);
    expect(find.text('Confirm and send request'), findsNothing);

    // Nothing is sent when the dialog is cancelled.
    await tapOn(tester, find.widgetWithText(FilledButton, "It's a match"));
    await tapOn(tester, find.text('Cancel'));
    expect(backend.count('POST /api/matches/3/respond'), 0);

    await tapOn(tester, find.widgetWithText(FilledButton, "It's a match"));
    await confirmDialog(tester);
    expect(backend.count('POST /api/matches/3/respond'), 1);
    expect(find.widgetWithText(FilledButton, "It's a match"), findsNothing);

    // The other user confirms; the open screen finds out by itself.
    backend.match!.addAll({
      'status': 'CONFIRMED',
      'otherResponse': 'CONFIRMED',
      'availableActions': ['REQUEST_HANDOVER'],
    });
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);

    await tapOn(
      tester,
      find.widgetWithText(FilledButton, 'Confirm and send request'),
    );
    await confirmDialog(tester);
    expect(backend.count('POST /api/matches/3/handover'), 1);
    expect(find.text('Waiting for confirmation'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);

    await tapOn(tester, find.text('Back to conversation'));
    expect(find.byType(ChatDetailsScreen).hitTestable(), findsOneWidget);
    expect(find.text('Waiting for confirmation'), findsOneWidget);

    await closeApp(tester, container);
  });

  for (final confirm in [true, false]) {
    testWidgets('the receiver answers the handover request: $confirm', (
      tester,
    ) async {
      final backend = FakeBackend()..startMatch(finder: false);
      backend.match!.addAll({
        'status': 'CONFIRMED',
        'handoverStatus': 'PENDING',
        'availableActions': ['CONFIRM_RECEIPT', 'REJECT_HANDOVER'],
      });
      backend.notifications.add(
        matchNotification(5)
          ..addAll({'type': 'GENERAL', 'content': 'Did you receive it?'}),
      );
      final container = await pumpApp(tester, backend);

      appRouter.push('/notifications');
      await settle(tester);
      await tapOn(tester, find.text('Did you receive it?'));
      expect(find.byType(MatchDetailsScreen), findsOneWidget);

      await tapOn(
        tester,
        find.text(confirm ? 'Confirm receipt' : 'Reject request'),
      );
      await confirmDialog(tester);

      expect(
        backend.count(
          'POST /api/matches/3/handover/${confirm ? 'confirm' : 'reject'}',
        ),
        1,
      );
      if (confirm) {
        expect(find.text('Item returned'), findsWidgets);
        await tapOn(tester, find.text('See my posts'));
        expect(find.byType(MyPostsScreen), findsOneWidget);
      } else {
        expect(find.text('Request rejected'), findsOneWidget);
        expect(find.text('Confirm receipt'), findsNothing);
      }
      expect(tester.takeException(), isNull);

      await closeApp(tester, container);
    });
  }

  testWidgets('a match that changed meanwhile shows the latest status', (
    tester,
  ) async {
    final backend = FakeBackend()..startMatch(finder: true);
    final container = await pumpApp(tester, backend);
    appRouter.push('/matches/3');
    await settle(tester);

    await tapOn(tester, find.widgetWithText(OutlinedButton, 'Not a match'));
    backend.match = null; // The server answers 404 from now on.
    await confirmDialog(tester);

    expect(
      find.text('The status has changed. The latest status is shown now.'),
      findsOneWidget,
    );
    expect(find.text("It's a match"), findsNothing);

    await closeApp(tester, container);
  });

  testWidgets('new screens fit in Arabic', (tester) async {
    final backend = backendWithOwnPost()..startMatch(finder: true);
    final container = await pumpApp(tester, backend);
    await container.read(appSettingsProvider.notifier).setLanguage('ar');
    await settle(tester);

    appRouter.push('/matches/3');
    await settle(tester);
    expect(find.text('نعم، متطابقان'), findsOneWidget);
    appRouter.push('/posts/5/edit');
    await settle(tester);
    expect(find.text('حفظ التغييرات'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await closeApp(tester, container);
  });

  testWidgets('my messages show one dot, two dots, then seen', (tester) async {
    final backend = FakeBackend();
    final mine = message(1)..['senderId'] = 1;
    backend.messages.addAll([mine, message(2)]);
    final container = await pumpApp(tester, backend);
    appRouter.push('/chat/7/2');
    await settle(tester);

    Color? color(int dot) {
      final box = tester.widget<Container>(find.byKey(ValueKey('dot-$dot')));
      return (box.decoration! as BoxDecoration).color;
    }

    // Only my message has a receipt.
    expect(find.bySemanticsLabel('Sent'), findsOneWidget);
    expect(find.byKey(const ValueKey('dot-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('dot-1')), findsNothing);
    final unseen = color(0);

    // The open chat follows the changes by itself.
    mine['deliveredAt'] = '2026-01-01T10:01:00';
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.bySemanticsLabel('Delivered'), findsOneWidget);
    expect(color(1), unseen);

    mine['seenAt'] = '2026-01-01T10:02:00';
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.bySemanticsLabel('Seen'), findsOneWidget);
    expect(color(0), isNot(unseen));
    expect(color(1), color(0));

    await closeApp(tester, container);
  });

  testWidgets('a message is not seen while the app is in the background', (
    tester,
  ) async {
    final backend = FakeBackend();
    final container = await pumpApp(tester, backend);
    appRouter.push('/chat/7/2');
    await settle(tester);
    const seen = 'POST /api/chat/conversations/7/last-seen';
    final before = backend.count(seen);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    backend.messages.add(message(1));
    container.invalidate(conversationMessagesProvider(7));
    await settle(tester);
    expect(backend.count(seen), before);

    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(backend.count(seen), before + 1);

    await closeApp(tester, container);
  });

  testWidgets('the owner deletes a post from My Posts', (tester) async {
    final backend = backendWithOwnPost()..failDeleting = true;
    final container = await pumpApp(tester, backend);
    appRouter.go('/profile/my-posts');
    await settle(tester);

    await tapOn(tester, find.text('Delete post'));
    await tapOn(tester, find.text('Cancel'));
    expect(backend.count('DELETE /api/posts/5'), 0);

    await tapOn(tester, find.text('Delete post'));
    await confirmDialog(tester);
    expect(find.text('Handover pending'), findsOneWidget);
    expect(find.text('Black wallet'), findsOneWidget);

    backend.failDeleting = false;
    await tapOn(tester, find.text('Delete post'));
    await confirmDialog(tester);
    expect(find.text('Black wallet'), findsNothing);
    expect(find.text('No posts yet'), findsOneWidget);

    await closeApp(tester, container);
  });

  testWidgets('deleting from the details goes back', (tester) async {
    final backend = backendWithOwnPost();
    final container = await pumpApp(tester, backend);
    appRouter.push('/posts/5');
    await settle(tester);
    expect(find.byType(PostDetailsScreen), findsOneWidget);

    await tapOn(tester, find.text('Delete post'));
    await confirmDialog(tester);
    expect(find.byType(PostDetailsScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Black wallet'), findsNothing);

    await closeApp(tester, container);
  });

  testWidgets("other users' posts have no delete button", (tester) async {
    final container = await pumpApp(tester, FakeBackend());
    appRouter.push('/posts/5');
    await settle(tester);
    expect(find.text('Black wallet'), findsWidgets);
    expect(find.text('Delete post'), findsNothing);
    await closeApp(tester, container);
  });

  group('registration and login', () {
    Finder field(String key) => find.byKey(ValueKey(key));
    Finder labelled(String label) => find.widgetWithText(TextFormField, label);
    Finder button(String text) => find.widgetWithText(ElevatedButton, text);
    const missing = 'Enter an email or a phone number';

    Future<ProviderContainer> openRegister(
      WidgetTester tester,
      FakeBackend backend,
    ) async {
      final container = await pumpApp(tester, backend);
      appRouter.go('/login');
      await settle(tester);
      await tapOn(tester, find.text("Don't have an account? Register"));
      await tester.enterText(labelled('Username'), 'Phone User');
      await tester.enterText(labelled('Password'), 'test-password1');
      // The date is chosen, never typed.
      await tapOn(tester, field('date-of-birth'));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tapOn(tester, find.text('2001'));
      await tapOn(tester, find.text('15'));
      await tapOn(tester, find.text('OK'));
      expect(find.text('15/01/2001'), findsOneWidget);
      expect(find.text('Choose your governorate'), findsNothing);
      await tapOn(tester, find.byType(GovernorateField));
      await tapOn(tester, find.text('Cairo').last);
      return container;
    }

    for (final (email, phone) in [
      ('', '01012345678'),
      ('user@example.com', ''),
      ('user@example.com', '01012345678'),
    ]) {
      testWidgets('email "$email" and phone "$phone" are enough', (
        tester,
      ) async {
        final backend = FakeBackend();
        final container = await openRegister(tester, backend);

        await tapOn(tester, button('Create Account'));
        expect(find.text(missing), findsNWidgets(2));
        expect(backend.saved, isEmpty);

        await tester.enterText(field('register-email'), email);
        await tester.enterText(field('register-phone'), phone);
        await tapOn(tester, button('Create Account'));
        expect(backend.saved.single['email'], email);
        expect(backend.saved.single['phoneNum'], phone);
        expect(backend.saved.single['dateOfBirth'], '2001-01-15');
        expect(backend.saved.single['governorate'], 'Cairo');

        // The login form is already filled with it.
        final login = email.isEmpty ? phone : email;
        expect(
          tester.widget<TextFormField>(field('login')).controller!.text,
          login,
        );
        await tester.enterText(labelled('Password'), 'test-password1');
        await tapOn(tester, button('Login'));
        expect(backend.saved.last, {
          'login': login,
          'password': 'test-password1',
        });
        expect(find.byType(HomeScreen), findsOneWidget);

        await closeApp(tester, container);
      });
    }

    testWidgets('invalid values and wrong logins are explained', (
      tester,
    ) async {
      final backend = FakeBackend()..failLogin = true;
      final container = await openRegister(tester, backend);

      await tester.enterText(field('register-email'), 'user');
      await tester.enterText(field('register-phone'), 'abc');
      await tapOn(tester, button('Create Account'));
      expect(find.text('Enter a valid email'), findsOneWidget);
      expect(find.text('Enter a valid phone number'), findsOneWidget);
      expect(backend.saved, isEmpty);

      await tapOn(tester, find.text('Already have an account? Login'));
      await tester.enterText(field('login'), '01012345678');
      await tapOn(tester, button('Login'));
      expect(find.text('Incorrect login details'), findsOneWidget);

      await closeApp(tester, container);
    });

    testWidgets('a weak password and a missing governorate are refused', (
      tester,
    ) async {
      final backend = FakeBackend()..failGovernorates = true;
      final container = await pumpApp(tester, backend);
      appRouter.go('/login');
      await settle(tester);
      expect(find.byType(FienLogo), findsOneWidget);
      await tapOn(tester, find.text("Don't have an account? Register"));

      // The rule is visible before anything goes wrong.
      final rule = find.textContaining('letters, numbers and symbols');
      expect(rule, findsOneWidget);
      for (final weak in ['a1@', 'password@', 'password1', '12345678@']) {
        await tester.enterText(labelled('Password'), weak);
        await tapOn(tester, button('Create Account'));
        final error = tester.state<FormFieldState<String>>(
          labelled('Password'),
        );
        expect(error.errorText, isNotNull, reason: weak);
      }
      await tester.enterText(labelled('Password'), 'password1@');
      await tapOn(tester, button('Create Account'));
      expect(
        tester.state<FormFieldState<String>>(labelled('Password')).errorText,
        isNull,
      );
      expect(find.text('Choose your governorate'), findsOneWidget);
      expect(backend.saved, isEmpty);

      backend.failGovernorates = false;
      await tapOn(tester, find.textContaining('Could not load governorates'));
      await tapOn(tester, find.byType(GovernorateField));
      await tapOn(tester, find.text('Beheira').last);
      expect(find.text('Beheira'), findsOneWidget);

      await closeApp(tester, container);
    });

    for (final (saved, chosen, expected) in [
      ('behira', null, 'behira'),
      ('beheira', null, 'beheira'),
      ('behira', 'Cairo', 'Cairo'),
    ]) {
      testWidgets('profile governorate "$saved" becomes "$expected"', (
        tester,
      ) async {
        final backend = FakeBackend()..governorate = saved;
        final container = await pumpApp(tester, backend);
        appRouter.go('/profile');
        await settle(tester);
        await tapOn(tester, find.text('Edit Profile'));

        // A misspelled old value stays visible; a known one is selected.
        final shown = saved == 'beheira' ? 'Beheira' : saved;
        expect(
          find.descendant(
            of: find.byType(GovernorateField),
            matching: find.text(shown),
          ),
          findsOneWidget,
        );
        if (chosen != null) {
          await tapOn(tester, find.byType(GovernorateField));
          await tapOn(tester, find.text(chosen).last);
        }
        await tapOn(tester, find.text('Save'));
        expect(backend.saved.single['governorate'], expected);

        await closeApp(tester, container);
      });
    }

    testWidgets('the profile of a phone-only account shows its number', (
      tester,
    ) async {
      final container = await pumpApp(tester, FakeBackend());
      appRouter.go('/profile');
      await settle(tester);
      expect(find.text('01012345678'), findsWidgets);

      await tapOn(tester, find.text('Edit Profile'));
      await tester.enterText(labelled('Phone Number'), '');
      await tapOn(tester, find.text('Save'));
      expect(find.text('You log in with this number'), findsOneWidget);
      await tapOn(tester, find.text('Cancel'));
      expect(tester.takeException(), isNull);

      await closeApp(tester, container);
    });
  });
}
