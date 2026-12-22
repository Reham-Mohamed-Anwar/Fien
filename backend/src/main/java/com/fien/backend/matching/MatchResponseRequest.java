package com.fien.backend.matching;

import com.fasterxml.jackson.annotation.JsonCreator;
import com.fasterxml.jackson.annotation.JsonProperty;

public class MatchResponseRequest {

    private AIMatchResponse.ResponseValue response;

    public MatchResponseRequest() {
    }

    @JsonCreator
    public MatchResponseRequest(
            @JsonProperty("response")
            AIMatchResponse.ResponseValue response) {
        this.response = response;
    }

    public AIMatchResponse.ResponseValue getResponse() {
        return response;
    }

    public void setResponse(AIMatchResponse.ResponseValue response) {
        this.response = response;
    }
}