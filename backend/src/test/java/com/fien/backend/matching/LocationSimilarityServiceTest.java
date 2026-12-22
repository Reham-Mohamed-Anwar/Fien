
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
        assertEquals(1.0,
                locationService.calculateLocationSimilarity(
                        "Damanhur", "Damanhur"), 0.001);
    }

    @Test
    void shouldReturnOneForSameWordsInDifferentOrder() {
        assertEquals(1.0,
                locationService.calculateLocationSimilarity(
                        "Damanhur Beheira",
                        "Beheira Damanhur"), 0.001);
    }

    @Test
    void shouldReturnZeroForDifferentLocations() {
        assertEquals(0.0,
                locationService.calculateLocationSimilarity(
                        "Damanhur", "Alexandria"), 0.001);
    }

    @Test
    void shouldReturnZeroWhenFirstLocationIsNull() {
        assertEquals(0.0,
                locationService.calculateLocationSimilarity(
                        null, "Damanhur"), 0.001);
    }

    @Test
    void shouldReturnZeroWhenSecondLocationIsNull() {
        assertEquals(0.0,
                locationService.calculateLocationSimilarity(
                        "Damanhur", null), 0.001);
    }

    @Test
    void shouldReturnZeroWhenLocationIsEmpty() {
        assertEquals(0.0,
                locationService.calculateLocationSimilarity(
                        "", "Damanhur"), 0.001);
    }

    @Test
    void shouldReturnZeroWhenLocationContainsOnlySpaces() {
        assertEquals(0.0,
                locationService.calculateLocationSimilarity(
                        "   ", "Damanhur"), 0.001);
    }
}
