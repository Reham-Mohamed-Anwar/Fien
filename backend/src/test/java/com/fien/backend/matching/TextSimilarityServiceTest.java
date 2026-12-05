
package com.fien.backend.matching;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class TextSimilarityServiceTest {

    private final TextSimilarityService service =
            new TextSimilarityService();

    @Test
    void shouldReturnOneForIdenticalWordsInDifferentOrder() {
        assertEquals(1.0,
                service.calculateSimilarity(
                        "Black Samsung Phone",
                        "Samsung Black Phone"), 0.001);
    }

    @Test
    void shouldReturnHalfForTwoCommonWordsOutOfFour() {
        assertEquals(0.5,
                service.calculateSimilarity(
                        "Black Samsung Phone",
                        "Red Samsung Phone"), 0.001);
    }

    @Test
    void shouldIgnoreUppercaseAndLowercase() {
        assertEquals(1.0,
                service.calculateSimilarity(
                        "SAMSUNG PHONE",
                        "samsung phone"), 0.001);
    }

    @Test
    void shouldHandleArabicText() {
        assertEquals(1.0,
                service.calculateSimilarity(
                        "موبايل سامسونج اسود",
                        "سامسونج موبايل اسود"), 0.001);
    }

    @Test
    void shouldHandleArabicTextWithDifferentPunctuation() {
        assertEquals(1.0,
                service.calculateSimilarity(
                        "شنطة، جلد أسود!",
                        "شنطة جلد أسود"), 0.001);
    }

    @Test
    void shouldReturnZeroForCompletelyDifferentTexts() {
        assertEquals(0.0,
                service.calculateSimilarity(
                        "Black Samsung Phone",
                        "Red Apple Laptop"), 0.001);
    }

    @Test
    void shouldReturnZeroForNullFirstText() {
        assertEquals(0.0,
                service.calculateSimilarity(null, "Samsung Phone"), 0.001);
    }

    @Test
    void shouldReturnZeroForNullSecondText() {
        assertEquals(0.0,
                service.calculateSimilarity("Samsung Phone", null), 0.001);
    }

    @Test
    void shouldReturnZeroForEmptyText() {
        assertEquals(0.0,
                service.calculateSimilarity("", "Samsung Phone"), 0.001);
    }

    @Test
    void shouldReturnZeroForWhitespaceOnlyText() {
        assertEquals(0.0,
                service.calculateSimilarity("     ", "Samsung Phone"), 0.001);
    }
}
