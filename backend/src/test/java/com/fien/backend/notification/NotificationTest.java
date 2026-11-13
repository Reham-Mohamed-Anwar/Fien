package com.fien.backend.notification;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class NotificationTest {

    @Test
    void shouldMarkNotificationAsRead() {

        Notification notification = new Notification();

        notification.setRead(false);

        notification.markAsRead();

        assertTrue(notification.isRead());
    }

    @Test
    void shouldRemainUnreadBeforeReading() {

        Notification notification = new Notification();

        notification.setRead(false);

        assertFalse(notification.isRead());
    }
}