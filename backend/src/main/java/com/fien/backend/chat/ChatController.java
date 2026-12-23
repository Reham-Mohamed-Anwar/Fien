
package com.fien.backend.chat;

import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/chat")
public class ChatController {

    private final ConversationService conversationService;
    private final MessageService messageService;
    private final UserRepository userRepository;

    public ChatController(
            ConversationService conversationService,
            MessageService messageService,
            UserRepository userRepository) {
        this.conversationService = conversationService;
        this.messageService = messageService;
        this.userRepository = userRepository;
    }

    // Resolve the authenticated user from the database
    private Long getCurrentUserId(Authentication authentication) {
        if (authentication == null || !authentication.isAuthenticated()) {
            throw new ForbiddenException("Authentication is required");
        }

        NormalUser user = userRepository.findByPrincipal(
                authentication.getName()
        ).orElseThrow(() ->
                new ForbiddenException("Authenticated user not found"));

        return user.getUserId();
    }

    // Open or create a conversation from another user's public profile
    @PostMapping("/conversations/with/{targetUserId}")
    public ResponseEntity<Conversation> openConversationWithUser(
            @PathVariable Long targetUserId,
            Authentication authentication) {

        Conversation conversation =
                conversationService.openConversationWithUser(
                        authentication.getName(),
                        targetUserId
                );

        return ResponseEntity.ok(conversation);
    }

    // Legacy endpoint: authenticated user must be one of the two users
    @PostMapping("/conversations")
    public Conversation createConversation(
            @RequestBody CreateConversationRequest request,
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        Long targetUserId;

        if (currentUserId.equals(request.getUserOneId())) {
            targetUserId = request.getUserTwoId();
        } else if (currentUserId.equals(request.getUserTwoId())) {
            targetUserId = request.getUserOneId();
        } else {
            throw new ForbiddenException(
                    "You can only create a conversation as yourself");
        }

        return conversationService.createConversation(
                currentUserId,
                targetUserId
        );
    }

    // Send a message as the authenticated user
    @PostMapping("/messages")
    public Message sendMessage(
            @RequestBody SendMessageRequest request,
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        return messageService.createMessage(
                request.getConversationId(),
                currentUserId,
                request.getContent()
        );
    }

    // Get messages for the authenticated user
    @GetMapping("/conversations/{conversationId}/messages")
    public List<Message> getConversationMessages(
            @PathVariable Long conversationId,
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        return messageService.getConversationMessages(
                conversationId,
                currentUserId
        );
    }

    // Update last seen for the authenticated user
    @PostMapping("/conversations/{conversationId}/last-seen")
    public ResponseEntity<Void> updateLastSeen(
            @PathVariable Long conversationId,
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        conversationService.updateLastSeen(
                conversationId,
                currentUserId
        );

        return ResponseEntity.ok().build();
    }

    // Get unread messages count
    @GetMapping("/conversations/{conversationId}/unread-count")
    public long getUnreadMessagesCount(
            @PathVariable Long conversationId,
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        return messageService.getUnreadMessagesCount(
                conversationId,
                currentUserId
        );
    }

    // Get authenticated user's conversations
    @GetMapping("/conversations")
    public List<ConversationSummaryDTO> getMyConversations(
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        return conversationService.getMyConversations(currentUserId);
    }

    // Get one conversation; only its participants may see it
    @GetMapping("/conversations/{conversationId}")
    public ConversationSummaryDTO getConversation(
            @PathVariable Long conversationId,
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        return conversationService.getConversation(
                conversationId,
                currentUserId
        );
    }

    // Edit only the authenticated user's own message
    @PutMapping("/messages/{messageId}")
    public Message editMessage(
            @PathVariable Long messageId,
            @RequestBody EditMessageRequest request,
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        return messageService.editMessage(
                messageId,
                currentUserId,
                request.getContent()
        );
    }

    // Delete only the authenticated user's own message
    @DeleteMapping("/messages/{messageId}")
    public ResponseEntity<Void> deleteMessage(
            @PathVariable Long messageId,
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        messageService.deleteMessage(messageId, currentUserId);

        return ResponseEntity.noContent().build();
    }

    // Hide a conversation for the authenticated user
    @PostMapping("/conversations/{conversationId}/hide")
    public ResponseEntity<Void> hideConversation(
            @PathVariable Long conversationId,
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        conversationService.hideConversation(
                conversationId,
                currentUserId
        );

        return ResponseEntity.noContent().build();
    }

    // Unhide a conversation for the authenticated user
    @PostMapping("/conversations/{conversationId}/unhide")
    public ResponseEntity<Void> unhideConversation(
            @PathVariable Long conversationId,
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        conversationService.unhideConversation(
                conversationId,
                currentUserId
        );

        return ResponseEntity.noContent().build();
    }

    // Delete a conversation for the authenticated user
    @DeleteMapping("/conversations/{conversationId}")
    public ResponseEntity<Void> deleteConversation(
            @PathVariable Long conversationId,
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        conversationService.deleteConversation(
                conversationId,
                currentUserId
        );

        return ResponseEntity.noContent().build();
    }

    // Get hidden conversations for the authenticated user
    @GetMapping("/hidden-conversations")
    public List<ConversationSummaryDTO> getHiddenConversations(
            Authentication authentication) {

        Long currentUserId = getCurrentUserId(authentication);

        return conversationService.getHiddenConversations(currentUserId);
    }

    @ExceptionHandler(ForbiddenException.class)
    public ResponseEntity<String> handleForbidden(
            ForbiddenException exception) {

        return ResponseEntity
                .status(HttpStatus.FORBIDDEN)
                .body(exception.getMessage());
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<String> handleBadRequest(
            IllegalArgumentException exception) {

        return ResponseEntity
                .badRequest()
                .body(exception.getMessage());
    }
}
