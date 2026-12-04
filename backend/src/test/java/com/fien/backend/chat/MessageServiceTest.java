
package com.fien.backend.chat;

import com.fien.backend.notification.NotificationService;
import com.fien.backend.notification.NotificationType;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.any;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.Test;

class MessageServiceTest {

    private final MessageRepository messageRepository =
            mock(MessageRepository.class);

    private final ConversationRepository conversationRepository =
            mock(ConversationRepository.class);

    private final ConversationParticipantRepository participantRepository =
            mock(ConversationParticipantRepository.class);

    private final NotificationService notificationService =
            mock(NotificationService.class);

    private final MessageService service = new MessageService(
            messageRepository,
            conversationRepository,
            participantRepository,
            notificationService
    );

    private ConversationParticipant activeParticipant() {
        return new ConversationParticipant();
    }

    private Message existingMessage() {
        Message message = new Message();
        message.setId(1L);
        message.setConversationId(1L);
        message.setSenderId(10L);
        message.setContent("Original message");
        message.setSentAt(LocalDateTime.now().minusMinutes(5));
        return message;
    }

    @Test
    void shouldCreateMessageSuccessfully() {

        Conversation conversation = new Conversation();
        conversation.setId(1L);

        ConversationParticipant sender = new ConversationParticipant();
        sender.setUserId(10L);

        ConversationParticipant receiver = new ConversationParticipant();
        receiver.setUserId(20L);

        when(conversationRepository.findById(1L))
                .thenReturn(Optional.of(conversation));

        when(participantRepository.findByConversationIdAndUserId(1L, 10L))
                .thenReturn(Optional.of(sender));

        when(participantRepository.findByConversationId(1L))
                .thenReturn(List.of(sender, receiver));

        when(messageRepository.save(any(Message.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        Message message = service.createMessage(1L, 10L, "Hello!");

        assertEquals(1L, message.getConversationId());
        assertEquals(10L, message.getSenderId());
        assertEquals("Hello!", message.getContent());
        assertNotNull(message.getSentAt());

        verify(messageRepository).save(any(Message.class));
        verify(conversationRepository).save(conversation);

        verify(notificationService).createNotification(
                20L,
                "You received a new message",
                NotificationType.NEW_MESSAGE
        );

        verify(notificationService, never()).createNotification(
                10L,
                "You received a new message",
                NotificationType.NEW_MESSAGE
        );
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

    @Test
    void shouldRejectNonParticipant() {
        Conversation conversation = new Conversation();
        conversation.setId(1L);

        when(conversationRepository.findById(1L))
                .thenReturn(Optional.of(conversation));

        when(participantRepository.findByConversationIdAndUserId(1L, 10L))
                .thenReturn(Optional.empty());

        assertThrows(ForbiddenException.class,
                () -> service.createMessage(1L, 10L, "Hello!"));

        verifyNoInteractions(messageRepository);
        verifyNoInteractions(notificationService);
    }

    @Test
    void shouldRejectDeletedParticipantFromSendingMessage() {
        Conversation conversation = new Conversation();
        conversation.setId(1L);

        ConversationParticipant participant = new ConversationParticipant();
        participant.setDeletedAt(LocalDateTime.now());

        when(conversationRepository.findById(1L))
                .thenReturn(Optional.of(conversation));

        when(participantRepository.findByConversationIdAndUserId(1L, 10L))
                .thenReturn(Optional.of(participant));

        assertThrows(ForbiddenException.class,
                () -> service.createMessage(1L, 10L, "Hello!"));

        verifyNoInteractions(messageRepository);
        verifyNoInteractions(notificationService);
    }

    @Test
    void shouldRejectMissingConversation() {
        when(conversationRepository.findById(1L))
                .thenReturn(Optional.empty());

        assertThrows(IllegalArgumentException.class,
                () -> service.createMessage(1L, 10L, "Hello!"));

        verifyNoInteractions(messageRepository);
        verifyNoInteractions(notificationService);
    }

    @Test
    void shouldGetConversationMessagesSuccessfully() {
        when(conversationRepository.existsById(1L)).thenReturn(true);

        when(participantRepository.findByConversationIdAndUserId(1L, 10L))
                .thenReturn(Optional.of(activeParticipant()));

        List<Message> messages = List.of(existingMessage());

        when(messageRepository.findByConversationIdOrderBySentAtAsc(1L))
                .thenReturn(messages);

        List<Message> result = service.getConversationMessages(1L, 10L);

        assertEquals(1, result.size());
        assertEquals("Original message", result.get(0).getContent());
    }

    @Test
    void shouldRejectDeletedParticipantFromReadingMessages() {
        ConversationParticipant participant = new ConversationParticipant();
        participant.setDeletedAt(LocalDateTime.now());

        when(conversationRepository.existsById(1L)).thenReturn(true);

        when(participantRepository.findByConversationIdAndUserId(1L, 10L))
                .thenReturn(Optional.of(participant));

        assertThrows(ForbiddenException.class,
                () -> service.getConversationMessages(1L, 10L));

        verifyNoInteractions(messageRepository);
    }

    @Test
    void shouldEditMessageSuccessfully() {
        Message message = existingMessage();

        when(messageRepository.findById(1L))
                .thenReturn(Optional.of(message));

        when(participantRepository.findByConversationIdAndUserId(1L, 10L))
                .thenReturn(Optional.of(activeParticipant()));

        when(messageRepository.save(any(Message.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        Message result = service.editMessage(1L, 10L, "Updated message");

        assertEquals("Updated message", result.getContent());
        assertNotNull(result.getEditedAt());

        verify(messageRepository).save(message);
    }

    @Test
    void shouldRejectEditingMessageByAnotherUser() {
        Message message = existingMessage();

        when(messageRepository.findById(1L))
                .thenReturn(Optional.of(message));

        when(participantRepository.findByConversationIdAndUserId(1L, 20L))
                .thenReturn(Optional.of(activeParticipant()));

        assertThrows(ForbiddenException.class,
                () -> service.editMessage(1L, 20L, "Updated"));

        verify(messageRepository, never()).save(any(Message.class));
    }

    @Test
    void shouldRejectEditingDeletedMessage() {
        Message message = existingMessage();
        message.setDeletedAt(LocalDateTime.now());

        when(messageRepository.findById(1L))
                .thenReturn(Optional.of(message));

        when(participantRepository.findByConversationIdAndUserId(1L, 10L))
                .thenReturn(Optional.of(activeParticipant()));

        assertThrows(IllegalArgumentException.class,
                () -> service.editMessage(1L, 10L, "Updated"));

        verify(messageRepository, never()).save(any(Message.class));
    }

    @Test
    void shouldRejectDeletedParticipantFromEditingMessage() {
        Message message = existingMessage();

        ConversationParticipant participant = new ConversationParticipant();
        participant.setDeletedAt(LocalDateTime.now());

        when(messageRepository.findById(1L))
                .thenReturn(Optional.of(message));

        when(participantRepository.findByConversationIdAndUserId(1L, 10L))
                .thenReturn(Optional.of(participant));

        assertThrows(ForbiddenException.class,
                () -> service.editMessage(1L, 10L, "Updated"));

        verify(messageRepository, never()).save(any(Message.class));
    }

    @Test
    void shouldSoftDeleteMessageSuccessfully() {
        Message message = existingMessage();

        when(messageRepository.findById(1L))
                .thenReturn(Optional.of(message));

        when(participantRepository.findByConversationIdAndUserId(1L, 10L))
                .thenReturn(Optional.of(activeParticipant()));

        service.deleteMessage(1L, 10L);

        assertNotNull(message.getDeletedAt());
        assertEquals("This message was deleted", message.getContent());

        verify(messageRepository).save(message);
    }

    @Test
    void shouldRejectDeletingMessageByAnotherUser() {
        Message message = existingMessage();

        when(messageRepository.findById(1L))
                .thenReturn(Optional.of(message));

        when(participantRepository.findByConversationIdAndUserId(1L, 20L))
                .thenReturn(Optional.of(activeParticipant()));

        assertThrows(ForbiddenException.class,
                () -> service.deleteMessage(1L, 20L));

        verify(messageRepository, never()).save(any(Message.class));
    }

    @Test
    void shouldRejectUnreadCountForNonExistingConversation() {
        when(conversationRepository.existsById(1L)).thenReturn(false);

        assertThrows(IllegalArgumentException.class,
                () -> service.getUnreadMessagesCount(1L, 10L));

        verifyNoInteractions(messageRepository);
    }

    @Test
    void shouldCountUnreadMessagesAfterLastSeen() {
        LocalDateTime lastSeenAt = LocalDateTime.now().minusMinutes(10);

        ConversationParticipant participant = new ConversationParticipant();
        participant.setLastSeenAt(lastSeenAt);

        when(conversationRepository.existsById(1L)).thenReturn(true);

        when(participantRepository.findByConversationIdAndUserId(1L, 10L))
                .thenReturn(Optional.of(participant));

        when(messageRepository
                .countByConversationIdAndSenderIdNotAndDeletedAtIsNullAndSentAtAfter(
                        1L, 10L, lastSeenAt))
                .thenReturn(3L);

        long count = service.getUnreadMessagesCount(1L, 10L);

        assertEquals(3L, count);
    }

    @Test
    void shouldCountUnreadMessagesWhenLastSeenIsNull() {
        ConversationParticipant participant = new ConversationParticipant();
        participant.setLastSeenAt(null);

        when(conversationRepository.existsById(1L)).thenReturn(true);

        when(participantRepository.findByConversationIdAndUserId(1L, 10L))
                .thenReturn(Optional.of(participant));

        when(messageRepository
                .countByConversationIdAndSenderIdNotAndDeletedAtIsNull(
                        1L, 10L))
                .thenReturn(5L);

        long count = service.getUnreadMessagesCount(1L, 10L);

        assertEquals(5L, count);
    }

    @Test
    void shouldRejectUnreadCountForNonParticipant() {
        when(conversationRepository.existsById(1L)).thenReturn(true);

        when(participantRepository.findByConversationIdAndUserId(1L, 999L))
                .thenReturn(Optional.empty());

        assertThrows(ForbiddenException.class,
                () -> service.getUnreadMessagesCount(1L, 999L));

        verifyNoInteractions(messageRepository);
    }
@Test
void shouldNotNotifyDeletedReceiver() {
    Conversation conversation = new Conversation();
    conversation.setId(1L);

    ConversationParticipant sender = new ConversationParticipant();
    sender.setUserId(10L);

    ConversationParticipant deletedReceiver = new ConversationParticipant();
    deletedReceiver.setUserId(20L);
    deletedReceiver.setDeletedAt(LocalDateTime.now());

    when(conversationRepository.findById(1L))
            .thenReturn(Optional.of(conversation));

    when(participantRepository.findByConversationIdAndUserId(1L, 10L))
            .thenReturn(Optional.of(sender));

    when(participantRepository.findByConversationId(1L))
            .thenReturn(List.of(sender, deletedReceiver));

    when(messageRepository.save(any(Message.class)))
            .thenAnswer(invocation -> invocation.getArgument(0));

    service.createMessage(1L, 10L, "Hello!");

    verify(notificationService, never()).createNotification(
            any(Long.class),
            any(String.class),
            any(NotificationType.class)
    );
}

@Test
void shouldNotNotifyWhenMessageSavingFails() {
    Conversation conversation = new Conversation();
    conversation.setId(1L);

    ConversationParticipant sender = new ConversationParticipant();
    sender.setUserId(10L);

    when(conversationRepository.findById(1L))
            .thenReturn(Optional.of(conversation));

    when(participantRepository.findByConversationIdAndUserId(1L, 10L))
            .thenReturn(Optional.of(sender));

    when(messageRepository.save(any(Message.class)))
            .thenThrow(new RuntimeException("Database error"));

    assertThrows(RuntimeException.class,
            () -> service.createMessage(1L, 10L, "Hello!"));

    verifyNoInteractions(notificationService);
}
}
