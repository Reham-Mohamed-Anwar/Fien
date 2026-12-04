package com.fien.backend.matching;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class MatchScoringServiceTest {

    private final MatchScoringService service = new MatchScoringService();

    @Test
    void shouldReturnWeakForScoreBelow50() {
        assertEquals(
                MatchStrength.WEAK,
                service.calculateStrength(49));
    }

    @Test
    void shouldReturnPossibleForScoreFrom50ToBelow80() {
        assertEquals(
                MatchStrength.POSSIBLE,
                service.calculateStrength(50));
    }

    @Test
    void shouldReturnStrongForScore80AndAbove() {
        assertEquals(
                MatchStrength.STRONG,
                service.calculateStrength(80));
    }

    @Test
    void shouldRejectInvalidScore() {
        assertThrows(
                IllegalArgumentException.class,
                () -> service.calculateStrength(150));
    }
}