
package com.fien.backend.chat;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.time.LocalDateTime;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;

@DataJpaTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:messagedb;DB_CLOSE_DELAY=-1",
        "spring.datasource.driver-class-name=org.h2.Driver",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "spring.jpa.hibernate.ddl-auto=create-drop",
        "spring.jpa.database-platform=org.hibernate.dialect.H2Dialect",
"spring.flyway.enabled=false"
})
class MessageRepositoryIntegrationTest {

    @Autowired
    private MessageRepository messageRepository;

    @Autowired
    private ConversationRepository conversationRepository;

    @Test
    void shouldCountOnlyUnreadMessagesThatAreNotDeleted() {

        // Create a conversation
        Conversation conversation = new Conversation();
        conversation = conversationRepository.save(conversation);

        LocalDateTime now = LocalDateTime.now();

        // First message: received and not deleted
        Message unreadMessage = new Message();
        unreadMessage.setConversationId(conversation.getId());
        unreadMessage.setSenderId(20L);
        unreadMessage.setContent("Unread message");
        unreadMessage.setSentAt(now.minusMinutes(2));
        messageRepository.save(unreadMessage);

        // Second message: received but deleted
        Message deletedMessage = new Message();
        deletedMessage.setConversationId(conversation.getId());
        deletedMessage.setSenderId(20L);
        deletedMessage.setContent("Deleted message");
        deletedMessage.setSentAt(now.minusMinutes(1));
        deletedMessage.setDeletedAt(now);
        messageRepository.save(deletedMessage);

        // Third message: sent by the current user
        Message ownMessage = new Message();
        ownMessage.setConversationId(conversation.getId());
        ownMessage.setSenderId(10L);
        ownMessage.setContent("My own message");
        ownMessage.setSentAt(now);
        messageRepository.save(ownMessage);

        // Count unread messages for user 10
        long count = messageRepository
                .countByConversationIdAndSenderIdNotAndDeletedAtIsNull(
                        conversation.getId(),
                        10L
                );

        assertEquals(1L, count);
    }

    @Test
    void shouldCountUnreadMessagesAfterLastSeen() {

        Conversation conversation = new Conversation();
        conversation = conversationRepository.save(conversation);

        LocalDateTime lastSeenAt = LocalDateTime.now();

        // Message before last seen: should not count
        Message oldMessage = new Message();
        oldMessage.setConversationId(conversation.getId());
        oldMessage.setSenderId(20L);
        oldMessage.setContent("Old message");
        oldMessage.setSentAt(lastSeenAt.minusMinutes(5));
        messageRepository.save(oldMessage);

        // Message after last seen: should count
        Message newMessage = new Message();
        newMessage.setConversationId(conversation.getId());
        newMessage.setSenderId(20L);
        newMessage.setContent("New message");
        newMessage.setSentAt(lastSeenAt.plusMinutes(1));
        messageRepository.save(newMessage);

        // Deleted message after last seen: should not count
        Message deletedMessage = new Message();
        deletedMessage.setConversationId(conversation.getId());
        deletedMessage.setSenderId(20L);
        deletedMessage.setContent("Deleted message");
        deletedMessage.setSentAt(lastSeenAt.plusMinutes(2));
        deletedMessage.setDeletedAt(LocalDateTime.now());
        messageRepository.save(deletedMessage);

        long count = messageRepository
                .countByConversationIdAndSenderIdNotAndDeletedAtIsNullAndSentAtAfter(
                        conversation.getId(),
                        10L,
                        lastSeenAt
                );

        assertEquals(1L, count);
    }
}
