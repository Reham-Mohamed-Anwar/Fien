package com.fien.backend.notification;

import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class NotificationService {

    private final NotificationRepository notificationRepository;

    public NotificationService(NotificationRepository notificationRepository) {
        this.notificationRepository = notificationRepository;
    }

    // Ordinary notifications that open nothing.
    public Notification createNotification(
            Long recipientUserId,
            String content,
            NotificationType type) {

        return save(recipientUserId, null, null, null, content, type);
    }

    // A new chat message; the conversation is what the notification opens.
    public Notification createMessageNotification(
            Long recipientUserId,
            Long conversationId,
            String content) {

        if (conversationId == null) {
            throw new IllegalArgumentException(
                    "Conversation ID cannot be null"
            );
        }

        return save(
                recipientUserId,
                null,
                null,
                conversationId,
                content,
                NotificationType.NEW_MESSAGE
        );
    }

    // Method for notifications linked to a post and an AI match.
    public Notification createNotification(
            Long recipientUserId,
            Long postId,
            Long matchId,
            String content,
            NotificationType type) {

        return save(recipientUserId, postId, matchId, null, content, type);
    }

    private Notification save(
            Long recipientUserId,
            Long postId,
            Long matchId,
            Long conversationId,
            String content,
            NotificationType type) {

        if (recipientUserId == null) {
            throw new IllegalArgumentException(
                    "Recipient user ID cannot be null"
            );
        }

        if (content == null || content.trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Content cannot be empty"
            );
        }

        if (type == null) {
            throw new IllegalArgumentException(
                    "Notification type cannot be null"
            );
        }

        Notification notification = new Notification();
        notification.setRecipientUserId(recipientUserId);
        notification.setPostId(postId);
        notification.setMatchId(matchId);
        notification.setConversationId(conversationId);
        notification.setContent(content.trim());
        notification.setType(type);
        notification.setRead(false);
        notification.setCreatedAt(LocalDateTime.now());

        return notificationRepository.save(notification);
    }

    public List<Notification> getUserNotifications(Long recipientUserId) {
        if (recipientUserId == null) {
            throw new IllegalArgumentException(
                    "Recipient user ID cannot be null"
            );
        }

        return notificationRepository
                .findByRecipientUserIdOrderByCreatedAtDesc(recipientUserId);
    }

    public Notification markAsRead(
            Long notificationId,
            Long recipientUserId) {

        if (notificationId == null) {
            throw new IllegalArgumentException(
                    "Notification ID cannot be null"
            );
        }

        if (recipientUserId == null) {
            throw new IllegalArgumentException(
                    "Recipient user ID cannot be null"
            );
        }

        Notification notification = notificationRepository
                .findById(notificationId)
                .orElseThrow(() -> new IllegalArgumentException(
                        "Notification not found"
                ));

        if (!recipientUserId.equals(notification.getRecipientUserId())) {
            throw new IllegalStateException(
                    "You are not allowed to access this notification"
            );
        }

        notification.markAsRead();
        return notificationRepository.save(notification);
    }
}
