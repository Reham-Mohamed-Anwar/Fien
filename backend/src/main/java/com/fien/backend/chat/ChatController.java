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
}