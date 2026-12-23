package com.fien.backend.post;

import com.fien.backend.admin.ReportRepository;
import com.fien.backend.handover.HandoverStatus;
import com.fien.backend.handover.HandoverTransaction;
import com.fien.backend.handover.HandoverTransactionRepository;
import com.fien.backend.like.LikeRepository;
import com.fien.backend.matching.AIMatch;
import com.fien.backend.matching.AIMatchRepository;
import com.fien.backend.matching.AIMatchResponseRepository;
import com.fien.backend.matching.MatchStatus;
import com.fien.backend.notification.NotificationService;
import com.fien.backend.notification.NotificationType;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.stream.Stream;

/** Deletes a post together with everything that only exists because of it. */
@Service
public class PostDeletionService {

    private final PostRepository postRepository;
    private final AIMatchRepository matchRepository;
    private final AIMatchResponseRepository responseRepository;
    private final HandoverTransactionRepository transactionRepository;
    private final LikeRepository likeRepository;
    private final ReportRepository reportRepository;
    private final NotificationService notificationService;

    public PostDeletionService(
            PostRepository postRepository,
            AIMatchRepository matchRepository,
            AIMatchResponseRepository responseRepository,
            HandoverTransactionRepository transactionRepository,
            LikeRepository likeRepository,
            ReportRepository reportRepository,
            NotificationService notificationService) {

        this.postRepository = postRepository;
        this.matchRepository = matchRepository;
        this.responseRepository = responseRepository;
        this.transactionRepository = transactionRepository;
        this.likeRepository = likeRepository;
        this.reportRepository = reportRepository;
        this.notificationService = notificationService;
    }

    @Transactional
    public void deletePost(Long postId, String principal) {

        // Same lock order as the handover: matches, then the lowest post id.
        Stream.concat(
                        Stream.of(postId),
                        matchRepository.findAllOfPostForUpdate(postId).stream()
                                .map(match -> otherPostId(match, postId)))
                .distinct()
                .sorted()
                .forEach(postRepository::findByIdForUpdate);

        Post post = postRepository.findById(postId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Post is no longer available"
                ));

        if (!post.getOwner().getUserId().toString().equals(principal)) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "You can only delete your own posts"
            );
        }

        // It is also the other user's record of the returned item.
        if (post.getStatus() == PostStatus.COMPLETED) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "A completed post cannot be deleted"
            );
        }

        List<HandoverTransaction> handovers = transactionRepository
                .findAllByLostPostIdOrFoundPostId(postId, postId);

        if (handovers.stream().anyMatch(handover ->
                handover.getStatus() == HandoverStatus.PENDING)) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "This post has a handover waiting for an answer. "
                            + "Finish it before deleting the post."
            );
        }

        List<AIMatch> matches = matchRepository
                .findAllByLostPostIdOrFoundPostId(postId, postId);

        matches.stream()
                .filter(match -> match.getStatus() == MatchStatus.CONFIRMED)
                .forEach(match -> releaseOtherPost(match, post));

        // A report outlives the post and then points to its owner.
        reportRepository.findAllByReportedPostId(postId).forEach(report -> {
            String description = report.getDescription();
            report.setDescription(
                    (description == null ? "" : description + "\n")
                            + "Deleted post: " + post.getTitle());
            report.setReportedPostId(null);
            report.setReportedUserId(post.getOwner().getUserId());
        });

        likeRepository.deleteAll(likeRepository.findAllByPost_PostId(postId));
        transactionRepository.deleteAll(handovers);
        for (AIMatch match : matches) {
            responseRepository.deleteAll(
                    responseRepository.findByMatchId(match.getId()));
        }
        // The database removes the responses with their match as well, so
        // they have to be gone before it.
        responseRepository.flush();
        matchRepository.deleteAll(matches);
        postRepository.delete(post);
    }

    // The other post was waiting for this one; it is searchable again unless
    // another match is confirmed.
    private void releaseOtherPost(AIMatch match, Post deleted) {
        Long otherId = otherPostId(match, deleted.getPostId());

        boolean stillConfirmed = matchRepository
                .findAllByLostPostIdOrFoundPostId(otherId, otherId)
                .stream()
                .anyMatch(other -> !other.getId().equals(match.getId())
                        && other.getStatus() == MatchStatus.CONFIRMED);

        postRepository.findById(otherId).ifPresent(other -> {
            if (!stillConfirmed && other.getStatus() == PostStatus.MATCHED) {
                other.setStatus(PostStatus.PUBLISHED);
            }

            notificationService.createNotification(
                    other.getOwner().getUserId(),
                    otherId,
                    null,
                    deleted.getOwner().getUserName()
                            + " deleted the post that matched "
                            + other.getTitle() + ".",
                    NotificationType.GENERAL
            );
        });
    }

    private static Long otherPostId(AIMatch match, Long postId) {
        return match.getLostPostId().equals(postId)
                ? match.getFoundPostId()
                : match.getLostPostId();
    }
}
