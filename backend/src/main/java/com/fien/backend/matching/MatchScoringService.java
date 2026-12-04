
package com.fien.backend.matching;

import org.springframework.stereotype.Service;

@Service
public class MatchScoringService {

    public MatchStrength calculateStrength(double confidenceScore) {

        if (!Double.isFinite(confidenceScore)
                || confidenceScore < 0
                || confidenceScore > 100) {

            throw new IllegalArgumentException(
                    "Confidence score must be between 0 and 100"
            );
        }

        if (confidenceScore >= 80) {
            return MatchStrength.STRONG;
        } else if (confidenceScore >= 50) {
            return MatchStrength.POSSIBLE;
        } else {
            return MatchStrength.WEAK;
        }
    }
}
