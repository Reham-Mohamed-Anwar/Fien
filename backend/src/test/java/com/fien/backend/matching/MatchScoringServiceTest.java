
package com.fien.backend.matching;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class MatchScoringServiceTest {

    private final MatchScoringService service =
            new MatchScoringService();

    @Test
    void shouldReturnWeakForScoreBelow50() {
        assertEquals(MatchStrength.WEAK,
                service.calculateStrength(49));
    }

    @Test
    void shouldReturnWeakForScore49Point99() {
        assertEquals(MatchStrength.WEAK,
                service.calculateStrength(49.99));
    }

    @Test
    void shouldReturnPossibleForScore50() {
        assertEquals(MatchStrength.POSSIBLE,
                service.calculateStrength(50));
    }

    @Test
    void shouldReturnPossibleForScore79Point99() {
        assertEquals(MatchStrength.POSSIBLE,
                service.calculateStrength(79.99));
    }

    @Test
    void shouldReturnStrongForScore80() {
        assertEquals(MatchStrength.STRONG,
                service.calculateStrength(80));
    }

    @Test
    void shouldReturnStrongForScore100() {
        assertEquals(MatchStrength.STRONG,
                service.calculateStrength(100));
    }

    @Test
    void shouldRejectScoreAbove100() {
        assertThrows(IllegalArgumentException.class,
                () -> service.calculateStrength(150));
    }

    @Test
    void shouldRejectNegativeScore() {
        assertThrows(IllegalArgumentException.class,
                () -> service.calculateStrength(-1));
    }

    @Test
    void shouldRejectNaN() {
        assertThrows(IllegalArgumentException.class,
                () -> service.calculateStrength(Double.NaN));
    }

    @Test
    void shouldRejectPositiveInfinity() {
        assertThrows(IllegalArgumentException.class,
                () -> service.calculateStrength(Double.POSITIVE_INFINITY));
    }

    @Test
    void shouldRejectNegativeInfinity() {
        assertThrows(IllegalArgumentException.class,
                () -> service.calculateStrength(Double.NEGATIVE_INFINITY));
    }
}
