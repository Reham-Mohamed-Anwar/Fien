package com.fien.backend.handover;

import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@RestController
@RequestMapping("/api/matches")
public class HandoverController {

    private final HandoverService handoverService;
    private final UserRepository userRepository;

    public HandoverController(
            HandoverService handoverService,
            UserRepository userRepository) {

        this.handoverService = handoverService;
        this.userRepository = userRepository;
    }

    @GetMapping("/{matchId}")
    public MatchDetailsResponse getMatch(
            @PathVariable Long matchId,
            Authentication authentication) {

        return handoverService.getMatch(matchId, userId(authentication));
    }

    // Matches between the signed-in user and another user, for their chat
    @GetMapping("/with/{otherUserId}")
    public List<MatchDetailsResponse> getMatchesWith(
            @PathVariable Long otherUserId,
            Authentication authentication) {

        return handoverService.getMatchesWith(
                otherUserId, userId(authentication));
    }

    @PostMapping("/{matchId}/handover")
    public MatchDetailsResponse requestHandover(
            @PathVariable Long matchId,
            Authentication authentication) {

        return handoverService.requestHandover(
                matchId, userId(authentication));
    }

    @PostMapping("/{matchId}/handover/confirm")
    public MatchDetailsResponse confirmReceipt(
            @PathVariable Long matchId,
            Authentication authentication) {

        return handoverService.confirmReceipt(
                matchId, userId(authentication));
    }

    @PostMapping("/{matchId}/handover/reject")
    public MatchDetailsResponse rejectHandover(
            @PathVariable Long matchId,
            Authentication authentication) {

        return handoverService.rejectHandover(
                matchId, userId(authentication));
    }

    private Long userId(Authentication authentication) {
        return userRepository.findByPrincipal(authentication.getName())
                .map(NormalUser::getUserId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.FORBIDDEN, "User not found"));
    }
}
