
package com.fien.backend.matching;

import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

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

    private final AIMatchRepository aiMatchRepository =
            mock(AIMatchRepository.class);

    private final MatchScoringService matchScoringService =
            new MatchScoringService();

    private final MatchingService matchingService =
            new MatchingService(
                    matchingAlgorithm,
                    aiMatchRepository,
                    matchScoringService
            );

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
                LocalDate.of(2026, 12, 1),
                LocalDate.of(2026, 12, 1)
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
                LocalDate.of(2026, 12, 1),
                LocalDate.of(2026, 12, 1)
        );

        assertEquals(0, score, 0.001);
    }

    @Test
    void shouldNotSaveWeakMatch() {

        Optional<AIMatch> result =
                matchingService.saveMatchIfQualified(
                        1L,
                        2L,
                        30
                );

        assertTrue(result.isEmpty());

        verify(aiMatchRepository, never()).save(any(AIMatch.class));
    }

    @Test
    void shouldSaveStrongMatch() {

        when(aiMatchRepository.findByLostPostIdAndFoundPostId(
                1L, 2L
        )).thenReturn(Optional.empty());

        when(aiMatchRepository.save(any(AIMatch.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        Optional<AIMatch> result =
                matchingService.saveMatchIfQualified(
                        1L,
                        2L,
                        85
                );

        assertTrue(result.isPresent());

        AIMatch savedMatch = result.get();

        assertEquals(1L, savedMatch.getLostPostId());
        assertEquals(2L, savedMatch.getFoundPostId());
        assertEquals(85, savedMatch.getConfidenceScore());
        assertEquals(MatchStrength.STRONG, savedMatch.getStrength());
        assertEquals(MatchStatus.PENDING, savedMatch.getStatus());

        verify(aiMatchRepository).save(any(AIMatch.class));
    }

    @Test
    void shouldReturnExistingMatchInsteadOfSavingDuplicate() {

        AIMatch existingMatch = new AIMatch();

        existingMatch.setLostPostId(1L);
        existingMatch.setFoundPostId(2L);
        existingMatch.setConfidenceScore(85);
        existingMatch.setStrength(MatchStrength.STRONG);
        existingMatch.setStatus(MatchStatus.PENDING);

        when(aiMatchRepository.findByLostPostIdAndFoundPostId(
                1L, 2L
        )).thenReturn(Optional.of(existingMatch));

        Optional<AIMatch> result =
                matchingService.saveMatchIfQualified(
                        1L,
                        2L,
                        90
                );

        assertTrue(result.isPresent());
        assertSame(existingMatch, result.get());

        verify(aiMatchRepository, never()).save(any(AIMatch.class));
    }

    @Test
    void shouldRejectNullPostIds() {

        assertThrows(
                IllegalArgumentException.class,
                () -> matchingService.saveMatchIfQualified(
                        null, 2L, 85
                )
        );
    }

    @Test
    void shouldRejectSamePostIds() {

        assertThrows(
                IllegalArgumentException.class,
                () -> matchingService.saveMatchIfQualified(
                        1L, 1L, 85
                )
        );
    }
}
