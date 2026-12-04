
package com.fien.backend.notification;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@RestController
@RequestMapping("/api/notifications")
public class NotificationController {

    private final NotificationService notificationService;

    public NotificationController(NotificationService notificationService) {
        this.notificationService = notificationService;
    }

    @PostMapping
    public Notification createNotification(
            @Valid @RequestBody CreateNotificationRequest request) {

        try {
            return notificationService.createNotification(
                    request.getRecipientUserId(),
                    request.getContent(),
                    request.getType()
            );

        } catch (IllegalArgumentException e) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    e.getMessage()
            );
        }
    }

    @GetMapping("/{userId}")
    public List<Notification> getUserNotifications(
            @PathVariable Long userId) {

        try {
            return notificationService.getUserNotifications(userId);

        } catch (IllegalArgumentException e) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    e.getMessage()
            );
        }
    }

    @PatchMapping("/{notificationId}/read")
    public Notification markAsRead(
            @PathVariable Long notificationId,
            @RequestParam Long userId) {

        try {
            return notificationService.markAsRead(
                    notificationId,
                    userId
            );

        } catch (IllegalArgumentException e) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    e.getMessage()
            );

        } catch (IllegalStateException e) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    e.getMessage()
            );
        }
    }
}
