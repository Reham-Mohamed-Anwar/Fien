
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/providers/app_settings_provider.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const FienApp(),
    ),
  );
}

class FienApp extends ConsumerWidget {
  const FienApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);

    final locale = settings.locale;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'F!en',

      // Light and Dark themes with automatic font selection.
      theme: AppTheme.themeForLocale(
        brightness: Brightness.light,
        locale: locale,
      ),

      darkTheme: AppTheme.themeForLocale(
        brightness: Brightness.dark,
        locale: locale,
      ),

      themeMode: settings.themeMode,

      // Current application language.
      locale: locale,

      supportedLocales: AppLocalizations.supportedLocales,

      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      routerConfig: appRouter,
    );
  }
}
