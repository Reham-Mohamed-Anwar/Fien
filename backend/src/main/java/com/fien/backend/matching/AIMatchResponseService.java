package com.fien.backend.matching;
import com.fien.backend.notification.NotificationService;
import com.fien.backend.notification.NotificationType;
import com.fien.backend.post.Post;
import com.fien.backend.post.PostStatus;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;

import com.fien.backend.post.PostRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AIMatchResponseService {

    private final AIMatchRepository matchRepository;
    private final AIMatchResponseRepository responseRepository;
    private final PostRepository postRepository;
    private final NotificationService notificationService;

    public AIMatchResponseService(
            AIMatchRepository matchRepository,
            AIMatchResponseRepository responseRepository,
            PostRepository postRepository,
            NotificationService notificationService) {

        this.matchRepository = matchRepository;
        this.responseRepository = responseRepository;
        this.postRepository = postRepository;
        this.notificationService = notificationService;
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

        // Locked in a fixed order, so two matches sharing a post cannot
        // change it at the same time.
        List<Post> posts = Stream.of(
                        match.getLostPostId(),
                        match.getFoundPostId())
                .sorted()
                .map(postRepository::findByIdForUpdate)
                .flatMap(Optional::stream)
                .toList();

        if (posts.stream().anyMatch(
                post -> post.getStatus() == PostStatus.COMPLETED)) {
            throw new IllegalStateException(
                    "One of the posts is already completed"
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
            posts.forEach(post -> post.setStatus(PostStatus.MATCHED));

            // The other owner confirmed earlier and is waiting for the result.
            posts.stream()
                    .filter(post -> !post.getOwner().getUserId().equals(userId))
                    .forEach(post -> notificationService.createNotification(
                            post.getOwner().getUserId(),
                            post.getPostId(),
                            matchId,
                            "Both of you confirmed the match for "
                                    + post.getTitle()
                                    + ". You can now arrange the handover.",
                            NotificationType.GENERAL
                    ));
        } else {
            match.setStatus(MatchStatus.NOTIFIED);
        }

        return matchRepository.save(match);
    }
}