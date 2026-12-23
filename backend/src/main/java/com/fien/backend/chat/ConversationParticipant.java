
package com.fien.backend.chat;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(
    name = "conversationparticipants",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uq_conversation_user",
            columnNames = {"conversationid", "userid"}
        )
    }
)
public class ConversationParticipant {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "conpid")
    private Long id;

    @Column(name = "conversationid", nullable = false)
    private Long conversationId;

    @Column(name = "userid", nullable = false)
    private Long userId;

    @Column(name = "joined_at", nullable = false)
    private LocalDateTime joinedAt;

    @Column(name = "hidden_at")
    private LocalDateTime hiddenAt;

    @Column(name = "deleted_at")
    private LocalDateTime deletedAt;

    @Column(name = "last_seen_at")
    private LocalDateTime lastSeenAt;

    @Column(name = "visible_from")
    private LocalDateTime visibleFrom;

    public ConversationParticipant() {
    }

    @PrePersist
    protected void onCreate() {
        if (joinedAt == null) {
            joinedAt = LocalDateTime.now();
        }
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getConversationId() {
        return conversationId;
    }

    public void setConversationId(Long conversationId) {
        this.conversationId = conversationId;
    }

    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public LocalDateTime getJoinedAt() {
        return joinedAt;
    }

    public void setJoinedAt(LocalDateTime joinedAt) {
        this.joinedAt = joinedAt;
    }

    public LocalDateTime getHiddenAt() {
        return hiddenAt;
    }

    public void setHiddenAt(LocalDateTime hiddenAt) {
        this.hiddenAt = hiddenAt;
    }

    public LocalDateTime getDeletedAt() {
        return deletedAt;
    }

    public void setDeletedAt(LocalDateTime deletedAt) {
        this.deletedAt = deletedAt;
    }

    public LocalDateTime getLastSeenAt() {
        return lastSeenAt;
    }

    public void setLastSeenAt(LocalDateTime lastSeenAt) {
        this.lastSeenAt = lastSeenAt;
    }

    public LocalDateTime getVisibleFrom() {
        return visibleFrom;
    }

    public void setVisibleFrom(LocalDateTime visibleFrom) {
        this.visibleFrom = visibleFrom;
    }

    /**
     * Shows the conversation again because this user opened it. Messages the
     * user deleted stay hidden for them; a hidden conversation keeps its
     * history, exactly like unhiding it from the hidden list.
     *
     * @return true if the conversation was not visible before
     */
    public boolean reopen() {
        return restore(deletedAt);
    }

    /**
     * Shows the conversation again because the other user sent a message. It
     * starts over for this user: only messages sent after they hid or deleted
     * it are visible to them.
     *
     * @return true if the conversation was not visible before
     */
    public boolean restoreForNewMessage() {
        return restore(deletedAt != null ? deletedAt : hiddenAt);
    }

    private boolean restore(LocalDateTime cutoff) {
        if (hiddenAt == null && deletedAt == null) {
            return false;
        }

        if (cutoff != null) {
            visibleFrom = cutoff;
        }

        hiddenAt = null;
        deletedAt = null;
        return true;
    }
}
