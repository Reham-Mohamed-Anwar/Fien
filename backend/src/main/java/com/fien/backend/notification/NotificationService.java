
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

    public Notification createNotification(Long recipientUserId, String title, String message, NotificationType type) {

        if (recipientUserId == null) {
            throw new IllegalArgumentException("Recipient user ID cannot be null");
        }

        if (title == null || title.trim().isEmpty()) {
            throw new IllegalArgumentException("Title cannot be empty");
        }

        if (message == null || message.trim().isEmpty()) {
            throw new IllegalArgumentException("Message cannot be empty");
        }

        if (type == null) {
            throw new IllegalArgumentException("Notification type cannot be null");
        }

        Notification notification = new Notification();

        notification.setRecipientUserId(recipientUserId);
        notification.setTitle(title.trim());
        notification.setMessage(message.trim());
        notification.setType(type);
        notification.setRead(false);
        notification.setCreatedAt(LocalDateTime.now());

        return notificationRepository.save(notification);
    }

    public List<Notification> getUserNotifications(Long recipientUserId) {

        if (recipientUserId == null) {
            throw new IllegalArgumentException("Recipient user ID cannot be null");
        }

        return notificationRepository.findByRecipientUserIdOrderByCreatedAtDesc(recipientUserId);
    }

    public Notification markAsRead(Long notificationId) {

        if (notificationId == null) {
            throw new IllegalArgumentException("Notification ID cannot be null");
        }

        Notification notification = notificationRepository.findById(notificationId)
                .orElseThrow(() -> new IllegalArgumentException("Notification not found"));

        notification.markAsRead();

        return notificationRepository.save(notification);
    }
}
