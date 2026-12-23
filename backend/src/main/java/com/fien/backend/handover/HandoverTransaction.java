package com.fien.backend.handover;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.LocalDateTime;

/** One handover request between the owners of a matched Lost and Found post. */
@Entity
@Table(name = "completedtransactions")
public class HandoverTransaction {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "transactionid")
    private Long id;

    @Column(name = "lost_postid", nullable = false)
    private Long lostPostId;

    @Column(name = "found_postid", nullable = false)
    private Long foundPostId;

    /** Owner of the found post. */
    @Column(name = "finderid", nullable = false)
    private Long finderId;

    /** Owner of the lost post. */
    @Column(name = "receiverid", nullable = false)
    private Long receiverId;

    @Column(name = "completed_at")
    private LocalDateTime completedAt;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private HandoverStatus status = HandoverStatus.PENDING;

    protected HandoverTransaction() {
    }

    public HandoverTransaction(
            Long lostPostId,
            Long foundPostId,
            Long finderId,
            Long receiverId) {

        this.lostPostId = lostPostId;
        this.foundPostId = foundPostId;
        this.finderId = finderId;
        this.receiverId = receiverId;
    }

    public void complete() {
        status = HandoverStatus.COMPLETED;
        completedAt = LocalDateTime.now();
    }

    public void cancel() {
        status = HandoverStatus.CANCELLED;
    }

    public Long getId() {
        return id;
    }

    public Long getLostPostId() {
        return lostPostId;
    }

    public Long getFoundPostId() {
        return foundPostId;
    }

    public Long getFinderId() {
        return finderId;
    }

    public Long getReceiverId() {
        return receiverId;
    }

    public LocalDateTime getCompletedAt() {
        return completedAt;
    }

    public HandoverStatus getStatus() {
        return status;
    }
}
