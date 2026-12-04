package com.fien.backend.notification;

import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import java.util.List;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;

class NotificationControllerTest {

    private final NotificationService notificationService =
            mock(NotificationService.class);

    private final MockMvc mockMvc = MockMvcBuilders
            .standaloneSetup(new NotificationController(notificationService))
            .build();

    @Test
    void shouldCreateNotificationThroughApi() throws Exception {

        Notification notification = new Notification();
        notification.setRecipientUserId(10L);
        notification.setContent("You received a new message");
        notification.setType(NotificationType.NEW_MESSAGE);

        when(notificationService.createNotification(
                10L,
                "You received a new message",
                NotificationType.NEW_MESSAGE
        )).thenReturn(notification);

        mockMvc.perform(post("/api/notifications")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {
                        "recipientUserId": 10,
                        "content": "You received a new message",
                        "type": "NEW_MESSAGE"
                    }
                    """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.recipientUserId").value(10))
                .andExpect(jsonPath("$.content").value("You received a new message"))
                .andExpect(jsonPath("$.type").value("NEW_MESSAGE"));

        verify(notificationService).createNotification(
                10L,
                "You received a new message",
                NotificationType.NEW_MESSAGE
        );
    }
@Test
void shouldGetUserNotificationsThroughApi() throws Exception {

    Notification notification = new Notification();
    notification.setId(1L);
    notification.setRecipientUserId(10L);
    notification.setContent("You received a new message");
    notification.setType(NotificationType.NEW_MESSAGE);
    notification.setRead(false);

    when(notificationService.getUserNotifications(10L))
            .thenReturn(List.of(notification));

    mockMvc.perform(get("/api/notifications/10"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[0].id").value(1))
            .andExpect(jsonPath("$[0].recipientUserId").value(10))
            .andExpect(jsonPath("$[0].content")
                    .value("You received a new message"))
            .andExpect(jsonPath("$[0].type").value("NEW_MESSAGE"))
            .andExpect(jsonPath("$[0].read").value(false));

    verify(notificationService).getUserNotifications(10L);
}
@Test
void shouldMarkNotificationAsReadThroughApi() throws Exception {

    Notification notification = new Notification();
    notification.setId(1L);
    notification.setRecipientUserId(10L);
    notification.setContent("You received a new message");
    notification.setType(NotificationType.NEW_MESSAGE);
    notification.setRead(true);

    when(notificationService.markAsRead(1L, 10L))
            .thenReturn(notification);

    mockMvc.perform(
            org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                    .patch("/api/notifications/1/read")
                    .param("userId", "10")
    )
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.id").value(1))
            .andExpect(jsonPath("$.recipientUserId").value(10))
            .andExpect(jsonPath("$.read").value(true));

    verify(notificationService).markAsRead(1L, 10L);
}
@Test
void shouldReturnNotFoundWhenNotificationDoesNotExist() throws Exception {

    when(notificationService.markAsRead(99L, 10L))
            .thenThrow(new IllegalArgumentException("Notification not found"));

    mockMvc.perform(
            org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                    .patch("/api/notifications/99/read")
                    .param("userId", "10")
    )
            .andExpect(status().isNotFound());

    verify(notificationService).markAsRead(99L, 10L);
}

@Test
void shouldReturnForbiddenWhenUserDoesNotOwnNotification() throws Exception {

    when(notificationService.markAsRead(1L, 10L))
            .thenThrow(new IllegalStateException(
                    "You are not allowed to access this notification"
            ));

    mockMvc.perform(
            org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                    .patch("/api/notifications/1/read")
                    .param("userId", "10")
    )
            .andExpect(status().isForbidden());

    verify(notificationService).markAsRead(1L, 10L);
}
@Test
void shouldReturnBadRequestWhenCreatingNotificationFails() throws Exception {

    when(notificationService.createNotification(
            10L,
            "New notification",
            NotificationType.GENERAL
    )).thenThrow(new IllegalArgumentException("Content cannot be empty"));

    mockMvc.perform(post("/api/notifications")
            .contentType(MediaType.APPLICATION_JSON)
            .content("""
                {
                    "recipientUserId": 10,
                    "content": "New notification",
                    "type": "GENERAL"
                }
                """))
            .andExpect(status().isBadRequest());
}

@Test
void shouldReturnBadRequestWhenGettingNotificationsFails() throws Exception {

    when(notificationService.getUserNotifications(10L))
            .thenThrow(new IllegalArgumentException("Invalid user ID"));

    mockMvc.perform(get("/api/notifications/10"))
            .andExpect(status().isBadRequest());
}

@Test
void shouldReturnBadRequestWhenNotificationTypeIsInvalid() throws Exception {

    mockMvc.perform(post("/api/notifications")
            .contentType(MediaType.APPLICATION_JSON)
            .content("""
                {
                    "recipientUserId": 10,
                    "content": "New notification",
                    "type": "INVALID_TYPE"
                }
                """))
            .andExpect(status().isBadRequest());
}
@Test
void shouldRejectBlankNotificationContent() throws Exception {

    mockMvc.perform(post("/api/notifications")
            .contentType(MediaType.APPLICATION_JSON)
            .content("""
                {
                    "recipientUserId": 10,
                    "content": "   ",
                    "type": "GENERAL"
                }
                """))
            .andExpect(status().isBadRequest());

    verifyNoInteractions(notificationService);
}

@Test
void shouldRejectNonPositiveRecipientUserId() throws Exception {

    mockMvc.perform(post("/api/notifications")
            .contentType(MediaType.APPLICATION_JSON)
            .content("""
                {
                    "recipientUserId": -1,
                    "content": "New notification",
                    "type": "GENERAL"
                }
                """))
            .andExpect(status().isBadRequest());

    verifyNoInteractions(notificationService);
}

@Test
void shouldRejectNullNotificationType() throws Exception {

    mockMvc.perform(post("/api/notifications")
            .contentType(MediaType.APPLICATION_JSON)
            .content("""
                {
                    "recipientUserId": 10,
                    "content": "New notification",
                    "type": null
                }
                """))
            .andExpect(status().isBadRequest());

    verifyNoInteractions(notificationService);
}
}