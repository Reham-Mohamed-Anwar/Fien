package com.fien.backend.matching;

import com.fien.backend.notification.NotificationService;
import com.fien.backend.notification.NotificationType;
import com.fien.backend.post.Post;
import com.fien.backend.post.PostRepository;
import com.fien.backend.post.PostStatus;
import com.fien.backend.post.PostType;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
public class PostMatchingWorkflowService {

    private final PostRepository postRepository;
    private final AIMatchRepository aiMatchRepository;
    private final MatchingService matchingService;
    private final NotificationService notificationService;

    public PostMatchingWorkflowService(
            PostRepository postRepository,
            AIMatchRepository aiMatchRepository,
            MatchingService matchingService,
            NotificationService notificationService) {

        this.postRepository = postRepository;
        this.aiMatchRepository = aiMatchRepository;
        this.matchingService = matchingService;
        this.notificationService = notificationService;
    }

    @Transactional
    public void processNewPost(Post newPost) {

        if (newPost == null || newPost.getPostId() == null) {
            throw new IllegalArgumentException(
                    "New post must be saved before matching"
            );
        }

        PostType oppositeType =
                newPost.getType() == PostType.LOST
                        ? PostType.FOUND
                        : PostType.LOST;

        List<Post> candidates =
                postRepository
                        .findAllByTypeAndStatusInAndPostIdNotOrderByCreatedAtDesc(
                                oppositeType,
                                List.of(
                                        PostStatus.PUBLISHED,
                                        PostStatus.PENDING
                                ),
                                newPost.getPostId()
                        );

        for (Post candidate : candidates) {

            if (candidate.getOwner().getUserId()
                    .equals(newPost.getOwner().getUserId())) {
                continue;
            }

            Post lostPost = newPost.getType() == PostType.LOST
                    ? newPost
                    : candidate;

            Post foundPost = newPost.getType() == PostType.FOUND
                    ? newPost
                    : candidate;

            Optional<AIMatch> existingMatch =
                    aiMatchRepository.findByLostPostIdAndFoundPostId(
                            lostPost.getPostId(),
                            foundPost.getPostId()
                    );

            if (existingMatch.isPresent()) {
                continue;
            }

            double score = matchingService.calculateMatchScore(
                    lostPost.getCategory().getCategoryName(),
                    foundPost.getCategory().getCategoryName(),
                    lostPost.getTitle(),
                    foundPost.getTitle(),
                    lostPost.getDescription(),
                    foundPost.getDescription(),
                    buildLocationText(lostPost),
                    buildLocationText(foundPost),
                    lostPost.getPostDate(),
                    foundPost.getPostDate()
            );

            Optional<AIMatch> savedMatch =
                    matchingService.saveMatchIfQualified(
                            lostPost.getPostId(),
                            foundPost.getPostId(),
                            score
                    );

            if (savedMatch.isEmpty()) {
                continue;
            }

            AIMatch match = savedMatch.get();

            String message =
                    "A possible match was found for your post: "
                    + lostPost.getTitle()
                    + " / "
                    + foundPost.getTitle();

            // Each owner is pointed to the other user's matching post.
            notificationService.createNotification(
                    lostPost.getOwner().getUserId(),
                    foundPost.getPostId(),
                    match.getId(),
                    message,
                    NotificationType.AI_MATCH
            );

            notificationService.createNotification(
                    foundPost.getOwner().getUserId(),
                    lostPost.getPostId(),
                    match.getId(),
                    message,
                    NotificationType.AI_MATCH
            );

            match.setStatus(MatchStatus.NOTIFIED);
            aiMatchRepository.save(match);
        }

        // Every post, sensitive or not, is published without an approval step.
        newPost.setStatus(PostStatus.PUBLISHED);
        postRepository.save(newPost);
    }

    private String buildLocationText(Post post) {
        var location = post.getLocation();

        return String.join(
                " ",
                safe(location.getGovernorate()),
                safe(location.getCity()),
                safe(location.getStreet()),
                safe(location.getLandmark())
        );
    }

    private String safe(String value) {
        return value == null ? "" : value;
    }
}
