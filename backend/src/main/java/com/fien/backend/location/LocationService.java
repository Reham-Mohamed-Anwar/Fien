
package com.fien.backend.location;

import com.fien.backend.location.dto.AdministrativeUnitResponse;
import com.fien.backend.location.dto.AdministrativeUnitSearchResponse;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class LocationService {

    private final AdministrativeUnitRepository repository;

    public LocationService(AdministrativeUnitRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public List<AdministrativeUnitResponse> getGovernorates() {
        return repository
            .findByUnitTypeAndActiveTrueOrderByNameArAsc(
                AdministrativeUnitType.GOVERNORATE
            )
            .stream()
            .map(this::toResponse)
            .toList();
    }

    @Transactional(readOnly = true)
    public List<AdministrativeUnitResponse> getChildren(Long parentId) {
        if (!repository.existsById(parentId)) {
            throw new IllegalArgumentException(
                "Administrative unit not found: " + parentId
            );
        }

        return repository
            .findByParent_IdAndActiveTrueOrderByNameArAsc(parentId)
            .stream()
            .map(this::toResponse)
            .toList();
    }

    @Transactional(readOnly = true)
    public List<AdministrativeUnitSearchResponse> search(String query) {
        if (query == null || query.isBlank()) {
            return List.of();
        }

        String normalizedQuery = query.trim();

        Map<Long, AdministrativeUnit> results = new LinkedHashMap<>();

        repository
            .findByNameArContainingIgnoreCaseAndActiveTrue(normalizedQuery)
            .forEach(unit -> results.put(unit.getId(), unit));

        repository
            .findByNameEnContainingIgnoreCaseAndActiveTrue(normalizedQuery)
            .forEach(unit -> results.put(unit.getId(), unit));

        return results.values()
            .stream()
            .sorted(Comparator.comparing(
                AdministrativeUnit::getNameAr,
                String.CASE_INSENSITIVE_ORDER
            ))
            .map(this::toSearchResponse)
            .toList();
    }

    @Transactional(readOnly = true)
    public List<AdministrativeUnitResponse> getHierarchy(Long unitId) {
        AdministrativeUnit current = repository.findById(unitId)
            .orElseThrow(() -> new IllegalArgumentException(
                "Administrative unit not found: " + unitId
            ));

        List<AdministrativeUnit> hierarchy = new ArrayList<>();

        while (current != null) {
            hierarchy.add(current);
            current = current.getParent();
        }

        List<AdministrativeUnitResponse> result = new ArrayList<>();

        for (int i = hierarchy.size() - 1; i >= 0; i--) {
            result.add(toResponse(hierarchy.get(i)));
        }

        return result;
    }

    private AdministrativeUnitResponse toResponse(
        AdministrativeUnit unit
    ) {
        return new AdministrativeUnitResponse(
            unit.getId(),
            unit.getNameAr(),
            unit.getNameEn(),
            unit.getUnitType(),
            unit.getParent() != null
                ? unit.getParent().getId()
                : null,
            unit.getLatitude(),
            unit.getLongitude()
        );
    }

    private AdministrativeUnitSearchResponse toSearchResponse(
        AdministrativeUnit unit
    ) {
        List<String> arabicPath = new ArrayList<>();
        List<String> englishPath = new ArrayList<>();

        AdministrativeUnit current = unit;

        while (current != null) {
            arabicPath.add(current.getNameAr());

            if (current.getNameEn() != null) {
                englishPath.add(current.getNameEn());
            }

            current = current.getParent();
        }

        java.util.Collections.reverse(arabicPath);
        java.util.Collections.reverse(englishPath);

        return new AdministrativeUnitSearchResponse(
            unit.getId(),
            unit.getNameAr(),
            unit.getNameEn(),
            unit.getUnitType(),
            String.join(" ← ", arabicPath),
            String.join(" ← ", englishPath)
        );
    }
}
