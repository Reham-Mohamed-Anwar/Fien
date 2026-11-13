
package com.fien.backend.matching;

import org.springframework.stereotype.Service;

@Service
public class MatchScoringService {

    public MatchStrength calculateStrength(double confidenceScore) {

        if (confidenceScore < 0 || confidenceScore > 1) {
            throw new IllegalArgumentException(
                "Confidence score must be between 0 and 1"
            );
        }

        if (confidenceScore < 0.50) {
            return MatchStrength.LOW;
        } else if (confidenceScore < 0.80) {
            return MatchStrength.MEDIUM;
        } else {
            return MatchStrength.HIGH;
        }
    }
}
