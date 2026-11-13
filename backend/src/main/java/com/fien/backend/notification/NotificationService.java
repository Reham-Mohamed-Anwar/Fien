package com.fien.backend.notification;

import java.time.LocalDateTime;

import org.springframework.stereotype.Service;

@Service
public class NotificationService {

    public Notification createNotification(
            Long recipientUserId,
            String title,
            String message,
            NotificationType type) {

        if (recipientUserId == null) {
            throw new IllegalArgumentException(
                    "Recipient user ID cannot be null");
        }

        if (title == null || title.trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Notification title cannot be empty");
        }

        if (message == null || message.trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Notification message cannot be empty");
        }

        if (type == null) {
            throw new IllegalArgumentException(
                    "Notification type cannot be null");
        }

        Notification notification = new Notification();

        notification.setRecipientUserId(recipientUserId);
        notification.setTitle(title.trim());
        notification.setMessage(message.trim());
        notification.setType(type);
        notification.setRead(false);
        notification.setCreatedAt(LocalDateTime.now());

        return notification;
    }
public void markAsRead(Notification notification) {

    if (notification == null) {
        throw new IllegalArgumentException(
            "Notification cannot be null");
    }

    notification.markAsRead();
}
}