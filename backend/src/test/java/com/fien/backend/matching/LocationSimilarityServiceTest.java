
package com.fien.backend.matching;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class LocationSimilarityServiceTest {

    private final TextSimilarityService textService =
            new TextSimilarityService();

    private final LocationSimilarityService locationService =
            new LocationSimilarityService(textService);

    @Test
    void shouldReturnOneForSameLocations() {
        double score = locationService.calculateLocationSimilarity(
                "Damanhur",
                "Damanhur"
        );

        assertEquals(1.0, score, 0.001);
    }

    @Test
    void shouldReturnZeroForDifferentLocations() {
        double score = locationService.calculateLocationSimilarity(
                "Damanhur",
                "Alexandria"
        );

        assertEquals(0.0, score, 0.001);
    }

    @Test
    void shouldReturnZeroWhenLocationIsNull() {
        double score = locationService.calculateLocationSimilarity(
                null,
                "Damanhur"
        );

        assertEquals(0.0, score, 0.001);
    }
}
