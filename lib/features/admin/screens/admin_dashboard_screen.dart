import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../admin_provider.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends ConsumerState<AdminDashboardScreen> {
  late Future<Map<String, dynamic>> _statisticsFuture;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  void _loadStatistics() {
    _statisticsFuture = ref
        .read(adminDashboardRepositoryProvider)
        .getStatistics();
  }
Future<void> _logout() async {
  try {
    await ref.read(adminAuthRepositoryProvider).logout();

    if (!mounted) return;

    context.go('/login');
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Logout failed: $e'),
      ),
    );
  }
}

  Future<void> _refresh() async {
    setState(_loadStatistics);
    await _statisticsFuture;
  }

  int _number(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Widget _statCard({
    required String title,
    required int value,
    required IconData icon,
  }) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 26, color: theme.colorScheme.primary),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value.toString(),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(title, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  /// Rows of equal-width cards whose height follows their content, so longer
  /// labels, narrow phones and larger system fonts always fit.
  Widget _statGrid(List<Widget> cards) {
    const spacing = 12.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 220).floor().clamp(2, 4);

        return Column(
          children: [
            for (var start = 0; start < cards.length; start += columns) ...[
              if (start > 0) const SizedBox(height: spacing),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = start; i < start + columns; i++) ...[
                      if (i > start) const SizedBox(width: spacing),
                      Expanded(
                        child: i < cards.length
                            ? cards[i]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }

  Widget _statisticsContent(Map<String, dynamic> data) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            'Welcome to F!en Admin',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Platform overview and statistics',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          _sectionTitle('Users Overview'),
          _statGrid(
            [
              _statCard(
                title: 'Total Users',
                value: _number(data, 'totalUsers'),
                icon: Icons.people_outline,
              ),
            ],
          ),
          _sectionTitle('Posts Overview'),
          _statGrid(
            [
              _statCard(
                title: 'Lost Posts',
                value: _number(data, 'totalLostPosts'),
                icon: Icons.search,
              ),
              _statCard(
                title: 'Found Posts',
                value: _number(data, 'totalFoundPosts'),
                icon: Icons.inventory_2_outlined,
              ),
              _statCard(
                title: 'Pending Posts',
                value: _number(data, 'pendingPosts'),
                icon: Icons.hourglass_empty,
              ),
              _statCard(
                title: 'Published Posts',
                value: _number(data, 'publishedPosts'),
                icon: Icons.public,
              ),
              _statCard(
                title: 'Matched Posts',
                value: _number(data, 'matchedPosts'),
                icon: Icons.link,
              ),
              _statCard(
                title: 'Completed Posts',
                value: _number(data, 'completedPosts'),
                icon: Icons.check_circle_outline,
              ),
            ],
          ),
          _sectionTitle('AI Matching Statistics'),
          _statGrid(
            [
              _statCard(
                title: 'Total AI Matches',
                value: _number(data, 'totalAIMatches'),
                icon: Icons.auto_awesome,
              ),
              _statCard(
                title: 'Pending',
                value: _number(data, 'pendingAIMatches'),
                icon: Icons.hourglass_top,
              ),
              _statCard(
                title: 'Notified',
                value: _number(data, 'notifiedAIMatches'),
                icon: Icons.notifications_active_outlined,
              ),
              _statCard(
                title: 'Confirmed',
                value: _number(data, 'confirmedAIMatches'),
                icon: Icons.verified_outlined,
              ),
              _statCard(
                title: 'Rejected',
                value: _number(data, 'rejectedAIMatches'),
                icon: Icons.cancel_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text('Admin Dashboard'),
  actions: [
    IconButton(
      tooltip: 'Logout',
      onPressed: _logout,
      icon: const Icon(Icons.logout),
    ),
  ],
),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _statisticsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load dashboard statistics.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(_loadStatistics);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('No dashboard data available.'),
            );
          }

          return _statisticsContent(snapshot.data!);
        },
      ),
    );
  }
}
