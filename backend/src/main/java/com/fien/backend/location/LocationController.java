
package com.fien.backend.location;

import com.fien.backend.location.dto.AdministrativeUnitResponse;
import com.fien.backend.location.dto.AdministrativeUnitSearchResponse;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/locations")
public class LocationController {

    private final LocationService locationService;

    public LocationController(LocationService locationService) {
        this.locationService = locationService;
    }

    @GetMapping("/governorates")
    public List<AdministrativeUnitResponse> getGovernorates() {
        return locationService.getGovernorates();
    }

    @GetMapping("/children/{parentId}")
    public List<AdministrativeUnitResponse> getChildren(
        @PathVariable Long parentId
    ) {
        return locationService.getChildren(parentId);
    }

    @GetMapping("/search")
    public List<AdministrativeUnitSearchResponse> search(
        @RequestParam("q") String query
    ) {
        return locationService.search(query);
    }

    @GetMapping("/{unitId}/hierarchy")
    public List<AdministrativeUnitResponse> getHierarchy(
        @PathVariable Long unitId
    ) {
        return locationService.getHierarchy(unitId);
    }

    // Temporary backward compatibility for the previous Flutter API.
    @GetMapping("/governorates/{governorateId}/cities")
    public List<AdministrativeUnitResponse> getGovernorateCities(
        @PathVariable Long governorateId
    ) {
        return locationService.getChildren(governorateId);
    }
}
