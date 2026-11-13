package com.fien.backend.chat;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import org.junit.jupiter.api.Test;

class MessageServiceTest {

    private final MessageService service = new MessageService();

    @Test
    void shouldCreateMessageSuccessfully() {
        Message message = service.createMessage(
                1L, 10L, "Hello!");

        assertEquals(1L, message.getConversationId());
        assertEquals(10L, message.getSenderId());
        assertEquals("Hello!", message.getContent());
        assertNotNull(message.getSentAt());
        assertFalse(message.isRead());
    }

    @Test
    void shouldRejectNullConversationId() {
        assertThrows(IllegalArgumentException.class,
                () -> service.createMessage(null, 10L, "Hello!"));
    }

    @Test
    void shouldRejectNullSenderId() {
        assertThrows(IllegalArgumentException.class,
                () -> service.createMessage(1L, null, "Hello!"));
    }

    @Test
    void shouldRejectEmptyMessage() {
        assertThrows(IllegalArgumentException.class,
                () -> service.createMessage(1L, 10L, "   "));
    }
}