
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/api_client_provider.dart';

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
      id: (json['id'] as num).toInt(),
      nameAr: json['nameAr'] as String,
      nameEn: json['nameEn'] as String,
    );
  }

  String localizedName(String languageCode) {
    return languageCode == 'ar' ? nameAr : nameEn;
  }
}

class AdministrativeUnit {
  final int id;
  final String nameAr;
  final String nameEn;
  final String unitType;
  final int? parentId;

  const AdministrativeUnit({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.unitType,
    this.parentId,
  });

  factory AdministrativeUnit.fromJson(Map<String, dynamic> json) {
    return AdministrativeUnit(
      id: (json['id'] as num).toInt(),
      nameAr: json['nameAr'] as String,
      nameEn: json['nameEn'] as String,
      unitType: json['unitType'] as String,
      parentId: (json['parentId'] as num?)?.toInt(),
    );
  }

  String localizedName(String languageCode) {
    return languageCode == 'ar' ? nameAr : nameEn;
  }
}

final governoratesProvider = FutureProvider<List<Governorate>>((ref) async {
  final api = ref.watch(apiClientProvider);

  final response = await api.getList('/api/locations/governorates');

  final governorates = response
      .map(
        (item) => Governorate.fromJson(
          item as Map<String, dynamic>,
        ),
      )
      .toList();

  governorates.sort((a, b) => a.nameEn.compareTo(b.nameEn));

  return governorates;
});

final administrativeUnitsProvider =
    FutureProvider.family<List<AdministrativeUnit>, int>(
  (ref, governorateId) async {
    final api = ref.watch(apiClientProvider);

    final response = await api.getList(
      '/api/locations/children/$governorateId',
    );

    return response
        .map(
          (item) => AdministrativeUnit.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  },
);
