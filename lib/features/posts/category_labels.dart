import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Categories come from the database by their English name. Names without a
/// translation are shown as they are.
String categoryLabel(AppLocalizations l10n, String category) {
  return switch (category) {
    'Bags' => l10n.bags,
    'Electronics' => l10n.electronics,
    'Accessories' => l10n.accessories,
    'Clothing' => l10n.clothing,
    'Books & Stationery' => l10n.booksAndStationery,
    'Keys' => l10n.keys,
    'Keys & Others' => l10n.keysAndOthers,
    'Identification' => l10n.identification,
    // The stored name stays "Documents", so existing posts keep working.
    'Documents' => l10n.sensitiveItem,
    'Official Documents' => l10n.officialDocuments,
    'Other' => l10n.other,
    _ => category,
  };
}

IconData categoryIcon(String category) {
  return switch (category) {
    'Bags' => Icons.backpack_outlined,
    'Electronics' => Icons.devices_outlined,
    'Accessories' => Icons.watch_outlined,
    'Clothing' => Icons.checkroom_outlined,
    'Books & Stationery' => Icons.menu_book_outlined,
    'Keys' || 'Keys & Others' => Icons.key_outlined,
    'Identification' => Icons.badge_outlined,
    'Documents' => Icons.shield_outlined,
    'Official Documents' => Icons.description_outlined,
    _ => Icons.category_outlined,
  };
}
