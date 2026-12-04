
package com.fien.backend.matching;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class MatchingServiceTest {

    private final TextSimilarityService textService =
            new TextSimilarityService();

    private final LocationSimilarityService locationService =
            new LocationSimilarityService(textService);

    private final DateSimilarityService dateService =
            new DateSimilarityService();

    private final MatchingAlgorithm matchingAlgorithm =
            new MatchingAlgorithm(
                    textService,
                    locationService,
                    dateService
            );

    private final MatchingService matchingService =
            new MatchingService(matchingAlgorithm);

    @Test
    void shouldReturnStrongForHighScore() {
        assertEquals(
                MatchStrength.STRONG,
                matchingService.determineStrength(85)
        );
    }

    @Test
    void shouldReturnPossibleForMediumScore() {
        assertEquals(
                MatchStrength.POSSIBLE,
                matchingService.determineStrength(65)
        );
    }

    @Test
    void shouldReturnWeakForLowScore() {
        assertEquals(
                MatchStrength.WEAK,
                matchingService.determineStrength(30)
        );
    }

    @Test
    void shouldReturnStrongAt80() {
        assertEquals(
                MatchStrength.STRONG,
                matchingService.determineStrength(80)
        );
    }

    @Test
    void shouldReturnPossibleAt50() {
        assertEquals(
                MatchStrength.POSSIBLE,
                matchingService.determineStrength(50)
        );
    }

    @Test
    void shouldRejectInvalidScore() {
        assertThrows(
                IllegalArgumentException.class,
                () -> matchingService.determineStrength(101)
        );
    }

    @Test
    void shouldRejectNegativeScore() {
        assertThrows(
                IllegalArgumentException.class,
                () -> matchingService.determineStrength(-1)
        );
    }

    @Test
    void shouldCalculateMatchScore() {
        double score = matchingService.calculateMatchScore(
                "Electronics",
                "Electronics",
                "Black Samsung Phone",
                "Samsung Black Phone",
                "Phone with black cover",
                "Black cover for phone",
                "Cairo",
                "Cairo",
                java.time.LocalDate.of(2026, 12, 1),
                java.time.LocalDate.of(2026, 12, 1)
        );

        assertEquals(88, score, 0.001);
    }

    @Test
    void shouldReturnZeroForDifferentCategories() {
        double score = matchingService.calculateMatchScore(
                "Electronics",
                "Clothing",
                "Black Samsung Phone",
                "Samsung Black Phone",
                "Phone with black cover",
                "Black cover for phone",
                "Cairo",
                "Cairo",
                java.time.LocalDate.of(2026, 12, 1),
                java.time.LocalDate.of(2026, 12, 1)
        );

        assertEquals(0, score, 0.001);
    }
}
