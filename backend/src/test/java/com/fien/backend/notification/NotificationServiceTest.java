package com.fien.backend.notification;

import java.util.List;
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
                "You received a new message",
                NotificationType.NEW_MESSAGE
        );

        assertEquals(10L, notification.getRecipientUserId());
        assertEquals("You received a new message", notification.getContent());
assertEquals(NotificationType.NEW_MESSAGE, notification.getType());        assertFalse(notification.isRead());
        assertNotNull(notification.getCreatedAt());

        verify(notificationRepository).save(notification);
    }

    @Test
    void shouldRejectNullRecipient() {

        assertThrows(IllegalArgumentException.class,
                () -> service.createNotification(
                        null,
                        "New notification",
                        NotificationType.GENERAL
                ));

        verify(notificationRepository, never()).save(any(Notification.class));
    }

    @Test
    void shouldRejectEmptyContent() {

        assertThrows(IllegalArgumentException.class,
                () -> service.createNotification(
                        10L,
                        " ",
                        NotificationType.GENERAL
                ));
    }

    @Test
    void shouldRejectNullType() {

        assertThrows(IllegalArgumentException.class,
                () -> service.createNotification(
                        10L,
                        "New notification",
                        null
                ));
    }

    @Test
    void shouldMarkNotificationAsRead() {

        Notification notification = new Notification();
        notification.setId(1L);
        notification.setRecipientUserId(10L);
        notification.setRead(false);

        when(notificationRepository.findById(1L))
                .thenReturn(Optional.of(notification));

        Notification result = service.markAsRead(1L, 10L);

        assertTrue(result.isRead());

        verify(notificationRepository).findById(1L);
        verify(notificationRepository).save(notification);
    }

    @Test
    void shouldRejectNullNotificationIdWhenMarkingAsRead() {

        assertThrows(IllegalArgumentException.class,
                () -> service.markAsRead(null, 10L));

        verify(notificationRepository, never()).findById(any());
        verify(notificationRepository, never()).save(any(Notification.class));
    }

    @Test
    void shouldRejectNullRecipientWhenMarkingAsRead() {

        assertThrows(IllegalArgumentException.class,
                () -> service.markAsRead(1L, null));

        verify(notificationRepository, never()).findById(any());
        verify(notificationRepository, never()).save(any(Notification.class));
    }

    @Test
    void shouldRejectNotificationThatDoesNotExist() {

        when(notificationRepository.findById(99L))
                .thenReturn(Optional.empty());

        assertThrows(IllegalArgumentException.class,
                () -> service.markAsRead(99L, 10L));

        verify(notificationRepository).findById(99L);
        verify(notificationRepository, never()).save(any(Notification.class));
    }

    @Test
    void shouldRejectUserWhoDoesNotOwnNotification() {

        Notification notification = new Notification();
        notification.setId(1L);
        notification.setRecipientUserId(20L);
        notification.setRead(false);

        when(notificationRepository.findById(1L))
                .thenReturn(Optional.of(notification));

        assertThrows(IllegalStateException.class,
                () -> service.markAsRead(1L, 10L));

        assertFalse(notification.isRead());

        verify(notificationRepository).findById(1L);
        verify(notificationRepository, never()).save(any(Notification.class));
    }
@Test
void shouldGetUserNotificationsSuccessfully() {

    Notification notification = new Notification();
    notification.setId(1L);
    notification.setRecipientUserId(10L);
    notification.setContent("You received a new message");
    notification.setType(NotificationType.NEW_MESSAGE);
    notification.setRead(false);

    when(notificationRepository
            .findByRecipientUserIdOrderByCreatedAtDesc(10L))
            .thenReturn(List.of(notification));

    List<Notification> result = service.getUserNotifications(10L);

    assertEquals(1, result.size());
    assertEquals(1L, result.get(0).getId());
    assertEquals(10L, result.get(0).getRecipientUserId());

    verify(notificationRepository)
            .findByRecipientUserIdOrderByCreatedAtDesc(10L);
}

@Test
void shouldRejectNullUserIdWhenGettingNotifications() {

    assertThrows(
            IllegalArgumentException.class,
            () -> service.getUserNotifications(null)
    );

    verify(notificationRepository, never())
            .findByRecipientUserIdOrderByCreatedAtDesc(any());
}

    @Test
    void shouldCreateNotificationLinkedToPostAndMatch() {

        Notification notification = service.createNotification(
                10L,
                20L,
                30L,
                "A possible match was found",
                NotificationType.AI_MATCH
        );

        assertEquals(10L, notification.getRecipientUserId());
        assertEquals(20L, notification.getPostId());
        assertEquals(30L, notification.getMatchId());
        assertEquals("A possible match was found", notification.getContent());
        assertEquals(NotificationType.AI_MATCH, notification.getType());
        assertFalse(notification.isRead());
        assertNotNull(notification.getCreatedAt());

        verify(notificationRepository).save(notification);
    }
}
