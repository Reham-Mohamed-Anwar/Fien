package com.fien.backend.chat;

import org.springframework.stereotype.Service;

@Service
public class ConversationService {

    public Conversation createConversation(Long userOneId, Long userTwoId) {

        if (userOneId == null || userTwoId == null) {
            throw new IllegalArgumentException("User IDs cannot be null");
        }

        if (userOneId.equals(userTwoId)) {
            throw new IllegalArgumentException(
                "A user cannot create a conversation with themselves"
            );
        }

        Conversation conversation = new Conversation();

        conversation.setUserOneId(userOneId);
        conversation.setUserTwoId(userTwoId);

        return conversation;
    }
}