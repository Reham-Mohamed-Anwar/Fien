package com.fien.backend.chat;

import java.time.LocalDateTime;

import org.springframework.stereotype.Service;

@Service
public class MessageService {

    public Message createMessage(
            Long conversationId,
            Long senderId,
            String content) {

        if (conversationId == null) {
            throw new IllegalArgumentException(
                "Conversation ID cannot be null");
        }

        if (senderId == null) {
            throw new IllegalArgumentException(
                "Sender ID cannot be null");
        }

        if (content == null || content.trim().isEmpty()) {
            throw new IllegalArgumentException(
                "Message content cannot be empty");
        }

        Message message = new Message();

        message.setConversationId(conversationId);
        message.setSenderId(senderId);
        message.setContent(content.trim());
        message.setSentAt(LocalDateTime.now());
        message.setRead(false);

        return message;
    }
}