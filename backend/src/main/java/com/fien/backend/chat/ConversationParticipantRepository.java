
package com.fien.backend.chat;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ConversationParticipantRepository
        extends JpaRepository<ConversationParticipant, Long> {

    List<ConversationParticipant> findByUserId(Long userId);

    List<ConversationParticipant> findByConversationId(Long conversationId);

    Optional<ConversationParticipant> findByConversationIdAndUserId(
            Long conversationId,
            Long userId
    );

    boolean existsByConversationIdAndUserId(
            Long conversationId,
            Long userId
    );

    @Modifying
    @Query("""
            UPDATE ConversationParticipant cp
            SET cp.lastSeenAt = :lastSeenAt
            WHERE cp.conversationId = :conversationId
            AND cp.userId = :userId
            """)
    void updateLastSeenAt(
            @Param("conversationId") Long conversationId,
            @Param("userId") Long userId,
            @Param("lastSeenAt") LocalDateTime lastSeenAt
    );
}
