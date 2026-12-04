
package com.fien.backend.matching;

import org.junit.jupiter.api.Test;
import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

class DateSimilarityServiceTest {

    private final DateSimilarityService service =
            new DateSimilarityService();

    @Test
    void shouldReturnOneForSameDate() {
        double score = service.calculateDateSimilarity(
                LocalDate.of(2026, 12, 1),
                LocalDate.of(2026, 12, 1)
        );

        assertEquals(1.0, score, 0.001);
    }

    @Test
    void shouldReturnPointNineForOneDayDifference() {
        double score = service.calculateDateSimilarity(
                LocalDate.of(2026, 12, 1),
                LocalDate.of(2026, 12, 2)
        );

        assertEquals(0.9, score, 0.001);
    }

    @Test
    void shouldReturnPointSevenForThreeDaysDifference() {
        double score = service.calculateDateSimilarity(
                LocalDate.of(2026, 12, 1),
                LocalDate.of(2026, 12, 4)
        );

        assertEquals(0.7, score, 0.001);
    }

    @Test
    void shouldReturnPointThreeForSevenDaysDifference() {
        double score = service.calculateDateSimilarity(
                LocalDate.of(2026, 12, 1),
                LocalDate.of(2026, 12, 8)
        );

        assertEquals(0.3, score, 0.001);
    }

    @Test
    void shouldReturnZeroForMoreThanTenDays() {
        double score = service.calculateDateSimilarity(
                LocalDate.of(2026, 12, 1),
                LocalDate.of(2026, 12, 12)
        );

        assertEquals(0.0, score, 0.001);
    }

    @Test
    void shouldReturnZeroWhenFoundDateIsBeforeLostDate() {
        double score = service.calculateDateSimilarity(
                LocalDate.of(2026, 12, 5),
                LocalDate.of(2026, 12, 3)
        );

        assertEquals(0.0, score, 0.001);
    }

    @Test
    void shouldReturnZeroWhenDateIsNull() {
        double score = service.calculateDateSimilarity(
                null,
                LocalDate.of(2026, 12, 1)
        );

        assertEquals(0.0, score, 0.001);
    }
}
