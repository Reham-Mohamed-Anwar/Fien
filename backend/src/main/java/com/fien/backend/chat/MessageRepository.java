
package com.fien.backend.chat;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.time.LocalDateTime;

public interface MessageRepository extends JpaRepository<Message, Long> {

    // Return all messages, including deleted ones,
    // so deleted messages can appear in the conversation history.
    List<Message> findByConversationIdOrderBySentAtAsc(Long conversationId);

    // Return only the messages sent after a participant's visibility cutoff.
    List<Message> findByConversationIdAndSentAtAfterOrderBySentAtAsc(
            Long conversationId,
            LocalDateTime visibleFrom
    );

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

    // Get the latest message sent after a participant's visibility cutoff.
    Message findFirstByConversationIdAndSentAtAfterOrderBySentAtDesc(
            Long conversationId,
            LocalDateTime visibleFrom
    );

    // Every message this user can see in any conversation has reached them.
    @Modifying
    @Query("""
            UPDATE Message m
            SET m.deliveredAt = :now
            WHERE m.deliveredAt IS NULL
              AND m.senderId <> :userId
              AND EXISTS (
                  SELECT p.id FROM ConversationParticipant p
                  WHERE p.conversationId = m.conversationId
                    AND p.userId = :userId
                    AND p.deletedAt IS NULL
                    AND (p.visibleFrom IS NULL OR m.sentAt > p.visibleFrom))
            """)
    void markDelivered(
            @Param("userId") Long userId,
            @Param("now") LocalDateTime now
    );

    // This user opened the conversation.
    @Modifying
    @Query("""
            UPDATE Message m
            SET m.seenAt = :now,
                m.deliveredAt = COALESCE(m.deliveredAt, :now)
            WHERE m.conversationId = :conversationId
              AND m.seenAt IS NULL
              AND m.senderId <> :userId
              AND EXISTS (
                  SELECT p.id FROM ConversationParticipant p
                  WHERE p.conversationId = m.conversationId
                    AND p.userId = :userId
                    AND p.deletedAt IS NULL
                    AND (p.visibleFrom IS NULL OR m.sentAt > p.visibleFrom))
            """)
    void markSeen(
            @Param("conversationId") Long conversationId,
            @Param("userId") Long userId,
            @Param("now") LocalDateTime now
    );
}
