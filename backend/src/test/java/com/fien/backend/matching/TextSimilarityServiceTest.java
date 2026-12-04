
package com.fien.backend.matching;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class TextSimilarityServiceTest {

    private final TextSimilarityService service =
            new TextSimilarityService();

    @Test
    void shouldReturn100ForIdenticalWordsInDifferentOrder() {
        double result = service.calculateSimilarity(
                "Black Samsung Phone",
                "Samsung Black Phone"
        );

        assertEquals(1.0, result, 0.001);
    }

    @Test
    void shouldReturn50ForTwoCommonWordsOutOfFour() {
        double result = service.calculateSimilarity(
                "Black Samsung Phone",
                "Red Samsung Phone"
        );

        assertEquals(0.5, result, 0.001);
    }

    @Test
    void shouldIgnoreUppercaseAndLowercase() {
        double result = service.calculateSimilarity(
                "SAMSUNG PHONE",
                "samsung phone"
        );

        assertEquals(1.0, result, 0.001);
    }

    @Test
    void shouldHandleArabicText() {
        double result = service.calculateSimilarity(
                "موبايل سامسونج اسود",
                "سامسونج موبايل اسود"
        );

        assertEquals(1.0, result, 0.001);
    }

    @Test
    void shouldReturnZeroForCompletelyDifferentTexts() {
        double result = service.calculateSimilarity(
                "Black Samsung Phone",
                "Red Apple Laptop"
        );

        assertEquals(0.0, result, 0.001);
    }

    @Test
    void shouldReturnZeroForNullOrEmptyText() {
        assertEquals(0.0,
                service.calculateSimilarity(null, "Samsung Phone"));

        assertEquals(0.0,
                service.calculateSimilarity("", "Samsung Phone"));
    }
}
