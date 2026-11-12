
package com.fien.backend.matching;

public class AIMatch {

    private Long id;
    private Long lostPostId;
    private Long foundPostId;

    private double confidenceScore;

    private MatchStatus status;
    private MatchStrength strength;

    public AIMatch() {
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getLostPostId() {
        return lostPostId;
    }

    public void setLostPostId(Long lostPostId) {
        this.lostPostId = lostPostId;
    }

    public Long getFoundPostId() {
        return foundPostId;
    }

    public void setFoundPostId(Long foundPostId) {
        this.foundPostId = foundPostId;
    }

    public double getConfidenceScore() {
        return confidenceScore;
    }

    public void setConfidenceScore(double confidenceScore) {
        this.confidenceScore = confidenceScore;
    }

    public MatchStatus getStatus() {
        return status;
    }

    public void setStatus(MatchStatus status) {
        this.status = status;
    }

    public MatchStrength getStrength() {
        return strength;
    }

    public void setStrength(MatchStrength strength) {
        this.strength = strength;
    }
}
