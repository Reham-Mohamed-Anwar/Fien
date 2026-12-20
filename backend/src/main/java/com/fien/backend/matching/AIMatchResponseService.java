package com.fien.backend.matching;

import com.fien.backend.post.PostRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AIMatchResponseService {

    private final AIMatchRepository matchRepository;
    private final AIMatchResponseRepository responseRepository;
    private final PostRepository postRepository;

    public AIMatchResponseService(
            AIMatchRepository matchRepository,
            AIMatchResponseRepository responseRepository,
            PostRepository postRepository) {

        this.matchRepository = matchRepository;
        this.responseRepository = responseRepository;
        this.postRepository = postRepository;
    }

    @Transactional
    public AIMatch respond(
            Long matchId,
            Long userId,
            AIMatchResponse.ResponseValue response) {

        if (matchId == null || userId == null || response == null) {
            throw new IllegalArgumentException(
                    "Match ID, user ID and response are required"
            );
        }

        AIMatch match = matchRepository.findByIdForUpdate(matchId)
                .orElseThrow(() -> new IllegalArgumentException(
                        "Match not found"
                ));

        boolean ownsLostPost =
                postRepository.findByPostIdAndOwner_UserId(
                        match.getLostPostId(),
                        userId
                ).isPresent();

        boolean ownsFoundPost =
                postRepository.findByPostIdAndOwner_UserId(
                        match.getFoundPostId(),
                        userId
                ).isPresent();

        if (!ownsLostPost && !ownsFoundPost) {
            throw new SecurityException(
                    "You are not allowed to respond to this match"
            );
        }

        var existingResponse =
                responseRepository.findByMatchIdAndUserId(matchId, userId);

        if (existingResponse.isPresent()) {
            if (existingResponse.get().getResponse() == response) {
                return match;
            }

            throw new IllegalStateException(
                    "You have already submitted a different response"
            );
        }

        if (match.getStatus() != MatchStatus.NOTIFIED) {
            throw new IllegalStateException(
                    "This match is no longer accepting responses"
            );
        }

        AIMatchResponse matchResponse = new AIMatchResponse();
        matchResponse.setMatchId(matchId);
        matchResponse.setUserId(userId);
        matchResponse.setResponse(response);

        responseRepository.saveAndFlush(matchResponse);

        long rejectedCount =
                responseRepository.countByMatchIdAndResponse(
                        matchId,
                        AIMatchResponse.ResponseValue.REJECTED
                );

        long confirmedCount =
                responseRepository.countByMatchIdAndResponse(
                        matchId,
                        AIMatchResponse.ResponseValue.CONFIRMED
                );

        if (rejectedCount > 0) {
            match.setStatus(MatchStatus.REJECTED);
        } else if (confirmedCount >= 2) {
            match.setStatus(MatchStatus.CONFIRMED);
        } else {
            match.setStatus(MatchStatus.NOTIFIED);
        }

        return matchRepository.save(match);
    }
}