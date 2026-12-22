
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_settings_provider.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 20),
        children: [
          // Keep the F!en wordmark left-to-right in every language.
          const Center(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                'F!en',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          Text(
            l10n.language,
            textAlign: TextAlign.start,
            style: Theme.of(context).textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            initialValue: settings.locale.languageCode,
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsetsDirectional.fromSTEB(
                16,
                16,
                12,
                16,
              ),
            ),
            items: [
              DropdownMenuItem(
                value: 'en',
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(l10n.english),
                ),
              ),
              DropdownMenuItem(
                value: 'ar',
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(l10n.arabic),
                ),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                notifier.setLanguage(value);
              }
            },
          ),

          const SizedBox(height: 28),

          Text(
            l10n.appearance,
            textAlign: TextAlign.start,
            style: Theme.of(context).textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<ThemeMode>(
            initialValue: settings.themeMode,
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsetsDirectional.fromSTEB(
                16,
                16,
                12,
                16,
              ),
            ),
            items: [
              DropdownMenuItem(
                value: ThemeMode.system,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(l10n.systemDefault),
                ),
              ),
              DropdownMenuItem(
                value: ThemeMode.light,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(l10n.light),
                ),
              ),
              DropdownMenuItem(
                value: ThemeMode.dark,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(l10n.dark),
                ),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                notifier.setThemeMode(value);
              }
            },
          ),
        ],
      ),
    );
  }
}
