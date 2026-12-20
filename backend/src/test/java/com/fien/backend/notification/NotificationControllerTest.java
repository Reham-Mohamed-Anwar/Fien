
package com.fien.backend.notification;

import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.RequestPostProcessor;

import java.util.List;
import java.util.Optional;

import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import static org.springframework.test.web.servlet.setup.MockMvcBuilders.*;

class NotificationControllerTest {

    private final NotificationService notificationService =
            mock(NotificationService.class);

    private final UserRepository userRepository =
            mock(UserRepository.class);

    private final NormalUser user = mock(NormalUser.class);

    private final MockMvc mockMvc = standaloneSetup(
            new NotificationController(notificationService, userRepository)
    ).build();

    private final RequestPostProcessor authenticatedUser = request -> {
        request.setUserPrincipal(
                new UsernamePasswordAuthenticationToken(
                        "user@example.com",
                        "password",
                        List.of()
                )
        );
        return request;
    };

    @BeforeEach
    void setUp() {
        when(userRepository.findByEmail("user@example.com"))
                .thenReturn(Optional.of(user));

        when(user.getUserId()).thenReturn(10L);
    }

    @Test
    void shouldRejectNotificationCreationThroughApi() throws Exception {

        mockMvc.perform(post("/api/notifications")
                .with(authenticatedUser)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {
                        "recipientUserId": 10,
                        "content": "You received a new message",
                        "type": "NEW_MESSAGE"
                    }
                    """))
                .andExpect(status().isForbidden());

        verify(notificationService, never())
                .createNotification(anyLong(), anyString(), any());
    }

    @Test
    void shouldGetAuthenticatedUserNotifications() throws Exception {

        Notification notification = new Notification();
        notification.setId(1L);
        notification.setRecipientUserId(10L);
        notification.setContent("You received a new message");
        notification.setType(NotificationType.NEW_MESSAGE);
        notification.setRead(false);

        when(notificationService.getUserNotifications(10L))
                .thenReturn(List.of(notification));

        mockMvc.perform(get("/api/notifications/10")
                .with(authenticatedUser))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].id").value(1))
                .andExpect(jsonPath("$[0].recipientUserId").value(10))
                .andExpect(jsonPath("$[0].read").value(false));

        verify(notificationService).getUserNotifications(10L);
    }

    @Test
    void shouldMarkAuthenticatedUserNotificationAsRead() throws Exception {

        Notification notification = new Notification();
        notification.setId(1L);
        notification.setRecipientUserId(10L);
        notification.setRead(true);

        when(notificationService.markAsRead(1L, 10L))
                .thenReturn(notification);

        mockMvc.perform(patch("/api/notifications/1/read")
                .param("userId", "10")
                .with(authenticatedUser))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(1))
                .andExpect(jsonPath("$.read").value(true));

        verify(notificationService).markAsRead(1L, 10L);
    }

    @Test
    void shouldRejectAccessToAnotherUsersNotifications() throws Exception {

        mockMvc.perform(get("/api/notifications/20")
                .with(authenticatedUser))
                .andExpect(status().isForbidden());

        verify(notificationService, never())
                .getUserNotifications(anyLong());
    }

    @Test
    void shouldRejectMarkingAnotherUsersNotificationAsRead() throws Exception {

        mockMvc.perform(patch("/api/notifications/1/read")
                .param("userId", "20")
                .with(authenticatedUser))
                .andExpect(status().isForbidden());

        verify(notificationService, never())
                .markAsRead(anyLong(), anyLong());
    }

    @Test
    void shouldRejectUnauthenticatedNotificationRequest() throws Exception {

        mockMvc.perform(get("/api/notifications/10"))
                .andExpect(status().isUnauthorized());

        verify(notificationService, never())
                .getUserNotifications(anyLong());
    }
}

