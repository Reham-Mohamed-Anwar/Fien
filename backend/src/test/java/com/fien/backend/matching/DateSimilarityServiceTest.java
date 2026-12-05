
package com.fien.backend.matching;

import org.junit.jupiter.api.Test;
import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

class DateSimilarityServiceTest {

    private final DateSimilarityService service =
            new DateSimilarityService();

    private final LocalDate lostDate =
            LocalDate.of(2026, 12, 1);

    @Test
    void shouldReturnOneForSameDate() {
        assertEquals(1.0,
                service.calculateDateSimilarity(
                        lostDate, lostDate), 0.001);
    }

    @Test
    void shouldReturnPointNineForOneDayDifference() {
        assertEquals(0.9,
                service.calculateDateSimilarity(
                        lostDate, lostDate.plusDays(1)), 0.001);
    }

    @Test
    void shouldReturnPointSevenForTwoDaysDifference() {
        assertEquals(0.7,
                service.calculateDateSimilarity(
                        lostDate, lostDate.plusDays(2)), 0.001);
    }

    @Test
    void shouldReturnPointSevenForThreeDaysDifference() {
        assertEquals(0.7,
                service.calculateDateSimilarity(
                        lostDate, lostDate.plusDays(3)), 0.001);
    }

    @Test
    void shouldReturnPointThreeForFourDaysDifference() {
        assertEquals(0.3,
                service.calculateDateSimilarity(
                        lostDate, lostDate.plusDays(4)), 0.001);
    }

    @Test
    void shouldReturnPointThreeForSevenDaysDifference() {
        assertEquals(0.3,
                service.calculateDateSimilarity(
                        lostDate, lostDate.plusDays(7)), 0.001);
    }

    @Test
    void shouldReturnZeroForEightDaysDifference() {
        assertEquals(0.0,
                service.calculateDateSimilarity(
                        lostDate, lostDate.plusDays(8)), 0.001);
    }

    @Test
    void shouldReturnZeroWhenLostDateIsNull() {
        assertEquals(0.0,
                service.calculateDateSimilarity(null, lostDate), 0.001);
    }

    @Test
    void shouldReturnZeroWhenFoundDateIsNull() {
        assertEquals(0.0,
                service.calculateDateSimilarity(lostDate, null), 0.001);
    }

    @Test
    void shouldReturnZeroWhenFoundDateIsBeforeLostDate() {
        assertEquals(0.0,
                service.calculateDateSimilarity(
                        lostDate, lostDate.minusDays(2)), 0.001);
    }
}
