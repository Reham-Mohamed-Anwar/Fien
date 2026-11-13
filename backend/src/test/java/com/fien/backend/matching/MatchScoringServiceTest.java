
package com.fien.backend.matching;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class MatchScoringServiceTest {

    private final MatchScoringService service = new MatchScoringService();

    @Test
    void shouldReturnLowForScoreBelow50() {
        assertEquals(
                MatchStrength.LOW,
                service.calculateStrength(0.49));
    }

    @Test
    void shouldReturnMediumForScoreFrom50ToBelow80() {
        assertEquals(
                MatchStrength.MEDIUM,
                service.calculateStrength(0.50));
    }

    @Test
    void shouldReturnHighForScore80AndAbove() {
        assertEquals(
                MatchStrength.HIGH,
                service.calculateStrength(0.80));
    }

    @Test
    void shouldRejectInvalidScore() {
        assertThrows(
                IllegalArgumentException.class,
                () -> service.calculateStrength(1.5));
    }
}
