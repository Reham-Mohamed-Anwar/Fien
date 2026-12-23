package com.fien.backend.handover;

import com.fien.backend.matching.AIMatchResponse.ResponseValue;
import com.fien.backend.matching.MatchStatus;
import com.fien.backend.matching.MatchStrength;
import com.fien.backend.post.dto.PostResponse;

import java.time.LocalDateTime;
import java.util.List;

/**
 * A match as seen by one of its two owners.
 *
 * @param finder           whether the signed-in user found the item
 * @param myResponse       null until the signed-in user responds to the match
 * @param handoverStatus   the latest handover request, null when there is none
 * @param availableActions what the signed-in user is allowed to do now
 */
public record MatchDetailsResponse(
        Long matchId,
        MatchStatus status,
        MatchStrength strength,
        double score,
        PostResponse lostPost,
        PostResponse foundPost,
        boolean finder,
        Long otherUserId,
        String otherUserName,
        ResponseValue myResponse,
        ResponseValue otherResponse,
        HandoverStatus handoverStatus,
        LocalDateTime handoverCompletedAt,
        List<MatchAction> availableActions
) {
}
