package com.fien.backend.notification;

import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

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
        notification.setTitle("New Message");
        notification.setMessage("You received a new message");
        notification.setType(NotificationType.CHAT_MESSAGE);

        when(notificationService.createNotification(
                10L,
                "New Message",
                "You received a new message",
                NotificationType.CHAT_MESSAGE
        )).thenReturn(notification);

        mockMvc.perform(post("/api/notifications")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {
                        "recipientUserId": 10,
                        "title": "New Message",
                        "message": "You received a new message",
                        "type": "CHAT_MESSAGE"
                    }
                    """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.recipientUserId").value(10))
                .andExpect(jsonPath("$.title").value("New Message"))
                .andExpect(jsonPath("$.type").value("CHAT_MESSAGE"));

        verify(notificationService).createNotification(
                10L,
                "New Message",
                "You received a new message",
                NotificationType.CHAT_MESSAGE
        );
    }
}