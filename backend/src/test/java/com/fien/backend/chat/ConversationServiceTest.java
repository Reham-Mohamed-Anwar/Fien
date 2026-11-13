package com.fien.backend.chat;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import org.junit.jupiter.api.Test;

class ConversationServiceTest {

    private final ConversationService service = new ConversationService();

    @Test
    void shouldCreateConversationBetweenTwoUsers() {
        Conversation conversation = service.createConversation(10L, 20L);

        assertEquals(10L, conversation.getUserOneId());
        assertEquals(20L, conversation.getUserTwoId());
    }

    @Test
    void shouldRejectNullUserId() {
        assertThrows(IllegalArgumentException.class,
                () -> service.createConversation(null, 20L));
    }

    @Test
    void shouldRejectSameUser() {
        assertThrows(IllegalArgumentException.class,
                () -> service.createConversation(10L, 10L));
    }
}