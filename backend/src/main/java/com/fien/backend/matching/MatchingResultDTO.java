
package com.fien.backend.matching;

public class MatchingResultDTO {

    private double matchScore;
    private MatchStrength matchStrength;
    private boolean matched;

    public MatchingResultDTO() {
    }

    public MatchingResultDTO(
            double matchScore,
            MatchStrength matchStrength,
            boolean matched) {
        this.matchScore = matchScore;
        this.matchStrength = matchStrength;
        this.matched = matched;
    }

    public double getMatchScore() {
        return matchScore;
    }

    public void setMatchScore(double matchScore) {
        this.matchScore = matchScore;
    }

    public MatchStrength getMatchStrength() {
        return matchStrength;
    }

    public void setMatchStrength(MatchStrength matchStrength) {
        this.matchStrength = matchStrength;
    }

    public boolean isMatched() {
        return matched;
    }

    public void setMatched(boolean matched) {
        this.matched = matched;
    }
}
