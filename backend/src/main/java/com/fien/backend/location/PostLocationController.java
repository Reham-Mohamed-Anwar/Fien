
package com.fien.backend.location;

import com.fien.backend.location.dto.CreateLocationRequest;
import com.fien.backend.location.dto.LocationResponse;
import jakarta.validation.Valid;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/locations")
public class PostLocationController {

    private final PostLocationService postLocationService;

    public PostLocationController(
        PostLocationService postLocationService
    ) {
        this.postLocationService = postLocationService;
    }

    // Create an administrative location (Admin only)
    @PreAuthorize("hasRole('ADMIN')")
    @PostMapping
    public ResponseEntity<LocationResponse> createLocation(
        @Valid @RequestBody CreateLocationRequest request
    ) {
        LocationResponse response =
            postLocationService.createLocation(request);

        return ResponseEntity
            .status(HttpStatus.CREATED)
            .body(response);
    }

    // Create a location for a Lost/Found post (Authenticated users)
    @PostMapping("/post-location")
    public ResponseEntity<LocationResponse> createPostLocation(
        @Valid @RequestBody CreateLocationRequest request
    ) {
        LocationResponse response =
            postLocationService.createLocation(request);

        return ResponseEntity
            .status(HttpStatus.CREATED)
            .body(response);
    }

    // Get location details
    @GetMapping("/{locationId}")
    public ResponseEntity<LocationResponse> getLocation(
        @PathVariable Long locationId
    ) {
        return ResponseEntity.ok(
            postLocationService.getLocation(locationId)
        );
    }
}
