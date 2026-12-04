
package com.fien.backend.chat;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.time.LocalDateTime;

public interface MessageRepository extends JpaRepository<Message, Long> {

    // Return all messages, including deleted ones,
    // so deleted messages can appear in the conversation history.
    List<Message> findByConversationIdOrderBySentAtAsc(Long conversationId);

    // Count unread messages only when they have not been deleted.
    long countByConversationIdAndSenderIdNotAndDeletedAtIsNullAndSentAtAfter(
            Long conversationId,
            Long userId,
            LocalDateTime lastSeenAt
    );

    // Count all non-deleted messages from other users.
    long countByConversationIdAndSenderIdNotAndDeletedAtIsNull(
            Long conversationId,
            Long userId
    );

    // Get the latest message, including deleted messages.
    Message findFirstByConversationIdOrderBySentAtDesc(Long conversationId);
}
