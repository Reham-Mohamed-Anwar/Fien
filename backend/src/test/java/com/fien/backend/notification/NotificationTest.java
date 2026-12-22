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
@Test
void shouldRemainReadWhenMarkAsReadIsCalledMultipleTimes() {

    Notification notification = new Notification();

    notification.setRead(false);

    notification.markAsRead();
    notification.markAsRead();
    notification.markAsRead();

    assertTrue(notification.isRead());
}

@Test
void shouldStoreAndRetrieveNotificationData() {

    Notification notification = new Notification();

    notification.setId(1L);
    notification.setRecipientUserId(10L);
    notification.setPostId(25L);
    notification.setContent("New AI match found");
    notification.setType(NotificationType.AI_MATCH);
    notification.setRead(false);

    assertEquals(1L, notification.getId());
    assertEquals(10L, notification.getRecipientUserId());
    assertEquals(25L, notification.getPostId());
    assertEquals("New AI match found", notification.getContent());
    assertEquals(NotificationType.AI_MATCH, notification.getType());
    assertFalse(notification.isRead());
}
}