package com.fien.backend.notification;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import org.junit.jupiter.api.Test;

class NotificationServiceTest {

    private final NotificationService service = new NotificationService();

    @Test
    void shouldCreateNotificationSuccessfully() {
        Notification notification = service.createNotification(
                10L,
                "New Message",
                "You received a new message",
                NotificationType.CHAT_MESSAGE
        );

        assertEquals(10L, notification.getRecipientUserId());
        assertEquals("New Message", notification.getTitle());
        assertEquals("You received a new message", notification.getMessage());
        assertEquals(NotificationType.CHAT_MESSAGE, notification.getType());
        assertFalse(notification.isRead());
        assertNotNull(notification.getCreatedAt());
    }

    @Test
    void shouldRejectNullRecipient() {
        assertThrows(IllegalArgumentException.class,
                () -> service.createNotification(
                        null, "Title", "Message",
                        NotificationType.SYSTEM));
    }

    @Test
    void shouldRejectEmptyTitle() {
        assertThrows(IllegalArgumentException.class,
                () -> service.createNotification(
                        10L, " ", "Message",
                        NotificationType.SYSTEM));
    }

    @Test
    void shouldRejectEmptyMessage() {
        assertThrows(IllegalArgumentException.class,
                () -> service.createNotification(
                        10L, "Title", " ",
                        NotificationType.SYSTEM));
    }

    @Test
    void shouldRejectNullType() {
        assertThrows(IllegalArgumentException.class,
                () -> service.createNotification(
                        10L, "Title", "Message", null));
    }
@Test
void shouldMarkNotificationAsRead() {

    Notification notification = new Notification();
    notification.setRead(false);

    service.markAsRead(notification);

    assertTrue(notification.isRead());
}

@Test
void shouldRejectNullNotificationWhenMarkingAsRead() {

    assertThrows(IllegalArgumentException.class,
            () -> service.markAsRead(null));
}
}