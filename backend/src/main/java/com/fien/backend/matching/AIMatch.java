
package com.fien.backend.matching;

import java.time.LocalDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

@Entity
@Table(
    name = "aimatches",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uq_lost_found_match",
            columnNames = {"lost_postid", "found_postid"}
        )
    }
)
public class AIMatch {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "matchid")
    private Long id;

    @Column(name = "lost_postid", nullable = false)
    private Long lostPostId;

    @Column(name = "found_postid", nullable = false)
    private Long foundPostId;

    @Column(name = "match_score", nullable = false)
    private double confidenceScore;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false)
    private MatchStatus status = MatchStatus.PENDING;

    @Enumerated(EnumType.STRING)
    @Column(name = "match_strength", nullable = false)
    private MatchStrength strength;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
    }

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

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }
}
