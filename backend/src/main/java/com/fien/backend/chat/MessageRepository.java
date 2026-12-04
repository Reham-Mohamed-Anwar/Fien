
package com.fien.backend.chat;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.time.LocalDateTime;

public interface MessageRepository extends JpaRepository<Message, Long> {

    List<Message> findByConversationIdOrderBySentAtAsc(Long conversationId);

    long countByConversationIdAndSenderIdNotAndSentAtAfter(
            Long conversationId,
            Long userId,
            LocalDateTime lastSeenAt
    );

    long countByConversationIdAndSenderIdNot(
            Long conversationId,
            Long userId
    );

    Message findFirstByConversationIdOrderBySentAtDesc(Long conversationId);
}
