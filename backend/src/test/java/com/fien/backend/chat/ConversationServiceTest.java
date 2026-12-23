
package com.fien.backend.chat;


import com.fien.backend.user.UserRepository;
import com.fien.backend.user.NormalUser;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.BeforeEach;

class ConversationServiceTest {

    private final ConversationRepository conversationRepository =
            mock(ConversationRepository.class);

    private final ConversationParticipantRepository participantRepository =
            mock(ConversationParticipantRepository.class);

    private final MessageRepository messageRepository =
            mock(MessageRepository.class);

    private final UserRepository userRepository = mock(UserRepository.class);

    private final MessageService messageService =
            mock(MessageService.class);

    private final ConversationService service = new ConversationService(
            conversationRepository,
            participantRepository,
            messageService,
            userRepository
    );


    @BeforeEach
    void setUp() {
        when(userRepository.lockUsersByIds(anyList()))
                .thenReturn(List.of(
                        mock(NormalUser.class),
                        mock(NormalUser.class)
                ));
    }
    @Test
    void shouldCreateConversationBetweenTwoUsers() {

        when(participantRepository.findByUserId(10L))
                .thenReturn(List.of());

        Conversation savedConversation = new Conversation();
        savedConversation.setId(1L);

        when(conversationRepository.save(any(Conversation.class)))
                .thenReturn(savedConversation);

        Conversation result = service.createConversation(10L, 20L);

        assertEquals(1L, result.getId());

        verify(conversationRepository).save(any(Conversation.class));
        verify(participantRepository, times(2))
                .save(any(ConversationParticipant.class));
    }

    @Test
    void shouldRejectNullUserId() {

        assertThrows(IllegalArgumentException.class,
                () -> service.createConversation(null, 20L));

        verifyNoInteractions(
                conversationRepository,
                participantRepository,
                messageService,
            userRepository
    );
    }

    @Test
    void shouldRejectSameUser() {

        assertThrows(IllegalArgumentException.class,
                () -> service.createConversation(10L, 10L));

        verifyNoInteractions(
                conversationRepository,
                participantRepository,
                messageService,
            userRepository
    );
    }

    @Test
    void shouldReuseExistingActiveConversation() {

        Conversation existingConversation = new Conversation();
        existingConversation.setId(1L);

        ConversationParticipant participantOne =
                new ConversationParticipant();
        participantOne.setConversationId(1L);
        participantOne.setUserId(10L);

        ConversationParticipant participantTwo =
                new ConversationParticipant();
        participantTwo.setConversationId(1L);
        participantTwo.setUserId(20L);

        when(participantRepository.findByUserId(10L))
                .thenReturn(List.of(participantOne));

        when(participantRepository.findByConversationId(1L))
                .thenReturn(List.of(participantOne, participantTwo));

        when(conversationRepository.findById(1L))
                .thenReturn(Optional.of(existingConversation));

        Conversation result = service.createConversation(10L, 20L);

        assertEquals(1L, result.getId());

        verify(conversationRepository, never())
                .save(any(Conversation.class));

        verify(participantRepository, never())
                .save(any(ConversationParticipant.class));
    }

    private ConversationParticipant participant(
            Long conversationId, Long userId) {

        ConversationParticipant participant = new ConversationParticipant();
        participant.setConversationId(conversationId);
        participant.setUserId(userId);
        return participant;
    }

    private Conversation existingConversation(
            Long id,
            java.time.LocalDateTime lastMessageAt,
            ConversationParticipant one,
            ConversationParticipant two) {

        Conversation conversation = new Conversation();
        conversation.setId(id);
        conversation.setLastMessageAt(lastMessageAt);

        when(participantRepository.findByConversationId(id))
                .thenReturn(List.of(one, two));
        when(conversationRepository.findById(id))
                .thenReturn(Optional.of(conversation));

        return conversation;
    }

    @Test
    void shouldReuseAndRestoreConversationDeletedByCurrentUser() {

        ConversationParticipant me = participant(1L, 10L);
        me.setDeletedAt(java.time.LocalDateTime.now());
        ConversationParticipant other = participant(1L, 20L);

        when(participantRepository.findByUserId(10L)).thenReturn(List.of(me));
        existingConversation(1L, java.time.LocalDateTime.now(), me, other);

        assertEquals(1L, service.createConversation(10L, 20L).getId());

        assertNull(me.getDeletedAt());
        verify(participantRepository).save(me);
        verify(conversationRepository, never()).save(any(Conversation.class));
    }

    @Test
    void shouldReuseConversationDeletedByOtherUserWithoutRestoringItForThem() {

        ConversationParticipant me = participant(1L, 10L);
        ConversationParticipant other = participant(1L, 20L);
        other.setDeletedAt(java.time.LocalDateTime.now());

        when(participantRepository.findByUserId(10L)).thenReturn(List.of(me));
        existingConversation(1L, java.time.LocalDateTime.now(), me, other);

        assertEquals(1L, service.createConversation(10L, 20L).getId());

        assertNotNull(other.getDeletedAt());
        verify(conversationRepository, never()).save(any(Conversation.class));
    }

    @Test
    void shouldResolveOldDuplicatesToTheMostRecentConversationForBothUsers() {

        java.time.LocalDateTime now = java.time.LocalDateTime.now();
        ConversationParticipant oldOne = participant(1L, 10L);
        ConversationParticipant oldTwo = participant(1L, 20L);
        ConversationParticipant newOne = participant(2L, 10L);
        ConversationParticipant newTwo = participant(2L, 20L);

        when(participantRepository.findByUserId(10L))
                .thenReturn(List.of(oldOne, newOne));
        when(participantRepository.findByUserId(20L))
                .thenReturn(List.of(newTwo, oldTwo));
        existingConversation(1L, now.minusDays(1), oldOne, oldTwo);
        existingConversation(2L, now, newOne, newTwo);

        assertEquals(2L, service.createConversation(10L, 20L).getId());
        assertEquals(2L, service.createConversation(20L, 10L).getId());
    }
}
