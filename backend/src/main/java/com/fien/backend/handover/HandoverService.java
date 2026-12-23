package com.fien.backend.handover;

import com.fien.backend.matching.AIMatch;
import com.fien.backend.matching.AIMatchRepository;
import com.fien.backend.matching.AIMatchResponse;
import com.fien.backend.matching.AIMatchResponseRepository;
import com.fien.backend.matching.MatchStatus;
import com.fien.backend.notification.NotificationService;
import com.fien.backend.notification.NotificationType;
import com.fien.backend.post.Post;
import com.fien.backend.post.PostRepository;
import com.fien.backend.post.PostStatus;
import com.fien.backend.post.dto.PostResponse;
import com.fien.backend.user.NormalUser;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Optional;

/**
 * The return of an item after both owners confirmed the match:
 * the finder confirms the handover first, then the receiver confirms receipt
 * (both posts become COMPLETED) or rejects it (both posts stay active).
 */
@Service
public class HandoverService {

    private final AIMatchRepository matchRepository;
    private final AIMatchResponseRepository responseRepository;
    private final HandoverTransactionRepository transactionRepository;
    private final PostRepository postRepository;
    private final NotificationService notificationService;

    public HandoverService(
            AIMatchRepository matchRepository,
            AIMatchResponseRepository responseRepository,
            HandoverTransactionRepository transactionRepository,
            PostRepository postRepository,
            NotificationService notificationService) {

        this.matchRepository = matchRepository;
        this.responseRepository = responseRepository;
        this.transactionRepository = transactionRepository;
        this.postRepository = postRepository;
        this.notificationService = notificationService;
    }

    /** A match, both of its posts and which side the signed-in user is on. */
    private record Context(
            AIMatch match,
            Post lostPost,
            Post foundPost,
            boolean finder,
            Optional<HandoverTransaction> handover) {

        NormalUser me() {
            return (finder ? foundPost : lostPost).getOwner();
        }

        NormalUser other() {
            return (finder ? lostPost : foundPost).getOwner();
        }

        boolean isPending() {
            return handover.isPresent()
                    && handover.get().getStatus() == HandoverStatus.PENDING;
        }
    }

    @Transactional(readOnly = true)
    public MatchDetailsResponse getMatch(Long matchId, Long userId) {
        AIMatch match = matchRepository.findById(matchId)
                .orElseThrow(this::matchNotFound);

        return toResponse(context(
                match,
                postRepository.findById(match.getLostPostId()),
                postRepository.findById(match.getFoundPostId()),
                userId));
    }

    @Transactional(readOnly = true)
    public List<MatchDetailsResponse> getMatchesWith(
            Long otherUserId,
            Long userId) {

        return matchRepository.findAllBetweenUsers(userId, otherUserId)
                .stream()
                .map(match -> toResponse(context(
                        match,
                        postRepository.findById(match.getLostPostId()),
                        postRepository.findById(match.getFoundPostId()),
                        userId)))
                .toList();
    }

    @Transactional
    public MatchDetailsResponse requestHandover(Long matchId, Long userId) {
        Context context = lockedContext(matchId, userId);
        requireRole(context, true, "Only the finder can request a handover");
        requireAction(context, MatchAction.REQUEST_HANDOVER);

        transactionRepository.saveAndFlush(new HandoverTransaction(
                context.lostPost().getPostId(),
                context.foundPost().getPostId(),
                context.me().getUserId(),
                context.other().getUserId()));

        notifyOther(context, context.me().getUserName()
                + " confirmed handing over " + context.lostPost().getTitle()
                + ". Did you receive it?");

        return refreshed(context);
    }

    @Transactional
    public MatchDetailsResponse confirmReceipt(Long matchId, Long userId) {
        Context context = lockedContext(matchId, userId);
        requireRole(context, false, "Only the receiver can confirm receipt");
        requireAction(context, MatchAction.CONFIRM_RECEIPT);

        context.handover().orElseThrow().complete();
        context.lostPost().setStatus(PostStatus.COMPLETED);
        context.foundPost().setStatus(PostStatus.COMPLETED);
        closeOtherMatches(context);

        notifyOther(context, context.me().getUserName()
                + " confirmed receiving " + context.foundPost().getTitle()
                + ". Both posts are now completed.");

        return refreshed(context);
    }

    @Transactional
    public MatchDetailsResponse rejectHandover(Long matchId, Long userId) {
        Context context = lockedContext(matchId, userId);
        requireRole(context, false, "Only the receiver can reject a handover");
        requireAction(context, MatchAction.REJECT_HANDOVER);

        context.handover().orElseThrow().cancel();

        notifyOther(context, context.me().getUserName()
                + " did not confirm receiving " + context.foundPost().getTitle()
                + ". Both posts stay active.");

        return refreshed(context);
    }

