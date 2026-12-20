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
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;

@Entity
@Table(name = "aimatchresponses")
public class AIMatchResponse {

    public enum ResponseValue {
        CONFIRMED,
        REJECTED
    }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "responseid")
    private Long id;

    @Column(name = "matchid", nullable = false)
    private Long matchId;

    @Column(name = "userid", nullable = false)
    private Long userId;

    @Enumerated(EnumType.STRING)
    @Column(name = "response", nullable = false, length = 20)
    private ResponseValue response;

    @Column(name = "responded_at", nullable = false)
    private LocalDateTime respondedAt;

    public AIMatchResponse() {
    }

    @PrePersist
    protected void onCreate() {
        if (respondedAt == null) {
            respondedAt = LocalDateTime.now();
        }
    }

    @PreUpdate
    protected void onUpdate() {
        respondedAt = LocalDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public Long getMatchId() {
        return matchId;
    }

    public void setMatchId(Long matchId) {
        this.matchId = matchId;
    }

    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public ResponseValue getResponse() {
        return response;
    }

    public void setResponse(ResponseValue response) {
        this.response = response;
    }

    public LocalDateTime getRespondedAt() {
        return respondedAt;
    }
}
