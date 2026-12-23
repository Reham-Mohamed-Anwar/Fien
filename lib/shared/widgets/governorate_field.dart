import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/posts/providers/governorates_provider.dart';

/// Lets the user choose one of the server's governorates.
class GovernorateField extends ConsumerWidget {
  /// The saved name. Older accounts typed it, so it may not be in the list;
  /// it is then shown and kept until another one is chosen.
  final String? value;
  final ValueChanged<String> onChanged;
  final bool required;

  const GovernorateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.required = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final governoratesAsync = ref.watch(governoratesProvider);
    final governorates = governoratesAsync.value ?? const <Governorate>[];
    final languageCode = Localizations.localeOf(context).languageCode;

    final current = (value ?? '').trim();
    final selected = governorates
        .where(
          (g) =>
              g.nameEn.toLowerCase() == current.toLowerCase() ||
              g.nameAr == current,
        )
        .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          // Built again when the list arrives, to select the saved one.
          key: ValueKey(governorates.length),
          initialValue: selected?.nameEn,
          isExpanded: true,
          menuMaxHeight: 360,
          // The same text style as the typed fields around it.
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: const InputDecoration(
            labelText: 'Governorate',
            border: OutlineInputBorder(),
          ),
          hint: current.isEmpty ? null : Text(current),
          items: [
            for (final governorate in governorates)
              DropdownMenuItem(
                value: governorate.nameEn,
                child: Text(governorate.localizedName(languageCode)),
              ),
          ],
          onChanged: governorates.isEmpty
              ? null
              : (name) {
                  if (name != null) onChanged(name);
                },
          validator: (name) => required && name == null && current.isEmpty
              ? 'Choose your governorate'
              : null,
        ),
        if (governoratesAsync.hasError)
          TextButton.icon(
            onPressed: () => ref.invalidate(governoratesProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Could not load governorates. Try again'),
          ),
      ],
    );
  }
}
