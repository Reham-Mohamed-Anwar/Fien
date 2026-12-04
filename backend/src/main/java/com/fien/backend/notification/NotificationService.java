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

    // Create a new notification
    public Notification createNotification(
            Long recipientUserId,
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
        notification.setContent(content.trim());
        notification.setType(type);
        notification.setRead(false);
        notification.setCreatedAt(LocalDateTime.now());

        return notificationRepository.save(notification);
    }

    // Get all notifications for a specific user
    public List<Notification> getUserNotifications(Long recipientUserId) {

        if (recipientUserId == null) {
            throw new IllegalArgumentException(
                    "Recipient user ID cannot be null"
            );
        }

        return notificationRepository
                .findByRecipientUserIdOrderByCreatedAtDesc(recipientUserId);
    }

    // Mark notification as read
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

        // Check notification ownership
        if (!recipientUserId.equals(notification.getRecipientUserId())) {
            throw new IllegalStateException(
                    "You are not allowed to access this notification"
            );
        }

        notification.markAsRead();

        return notificationRepository.save(notification);
    }
}