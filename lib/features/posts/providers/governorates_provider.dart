import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Governorate {
  final int id;
  final String nameAr;
  final String nameEn;

  const Governorate({
    required this.id,
    required this.nameAr,
    required this.nameEn,
  });

  factory Governorate.fromJson(Map<String, dynamic> json) {
    return Governorate(
      id: json['id'] as int,
      nameAr: json['nameAr'] as String,
      nameEn: json['nameEn'] as String,
    );
  }

  String localizedName(String languageCode) {
    return languageCode == 'ar' ? nameAr : nameEn;
  }
}

final governoratesProvider = FutureProvider<List<Governorate>>((ref) async {
  final jsonString = await rootBundle.loadString('governorates.json');

  final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;

  final governorates = decoded
      .map(
        (item) => Governorate.fromJson(
          item as Map<String, dynamic>,
        ),
      )
      .toList();

  governorates.sort((a, b) => a.nameEn.compareTo(b.nameEn));

  return governorates;
});