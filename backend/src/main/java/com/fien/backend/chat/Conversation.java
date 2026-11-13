
package com.fien.backend.chat;

import java.time.LocalDateTime;

public class Conversation {

    private Long id;
    private Long userOneId;
    private Long userTwoId;
    private LocalDateTime createdAt;
    private boolean active;

    public Conversation() {
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getUserOneId() {
        return userOneId;
    }

    public void setUserOneId(Long userOneId) {
        this.userOneId = userOneId;
    }

    public Long getUserTwoId() {
        return userTwoId;
    }

    public void setUserTwoId(Long userTwoId) {
        this.userTwoId = userTwoId;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public boolean isActive() {
        return active;
    }

    public void setActive(boolean active) {
        this.active = active;
    }
    public boolean involvesUser(Long userId) {
    return userOneId.equals(userId) || userTwoId.equals(userId);
}

public boolean hasSameParticipants(Long firstUserId, Long secondUserId) {
    return (userOneId.equals(firstUserId) && userTwoId.equals(secondUserId))
            || (userOneId.equals(secondUserId) && userTwoId.equals(firstUserId));
}
}
