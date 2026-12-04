package com.fien.backend.chat;

import java.time.LocalDateTime;

public class ConversationSummaryDTO {

    private Long conversationId;
    private Long otherUserId;
    private String lastMessage;
    private LocalDateTime lastMessageAt;
    private long unreadCount;

    public ConversationSummaryDTO() {
    }

    public ConversationSummaryDTO(
            Long conversationId,
            Long otherUserId,
            String lastMessage,
            LocalDateTime lastMessageAt,
            long unreadCount
    ) {
        this.conversationId = conversationId;
        this.otherUserId = otherUserId;
        this.lastMessage = lastMessage;
        this.lastMessageAt = lastMessageAt;
        this.unreadCount = unreadCount;
    }

    public Long getConversationId() {
        return conversationId;
    }

    public Long getOtherUserId() {
        return otherUserId;
    }

    public String getLastMessage() {
        return lastMessage;
    }

    public LocalDateTime getLastMessageAt() {
        return lastMessageAt;
    }

    public long getUnreadCount() {
        return unreadCount;
    }
}