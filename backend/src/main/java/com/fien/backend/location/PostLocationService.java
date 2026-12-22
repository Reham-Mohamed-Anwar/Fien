package com.fien.backend.location;

import com.fien.backend.location.dto.CreateLocationRequest;
import com.fien.backend.location.dto.LocationResponse;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

@Service
public class PostLocationService {

    private final LocationRepository locationRepository;
    private final AdministrativeUnitRepository unitRepository;

    public PostLocationService(
        LocationRepository locationRepository,
        AdministrativeUnitRepository unitRepository
    ) {
        this.locationRepository = locationRepository;
        this.unitRepository = unitRepository;
    }

    @Transactional
    public LocationResponse createLocation(CreateLocationRequest request) {

        validateCoordinates(request);

        AdministrativeUnit selectedUnit = unitRepository
            .findById(request.administrativeUnitId())
            .orElseThrow(() -> new IllegalArgumentException(
                "Administrative unit not found: "
                    + request.administrativeUnitId()
            ));

        if (!isSelectableLocationUnit(selectedUnit.getUnitType())) {
            throw new IllegalArgumentException(
                "Please select a city, markaz, or qism"
            );
        }

        List<AdministrativeUnit> hierarchy =
            buildHierarchy(selectedUnit);

        AdministrativeUnit governorate = hierarchy.stream()
            .filter(unit ->
                unit.getUnitType() == AdministrativeUnitType.GOVERNORATE
            )
            .findFirst()
            .orElseThrow(() -> new IllegalArgumentException(
                "Selected location has no governorate"
            ));

        AdministrativeUnit cityOrMarkaz = hierarchy.stream()
            .filter(unit ->
                unit.getUnitType() == AdministrativeUnitType.CITY
                    || unit.getUnitType() == AdministrativeUnitType.MARKAZ
                    || unit.getUnitType()
                        == AdministrativeUnitType.MARKAZ_AND_CITY
                    || unit.getUnitType() == AdministrativeUnitType.QISM
            )
            .findFirst()
            .orElse(null);

        String cityName = cityOrMarkaz != null
            ? cityOrMarkaz.getNameAr()
            : governorate.getNameAr();

        String street = request.street();

        if ((street == null || street.isBlank())
                && selectedUnit.getUnitType()
                    == AdministrativeUnitType.STREET) {
            street = selectedUnit.getNameAr();
        }

        Location location = new Location();

        location.setGovernorate(governorate.getNameAr());
        location.setCity(cityName);
        location.setStreet(street);
        location.setAdministrativeUnit(selectedUnit);
        location.setBuildingNumber(request.buildingNumber());
        location.setLandmark(request.landmark());
        location.setLatitude(request.latitude());
        location.setLongitude(request.longitude());

        Location savedLocation = locationRepository.save(location);

        return toResponse(savedLocation, hierarchy);
    }

    @Transactional(readOnly = true)
    public LocationResponse getLocation(Long locationId) {

        Location location = locationRepository.findById(locationId)
            .orElseThrow(() -> new IllegalArgumentException(
                "Location not found: " + locationId
            ));

List<AdministrativeUnit> hierarchy =
            location.getAdministrativeUnit() != null
                ? buildHierarchy(location.getAdministrativeUnit())
                : List.of();

        return toResponse(location, hierarchy);
    }

    private List<AdministrativeUnit> buildHierarchy(
        AdministrativeUnit unit
    ) {
List<AdministrativeUnit> hierarchy = new ArrayList<>();

        AdministrativeUnit current = unit;

        while (current != null) {
            hierarchy.add(current);
            current = current.getParent();
        }

        Collections.reverse(hierarchy);

        return hierarchy;
    }

    private LocationResponse toResponse(
        Location location,
        List<AdministrativeUnit> hierarchy
    ) {
        Long administrativeUnitId =
            location.getAdministrativeUnit() != null
                ? location.getAdministrativeUnit().getId()
                : null;

        String fullPathAr = hierarchy.stream()
            .map(AdministrativeUnit::getNameAr)
            .reduce((first, second) -> first + " ← " + second)
            .orElse("");

        String fullPathEn = hierarchy.stream()
            .map(AdministrativeUnit::getNameEn)
            .filter(name -> name != null && !name.isBlank())
            .reduce((first, second) -> first + " ← " + second)
            .orElse("");

        return new LocationResponse(
            location.getId(),
            administrativeUnitId,
            location.getGovernorate(),
            location.getCity(),
            location.getStreet(),
            location.getBuildingNumber(),
            location.getLandmark(),
            location.getLatitude(),
            location.getLongitude(),
            fullPathAr,
            fullPathEn
        );
    }

    private boolean isSelectableLocationUnit(
        AdministrativeUnitType unitType
    ) {
        return unitType == AdministrativeUnitType.CITY
            || unitType == AdministrativeUnitType.MARKAZ
            || unitType == AdministrativeUnitType.MARKAZ_AND_CITY
            || unitType == AdministrativeUnitType.QISM;
    }

    private void validateCoordinates(CreateLocationRequest request) {

        boolean hasLatitude = request.latitude() != null;
        boolean hasLongitude = request.longitude() != null;

        if (hasLatitude != hasLongitude) {
            throw new IllegalArgumentException(
                "Latitude and longitude must be provided together"
            );
        }

        if (hasLatitude) {
            if (request.latitude().compareTo(
                    new java.math.BigDecimal("-90")) < 0
                || request.latitude().compareTo(
                    new java.math.BigDecimal("90")) > 0) {
                throw new IllegalArgumentException(
                    "Latitude must be between -90 and 90"
                );
            }

            if (request.longitude().compareTo(
                    new java.math.BigDecimal("-180")) < 0
                || request.longitude().compareTo(
                    new java.math.BigDecimal("180")) > 0) {
                throw new IllegalArgumentException(
                    "Longitude must be between -180 and 180"
                );
            }
        }
    }
}