package com.fien.backend.chat;

public class CreateConversationRequest {

    private Long userOneId;
    private Long userTwoId;

    public CreateConversationRequest() {}

    public Long getUserOneId() {
        return userOneId;
    }

    public void setUserOneId(Long userOneId) {
        this.userOneId = userOneId;
    }

    public Long getUserTwoId() {
        return userTwoId;
    }

    public void setUserTwoId(Long userTwoId) {
        this.userTwoId = userTwoId;
    }
}