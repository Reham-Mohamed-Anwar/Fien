
package com.fien.backend.notification;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.any;

import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class NotificationServiceTest {

    private NotificationRepository notificationRepository;
    private NotificationService service;

    @BeforeEach
    void setUp() {
        notificationRepository = mock(NotificationRepository.class);

        when(notificationRepository.save(any(Notification.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        service = new NotificationService(notificationRepository);
    }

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

        verify(notificationRepository).save(notification);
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
        notification.setId(1L);
        notification.setRead(false);

        when(notificationRepository.findById(1L))
                .thenReturn(Optional.of(notification));

        Notification result = service.markAsRead(1L);

        assertTrue(result.isRead());
        verify(notificationRepository).findById(1L);
        verify(notificationRepository).save(notification);
    }

    @Test
    void shouldRejectNullNotificationIdWhenMarkingAsRead() {
        assertThrows(IllegalArgumentException.class,
                () -> service.markAsRead(null));

        verify(notificationRepository, never()).findById(any());
        verify(notificationRepository, never()).save(any(Notification.class));
    }

    @Test
    void shouldRejectNotificationThatDoesNotExist() {
        when(notificationRepository.findById(99L))
                .thenReturn(Optional.empty());

        assertThrows(IllegalArgumentException.class,
                () -> service.markAsRead(99L));

        verify(notificationRepository).findById(99L);
        verify(notificationRepository, never()).save(any(Notification.class));
    }
}
