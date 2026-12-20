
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
            messageRepository,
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
                messageRepository,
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
                messageRepository,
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

    @Test
    void shouldCreateNewConversationIfOldOneWasDeleted() {

        ConversationParticipant participantOne =
                new ConversationParticipant();
        participantOne.setConversationId(1L);
        participantOne.setUserId(10L);
        participantOne.setDeletedAt(java.time.LocalDateTime.now());

        ConversationParticipant participantTwo =
                new ConversationParticipant();
        participantTwo.setConversationId(1L);
        participantTwo.setUserId(20L);

        when(participantRepository.findByUserId(10L))
                .thenReturn(List.of(participantOne));

        when(participantRepository.findByConversationId(1L))
                .thenReturn(List.of(participantOne, participantTwo));

        Conversation newConversation = new Conversation();
        newConversation.setId(2L);

        when(conversationRepository.save(any(Conversation.class)))
                .thenReturn(newConversation);

        Conversation result = service.createConversation(10L, 20L);

        assertEquals(2L, result.getId());

        verify(conversationRepository).save(any(Conversation.class));

        verify(participantRepository, times(2))
                .save(any(ConversationParticipant.class));
    }
}

