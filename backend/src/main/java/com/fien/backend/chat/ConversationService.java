
package com.fien.backend.chat;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ConversationService {

    private final ConversationRepository conversationRepository;
    private final ConversationParticipantRepository participantRepository;
    private final MessageRepository messageRepository;
    private final MessageService messageService;
    private final UserRepository userRepository;

    public ConversationService(
            ConversationRepository conversationRepository,
            ConversationParticipantRepository participantRepository,
            MessageRepository messageRepository,
            MessageService messageService,
            UserRepository userRepository
    ) {
        this.conversationRepository = conversationRepository;
        this.participantRepository = participantRepository;
        this.messageRepository = messageRepository;
        this.messageService = messageService;
        this.userRepository = userRepository;
    }

    // Open an existing conversation or create a new one from a public profile
    @Transactional
    public Conversation openConversationWithUser(
            String currentUserEmail,
            Long targetUserId
    ) {
        if (currentUserEmail == null || currentUserEmail.isBlank()) {
            throw new IllegalArgumentException("Current user is required");
        }

        NormalUser currentUser = userRepository.findByEmail(
                currentUserEmail.trim().toLowerCase(Locale.ROOT)
        ).orElseThrow(() ->
                new IllegalArgumentException("Current user not found"));

        if (targetUserId == null) {
            throw new IllegalArgumentException("Target user ID cannot be null");
        }

        return createConversation(currentUser.getUserId(), targetUserId);
    }

    // Create a new conversation or reuse an existing active one
    @Transactional
    public Conversation createConversation(Long userOneId, Long userTwoId) {

        if (userOneId == null || userTwoId == null) {
            throw new IllegalArgumentException("User IDs cannot be null");
        }

        if (userOneId.equals(userTwoId)) {
            throw new IllegalArgumentException(
                    "A user cannot create a conversation with themselves");
        }

        List<Long> userIds = List.of(
                Math.min(userOneId, userTwoId),
                Math.max(userOneId, userTwoId)
        );

        List<NormalUser> lockedUsers = userRepository.lockUsersByIds(userIds);

        if (lockedUsers.size() != 2) {
            throw new IllegalArgumentException("One or both users not found");
        }

        for (ConversationParticipant participant :
                participantRepository.findByUserId(userOneId)) {

            Long conversationId = participant.getConversationId();

            List<ConversationParticipant> participants =
                    participantRepository.findByConversationId(conversationId);

            if (participants.size() != 2) {
                continue;
            }

            ConversationParticipant otherParticipant = participants.stream()
                    .filter(p -> p.getUserId().equals(userTwoId))
                    .findFirst()
                    .orElse(null);

            if (otherParticipant == null) {
                continue;
            }

            // Do not reuse a conversation deleted by either participant
            if (participant.getDeletedAt() != null ||
                    otherParticipant.getDeletedAt() != null) {
                continue;
            }

            // Restore visibility for the current user only
            if (participant.getHiddenAt() != null) {
                participant.setHiddenAt(null);
                participantRepository.save(participant);
            }

            return conversationRepository.findById(conversationId)
                    .orElseThrow(() ->
                            new IllegalArgumentException("Conversation not found"));
        }

        Conversation conversation =
                conversationRepository.save(new Conversation());

        ConversationParticipant participantOne =
                new ConversationParticipant();

        participantOne.setConversationId(conversation.getId());
        participantOne.setUserId(userOneId);

        ConversationParticipant participantTwo =
                new ConversationParticipant();

        participantTwo.setConversationId(conversation.getId());
        participantTwo.setUserId(userTwoId);

        participantRepository.save(participantOne);
        participantRepository.save(participantTwo);

        return conversation;
    }

    // Hide conversation
    @Transactional
    public void hideConversation(Long conversationId, Long userId) {

        ConversationParticipant participant =
                getParticipant(conversationId, userId);

        participant.setHiddenAt(LocalDateTime.now());

        participantRepository.save(participant);
    }

    // Unhide conversation
    @Transactional
    public void unhideConversation(Long conversationId, Long userId) {

        ConversationParticipant participant =
                getParticipant(conversationId, userId);

        if (participant.getDeletedAt() != null) {
            throw new IllegalArgumentException(
                    "Cannot unhide a deleted conversation");
        }

        participant.setHiddenAt(null);

        participantRepository.save(participant);
    }

    // Delete conversation for this user only
    @Transactional
    public void deleteConversation(Long conversationId, Long userId) {

        ConversationParticipant participant =
                getParticipant(conversationId, userId);

        participant.setDeletedAt(LocalDateTime.now());
        participant.setHiddenAt(null);

        participantRepository.save(participant);
    }

    // Get active conversations
    @Transactional(readOnly = true)
    public List<ConversationSummaryDTO> getMyConversations(Long userId) {

        validateUserId(userId);

        List<ConversationParticipant> participations =
                participantRepository.findByUserId(userId);

        List<ConversationSummaryDTO> summaries = new ArrayList<>();

        for (ConversationParticipant participant : participations) {

            if (participant.getHiddenAt() != null ||
                    participant.getDeletedAt() != null) {
                continue;
            }

            ConversationSummaryDTO summary =
                    buildConversationSummary(participant, userId);

            if (summary != null) {
                summaries.add(summary);
            }
        }

        sortConversations(summaries);

        return summaries;
    }

    // Get hidden conversations
    @Transactional(readOnly = true)
    public List<ConversationSummaryDTO> getHiddenConversations(Long userId) {

        validateUserId(userId);

        List<ConversationParticipant> participations =
                participantRepository.findByUserId(userId);

        List<ConversationSummaryDTO> summaries = new ArrayList<>();

        for (ConversationParticipant participant : participations) {

            if (participant.getHiddenAt() == null ||
                    participant.getDeletedAt() != null) {
                continue;
            }

            ConversationSummaryDTO summary =
                    buildConversationSummary(participant, userId);

            if (summary != null) {
                summaries.add(summary);
            }
        }

        sortConversations(summaries);

        return summaries;
    }

    // Update last seen
    @Transactional
    public void updateLastSeen(Long conversationId, Long userId) {

        getParticipant(conversationId, userId);

        participantRepository.updateLastSeenAt(
                conversationId,
                userId,
                LocalDateTime.now()
        );
    }

    private ConversationParticipant getParticipant(
            Long conversationId,
            Long userId
    ) {

        if (conversationId == null || userId == null) {
            throw new IllegalArgumentException(
                    "Conversation ID and User ID cannot be null");
        }

        ConversationParticipant participant =
                participantRepository.findByConversationIdAndUserId(
                        conversationId, userId)
                        .orElseThrow(() -> new ForbiddenException(
                                "User is not a participant in this conversation"));

        if (participant.getDeletedAt() != null) {
            throw new IllegalArgumentException(
                    "Conversation has been deleted");
        }

        return participant;
    }

    private void validateUserId(Long userId) {

        if (userId == null) {
            throw new IllegalArgumentException("User ID cannot be null");
        }
    }

    private ConversationSummaryDTO buildConversationSummary(
            ConversationParticipant myParticipation,
            Long userId
    ) {

        Long conversationId = myParticipation.getConversationId();

        List<ConversationParticipant> participants =
                participantRepository.findByConversationId(conversationId);

        Long otherUserId = participants.stream()
                .filter(p -> !p.getUserId().equals(userId))
                .map(ConversationParticipant::getUserId)
                .findFirst()
                .orElse(null);

        if (otherUserId == null) {
            return null;
        }

        NormalUser otherUser = userRepository.findById(otherUserId)
                .orElseThrow(() ->
                        new IllegalArgumentException("Other user not found"));

        String otherUserName = otherUser.getUserName();

        Message lastMessage =
                messageRepository.findFirstByConversationIdOrderBySentAtDesc(
                        conversationId);

        long unreadCount =
                messageService.getUnreadMessagesCount(conversationId, userId);

        return new ConversationSummaryDTO(
                conversationId,
                otherUserId,
                otherUserName,
                lastMessage != null ? lastMessage.getContent() : null,
                lastMessage != null ? lastMessage.getSentAt() : null,
                unreadCount
        );
    }

    private void sortConversations(
            List<ConversationSummaryDTO> summaries
    ) {

        summaries.sort((a, b) -> {
            if (a.getLastMessageAt() == null) return 1;
            if (b.getLastMessageAt() == null) return -1;

            return b.getLastMessageAt().compareTo(a.getLastMessageAt());
        });
    }
}
