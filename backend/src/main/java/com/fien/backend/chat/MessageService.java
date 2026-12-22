
package com.fien.backend.chat;

import com.fien.backend.notification.NotificationService;
import com.fien.backend.notification.NotificationType;

import java.time.LocalDateTime;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class MessageService {

    private final MessageRepository messageRepository;
    private final ConversationRepository conversationRepository;
    private final ConversationParticipantRepository participantRepository;
    private final NotificationService notificationService;

    public MessageService(
            MessageRepository messageRepository,
            ConversationRepository conversationRepository,
            ConversationParticipantRepository participantRepository,
            NotificationService notificationService
    ) {
        this.messageRepository = messageRepository;
        this.conversationRepository = conversationRepository;
        this.participantRepository = participantRepository;
        this.notificationService = notificationService;
    }

    @Transactional
    public Message createMessage(
            Long conversationId,
            Long senderId,
            String content) {

        if (conversationId == null || senderId == null) {
            throw new IllegalArgumentException(
                    "Conversation ID and Sender ID cannot be null");
        }

        if (content == null || content.trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Message content cannot be empty");
        }

        Conversation conversation = conversationRepository.findById(conversationId)
                .orElseThrow(() -> new IllegalArgumentException(
                        "Conversation not found"));

        getActiveParticipant(conversationId, senderId);

        Message message = new Message();
        message.setConversationId(conversationId);
        message.setSenderId(senderId);
        message.setContent(content.trim());
        message.setSentAt(LocalDateTime.now());

        Message savedMessage = messageRepository.save(message);

        conversation.setLastMessageAt(savedMessage.getSentAt());
        conversationRepository.save(conversation);

        // Notify the other active participant
        List<ConversationParticipant> participants =
                participantRepository.findByConversationId(conversationId);

        for (ConversationParticipant otherParticipant : participants) {

            if (!otherParticipant.getUserId().equals(senderId)
                    && otherParticipant.getDeletedAt() == null) {

                notificationService.createNotification(
                        otherParticipant.getUserId(),
                        "You received a new message",
                        NotificationType.NEW_MESSAGE
                );

                break;
            }
        }

        return savedMessage;
    }

    @Transactional(readOnly = true)
    public List<Message> getConversationMessages(
            Long conversationId,
            Long userId) {

        if (conversationId == null || userId == null) {
            throw new IllegalArgumentException(
                    "Conversation ID and User ID cannot be null");
        }

        if (!conversationRepository.existsById(conversationId)) {
            throw new IllegalArgumentException("Conversation not found");
        }

        getActiveParticipant(conversationId, userId);

        return messageRepository.findByConversationIdOrderBySentAtAsc(
                conversationId);
    }

    @Transactional(readOnly = true)
    public long getUnreadMessagesCount(Long conversationId, Long userId) {

        if (conversationId == null || userId == null) {
            throw new IllegalArgumentException(
                    "Conversation ID and User ID cannot be null");
        }

        if (!conversationRepository.existsById(conversationId)) {
            throw new IllegalArgumentException("Conversation not found");
        }

        ConversationParticipant participant =
                getActiveParticipant(conversationId, userId);

        LocalDateTime lastSeenAt = participant.getLastSeenAt();

        if (lastSeenAt == null) {
            return messageRepository
                    .countByConversationIdAndSenderIdNotAndDeletedAtIsNull(
                            conversationId, userId);
        }

        return messageRepository
                .countByConversationIdAndSenderIdNotAndDeletedAtIsNullAndSentAtAfter(
                        conversationId, userId, lastSeenAt);
    }

    @Transactional
    public Message editMessage(Long messageId, Long senderId, String newContent) {

        if (messageId == null || senderId == null) {
            throw new IllegalArgumentException(
                    "Message ID and Sender ID cannot be null");
        }

        if (newContent == null || newContent.trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Message content cannot be empty");
        }

        Message message = messageRepository.findById(messageId)
                .orElseThrow(() -> new IllegalArgumentException(
                        "Message not found"));

        getActiveParticipant(message.getConversationId(), senderId);

        if (!message.getSenderId().equals(senderId)) {
            throw new ForbiddenException(
                    "Only the message sender can edit this message");
        }

        if (message.getDeletedAt() != null) {
            throw new IllegalArgumentException(
                    "Cannot edit a deleted message");
        }

        message.setContent(newContent.trim());
        message.setEditedAt(LocalDateTime.now());

        return messageRepository.save(message);
    }

    @Transactional
    public void deleteMessage(Long messageId, Long senderId) {

        if (messageId == null || senderId == null) {
            throw new IllegalArgumentException(
                    "Message ID and Sender ID cannot be null");
        }

        Message message = messageRepository.findById(messageId)
                .orElseThrow(() -> new IllegalArgumentException(
                        "Message not found"));

        getActiveParticipant(message.getConversationId(), senderId);

        if (!message.getSenderId().equals(senderId)) {
            throw new ForbiddenException(
                    "Only the message sender can delete this message");
        }

        if (message.getDeletedAt() != null) {
            throw new IllegalArgumentException(
                    "Message is already deleted");
        }

        message.setDeletedAt(LocalDateTime.now());
        message.setContent("This message was deleted");

        messageRepository.save(message);
    }

    private ConversationParticipant getActiveParticipant(
            Long conversationId,
            Long userId) {

        ConversationParticipant participant =
                participantRepository.findByConversationIdAndUserId(
                        conversationId, userId)
                        .orElseThrow(() -> new ForbiddenException(
                                "User is not a participant in this conversation"));

        if (participant.getDeletedAt() != null) {
            throw new ForbiddenException(
                    "This conversation has been deleted for this user");
        }

        return participant;
    }
}
