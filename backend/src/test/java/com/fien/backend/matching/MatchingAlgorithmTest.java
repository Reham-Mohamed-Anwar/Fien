
package com.fien.backend.matching;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class MatchingAlgorithmTest {

    private final TextSimilarityService textService =
            new TextSimilarityService();

    private final LocationSimilarityService locationService =
            new LocationSimilarityService(textService);

    private final DateSimilarityService dateService =
            new DateSimilarityService();

    private final MatchingAlgorithm algorithm =
            new MatchingAlgorithm(
                    textService,
                    locationService,
                    dateService
            );

    @Test
    void shouldCalculateWeightedScoreCorrectly() {
        double score = algorithm.calculateScore(
                0.90, 0.80, 1.00, 0.70
        );

        assertEquals(87.5, score, 0.001);
    }

    @Test
    void shouldReturnZeroWhenAllSimilaritiesAreZero() {
        double score = algorithm.calculateScore(
                0, 0, 0, 0
        );

        assertEquals(0, score, 0.001);
    }

    @Test
    void shouldReturn100WhenAllSimilaritiesAreOne() {
        double score = algorithm.calculateScore(
                1, 1, 1, 1
        );

        assertEquals(100, score, 0.001);
    }

    @Test
    void shouldRejectInvalidSimilarity() {
        assertThrows(
                IllegalArgumentException.class,
                () -> algorithm.calculateScore(
                        1.5, 0.8, 1.0, 0.7
                )
        );
    }

    @Test
    void shouldCalculateScoreUsingTextSimilarity() {
        double score = algorithm.calculateTextScore(
                "Black Samsung Phone",
                "Samsung Black Phone",
                "Phone with black cover",
                "Black cover for phone",
                1.0,
                1.0
        );

        assertEquals(88, score, 0.001);
    }

    @Test
    void shouldCalculateCompleteMatchScore() {
        double score = algorithm.calculateMatchScore(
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
void shouldRejectMatchWhenCategoriesAreDifferent() {
    double score = algorithm.calculateMatchScoreWithCategory(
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

    assertEquals(0.0, score, 0.001);
}

@Test
void shouldAllowMatchWhenCategoriesAreSame() {
    double score = algorithm.calculateMatchScoreWithCategory(
            "Electronics",
            "electronics",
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

}
