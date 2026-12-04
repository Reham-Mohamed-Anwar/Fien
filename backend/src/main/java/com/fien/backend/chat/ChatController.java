package com.fien.backend.chat;

import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/chat")
public class ChatController {

    private final ConversationService conversationService;
    private final MessageService messageService;

    public ChatController(
            ConversationService conversationService,
            MessageService messageService) {
        this.conversationService = conversationService;
        this.messageService = messageService;
    }

    @PostMapping("/conversations")
    public Conversation createConversation(
            @RequestBody CreateConversationRequest request) {

        return conversationService.createConversation(
                request.getUserOneId(),
                request.getUserTwoId()
        );
    }

    @PostMapping("/messages")
    public Message sendMessage(
            @RequestBody SendMessageRequest request) {

        return messageService.createMessage(
                request.getConversationId(),
                request.getSenderId(),
                request.getContent()
        );
    }
@GetMapping("/conversations/{conversationId}/messages")
public java.util.List<Message> getConversationMessages(
        @PathVariable Long conversationId,
        @RequestParam Long userId) {

    return messageService.getConversationMessages(
            conversationId,
            userId
    );
}
@ExceptionHandler(ForbiddenException.class)
public org.springframework.http.ResponseEntity<String> handleForbidden(
        ForbiddenException exception) {

    return org.springframework.http.ResponseEntity
            .status(org.springframework.http.HttpStatus.FORBIDDEN)
            .body(exception.getMessage());
}
@ExceptionHandler(IllegalArgumentException.class)
public org.springframework.http.ResponseEntity<String> handleBadRequest(
        IllegalArgumentException exception) {

    return org.springframework.http.ResponseEntity
            .status(org.springframework.http.HttpStatus.BAD_REQUEST)
            .body(exception.getMessage());
}
@PostMapping("/conversations/{conversationId}/last-seen")
public org.springframework.http.ResponseEntity<Void> updateLastSeen(
        @PathVariable Long conversationId,
        @RequestParam Long userId) {

    conversationService.updateLastSeen(conversationId, userId);

    return org.springframework.http.ResponseEntity.ok().build();
}
@GetMapping("/conversations/{conversationId}/unread-count")
public long getUnreadMessagesCount(
        @PathVariable Long conversationId,
        @RequestParam Long userId) {

    return messageService.getUnreadMessagesCount(
            conversationId,
            userId
    );
}
@GetMapping("/conversations")
public java.util.List<ConversationSummaryDTO> getMyConversations(
        @RequestParam Long userId) {

    return conversationService.getMyConversations(userId);
}

@PutMapping("/messages/{messageId}")
public Message editMessage(
        @PathVariable Long messageId,
        @RequestParam Long senderId,
        @RequestBody EditMessageRequest request) {

    return messageService.editMessage(
            messageId,
            senderId,
            request.getContent()
    );
}

@DeleteMapping("/messages/{messageId}")
public org.springframework.http.ResponseEntity<Void> deleteMessage(
        @PathVariable Long messageId,
        @RequestParam Long senderId) {

    messageService.deleteMessage(messageId, senderId);

    return org.springframework.http.ResponseEntity.noContent().build();
}

// Hide a conversation
@PostMapping("/conversations/{conversationId}/hide")
public org.springframework.http.ResponseEntity<Void> hideConversation(
        @PathVariable Long conversationId,
        @RequestParam Long userId) {

    conversationService.hideConversation(conversationId, userId);

    return org.springframework.http.ResponseEntity.noContent().build();
}

// Unhide a conversation
@PostMapping("/conversations/{conversationId}/unhide")
public org.springframework.http.ResponseEntity<Void> unhideConversation(
        @PathVariable Long conversationId,
        @RequestParam Long userId) {

    conversationService.unhideConversation(conversationId, userId);

    return org.springframework.http.ResponseEntity.noContent().build();
}

// Delete a conversation for one user
@DeleteMapping("/conversations/{conversationId}")
public org.springframework.http.ResponseEntity<Void> deleteConversation(
        @PathVariable Long conversationId,
        @RequestParam Long userId) {

    conversationService.deleteConversation(conversationId, userId);

    return org.springframework.http.ResponseEntity.noContent().build();
}

// Get hidden conversations
@GetMapping("/hidden-conversations")
public java.util.List<ConversationSummaryDTO> getHiddenConversations(
        @RequestParam Long userId) {

    return conversationService.getHiddenConversations(userId);
}

}