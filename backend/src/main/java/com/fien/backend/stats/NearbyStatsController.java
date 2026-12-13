package com.fien.backend.stats;

import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

// Public, read-only statistics for the F!en website.
// The data is only counts and general information (see NearbyStatsResponse).
@RestController
@RequestMapping("/api/public/stats")
public class NearbyStatsController {

    private final NearbyStatsService nearbyStatsService;

    public NearbyStatsController(NearbyStatsService nearbyStatsService) {
        this.nearbyStatsService = nearbyStatsService;
    }

    // Example:
    // GET /api/public/stats/nearby?city=دمنهور&governorate=محافظة البحيرة
    //
    // @CrossOrigin lets the website (a different origin) read this answer.
    // It is only on this endpoint, so the rest of the API is not affected.
    @CrossOrigin(origins = "*", methods = RequestMethod.GET)
    @GetMapping("/nearby")
    public NearbyStatsResponse getNearbyStats(
        @RequestParam("city") String city,
        @RequestParam("governorate") String governorate
    ) {
        return nearbyStatsService.getNearbyStats(city, governorate);
    }
}
