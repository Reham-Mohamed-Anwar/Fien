package com.fien.backend.stats;

import java.time.LocalDate;
import java.util.List;

// Public statistics for one city.
// It contains only counts and general information.
// It never contains titles, descriptions, streets, images or owner data.
public record NearbyStatsResponse(
    boolean matched,          // false = the city could not be matched with F!en locations
    String city,
    String governorate,
    long total,
    long lost,
    long found,
    List<RecentReport> recent
) {

    // One line in the "recent reports" list
    public record RecentReport(
        String type,          // "LOST" or "FOUND"
        String categoryName,
        LocalDate postDate
    ) {
    }

    // Used when the city does not exist in our locations
    public static NearbyStatsResponse notMatched(String city, String governorate) {
        return new NearbyStatsResponse(
            false, city, governorate, 0, 0, 0, List.of()
        );
    }
}
