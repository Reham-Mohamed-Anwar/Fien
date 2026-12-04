
package com.fien.backend.matching;

import org.springframework.stereotype.Service;
import java.time.LocalDate;

@Service
public class MatchingService {

    private final MatchingAlgorithm matchingAlgorithm;

    public MatchingService(MatchingAlgorithm matchingAlgorithm) {
        this.matchingAlgorithm = matchingAlgorithm;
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

        if (!Double.isFinite(score) || score < 0 || score > 100) {
            throw new IllegalArgumentException(
                    "Score must be between 0 and 100"
            );
        }

        if (score >= 80) {
            return MatchStrength.STRONG;
        } else if (score >= 50) {
            return MatchStrength.POSSIBLE;
        } else {
            return MatchStrength.WEAK;
        }
    }
}