    // The single source of truth for both the app's buttons and the checks
    // above. Role checks are separate only to answer 403 instead of 409.
    private List<MatchAction> availableActions(
            Context context,
            boolean hasResponded) {

        if (context.lostPost().getStatus() == PostStatus.COMPLETED
                || context.foundPost().getStatus() == PostStatus.COMPLETED) {
            return List.of();
        }

        if (context.match().getStatus() == MatchStatus.NOTIFIED) {
            return hasResponded
                    ? List.of()
                    : List.of(MatchAction.RESPOND_TO_MATCH);
        }

        if (context.match().getStatus() != MatchStatus.CONFIRMED) {
            return List.of();
        }

        if (!context.finder()) {
            return context.isPending()
                    ? List.of(
                            MatchAction.CONFIRM_RECEIPT,
                            MatchAction.REJECT_HANDOVER)
                    : List.of();
        }

        // A post can wait for one handover at a time, whatever the match.
        boolean busy = transactionRepository.existsByLostPostIdAndStatus(
                        context.lostPost().getPostId(), HandoverStatus.PENDING)
                || transactionRepository.existsByFoundPostIdAndStatus(
                        context.foundPost().getPostId(), HandoverStatus.PENDING);

        return busy ? List.of() : List.of(MatchAction.REQUEST_HANDOVER);
    }

    private void requireRole(Context context, boolean finder, String message) {
        if (context.finder() != finder) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, message);
        }
    }

    private void requireAction(Context context, MatchAction action) {
        if (!availableActions(context, true).contains(action)) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "This action is not available for the current status");
        }
    }

    // The item is back, so no other match of these two posts can be right.
    // Posts that were waiting for one of them become searchable again.
    private void closeOtherMatches(Context context) {
        for (Post post : List.of(context.lostPost(), context.foundPost())) {
            for (AIMatch match : openMatches(post.getPostId())) {
                if (match.getId().equals(context.match().getId())) {
                    continue;
                }

                match.setStatus(MatchStatus.REJECTED);

                Long otherPostId = match.getLostPostId().equals(post.getPostId())
                        ? match.getFoundPostId()
                        : match.getLostPostId();

                boolean stillConfirmed = openMatches(otherPostId).stream()
                        .anyMatch(other ->
                                other.getStatus() == MatchStatus.CONFIRMED);

                postRepository.findById(otherPostId)
                        .filter(other -> !stillConfirmed
                                && other.getStatus() == PostStatus.MATCHED)
                        .ifPresent(other -> other.setStatus(
                                PostStatus.PUBLISHED));
            }
        }
    }

    private List<AIMatch> openMatches(Long postId) {
        return matchRepository.findAllByLostPostIdOrFoundPostId(postId, postId)
                .stream()
                .filter(match -> match.getStatus() != MatchStatus.REJECTED)
                .toList();
    }

    private Context lockedContext(Long matchId, Long userId) {
        AIMatch match = matchRepository.findByIdForUpdate(matchId)
                .orElseThrow(this::matchNotFound);

        // Same lock order as AIMatchResponseService: lowest post id first.
        boolean lostFirst = match.getLostPostId() < match.getFoundPostId();
        Optional<Post> first = postRepository.findByIdForUpdate(
                lostFirst ? match.getLostPostId() : match.getFoundPostId());
        Optional<Post> second = postRepository.findByIdForUpdate(
                lostFirst ? match.getFoundPostId() : match.getLostPostId());

        return context(
                match,
                lostFirst ? first : second,
                lostFirst ? second : first,
                userId);
    }

    private Context context(
            AIMatch match,
            Optional<Post> lost,
            Optional<Post> found,
            Long userId) {

        Post lostPost = lost.orElseThrow(this::matchNotFound);
        Post foundPost = found.orElseThrow(this::matchNotFound);

        boolean finder = foundPost.getOwner().getUserId().equals(userId);

        if (!finder && !lostPost.getOwner().getUserId().equals(userId)) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "You are not part of this match");
        }

        return new Context(match, lostPost, foundPost, finder,
                latestHandover(match));
    }

    private Optional<HandoverTransaction> latestHandover(AIMatch match) {
        return transactionRepository
                .findFirstByLostPostIdAndFoundPostIdOrderByIdDesc(
                        match.getLostPostId(), match.getFoundPostId());
    }

    private MatchDetailsResponse refreshed(Context context) {
        return toResponse(new Context(
                context.match(),
                context.lostPost(),
                context.foundPost(),
                context.finder(),
                latestHandover(context.match())));
    }

    private MatchDetailsResponse toResponse(Context context) {
        AIMatch match = context.match();
        AIMatchResponse.ResponseValue myResponse =
                responseOf(match, context.me());

        return new MatchDetailsResponse(
                match.getId(),
                match.getStatus(),
                match.getStrength(),
                match.getConfidenceScore(),
                PostResponse.from(context.lostPost()),
                PostResponse.from(context.foundPost()),
                context.finder(),
                context.other().getUserId(),
                context.other().getUserName(),
                myResponse,
                responseOf(match, context.other()),
                context.handover().map(HandoverTransaction::getStatus)
                        .orElse(null),
                context.handover().map(HandoverTransaction::getCompletedAt)
                        .orElse(null),
                availableActions(context, myResponse != null));
    }

    private AIMatchResponse.ResponseValue responseOf(
            AIMatch match,
            NormalUser user) {

        return responseRepository
                .findByMatchIdAndUserId(match.getId(), user.getUserId())
                .map(AIMatchResponse::getResponse)
                .orElse(null);
    }

    private void notifyOther(Context context, String content) {
        notificationService.createNotification(
                context.other().getUserId(),
                (context.finder() ? context.lostPost() : context.foundPost())
                        .getPostId(),
                context.match().getId(),
                content,
                NotificationType.GENERAL);
    }

    private ResponseStatusException matchNotFound() {
        return new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Match not found");
    }
}
