
package com.fien.backend.matching;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.Optional;

@Service
public class MatchingService {

    private final MatchingAlgorithm matchingAlgorithm;
    private final AIMatchRepository aiMatchRepository;
    private final MatchScoringService matchScoringService;

    public MatchingService(
            MatchingAlgorithm matchingAlgorithm,
            AIMatchRepository aiMatchRepository,
            MatchScoringService matchScoringService) {

        this.matchingAlgorithm = matchingAlgorithm;
        this.aiMatchRepository = aiMatchRepository;
        this.matchScoringService = matchScoringService;
    }

    public double calculateMatchScore(
            String lostCategory,
            String foundCategory,
            String lostTitle,
            String foundTitle,
            String lostDescription,
            String foundDescription,
            String lostLocation,
            String foundLocation,
            LocalDate lostDate,
            LocalDate foundDate) {

        return matchingAlgorithm.calculateMatchScoreWithCategory(
                lostCategory,
                foundCategory,
                lostTitle,
                foundTitle,
                lostDescription,
                foundDescription,
                lostLocation,
                foundLocation,
                lostDate,
                foundDate
        );
    }

    public MatchStrength determineStrength(double score) {
        return matchScoringService.calculateStrength(score);
    }

    @Transactional
    public Optional<AIMatch> saveMatchIfQualified(
            Long lostPostId,
            Long foundPostId,
            double score) {

        if (lostPostId == null || foundPostId == null) {
            throw new IllegalArgumentException(
                    "Post IDs cannot be null"
            );
        }

        if (lostPostId.equals(foundPostId)) {
            throw new IllegalArgumentException(
                    "Lost post and found post must be different"
            );
        }

        MatchStrength strength = determineStrength(score);

        // Ignore weak matches.
        if (strength == MatchStrength.WEAK) {
            return Optional.empty();
        }

        // Check for an existing match.
        Optional<AIMatch> existingMatch =
                aiMatchRepository.findByLostPostIdAndFoundPostId(
                        lostPostId,
                        foundPostId
                );

        if (existingMatch.isPresent()) {
            return existingMatch;
        }

        // Create a new match.
        AIMatch match = new AIMatch();

        match.setLostPostId(lostPostId);
        match.setFoundPostId(foundPostId);
        match.setConfidenceScore(score);
        match.setStrength(strength);
        match.setStatus(MatchStatus.PENDING);

        return Optional.of(aiMatchRepository.save(match));
    }
}
