package com.fien.backend.matching;

import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/matches")
public class AIMatchResponseController {

    private final AIMatchResponseService responseService;
    private final UserRepository userRepository;

    public AIMatchResponseController(
            AIMatchResponseService responseService,
            UserRepository userRepository) {

        this.responseService = responseService;
        this.userRepository = userRepository;
    }

    private Long getCurrentUserId(Authentication authentication) {

        if (authentication == null || !authentication.isAuthenticated()) {
            throw new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED,
                    "Authentication is required"
            );
        }

        NormalUser user = userRepository.findByEmail(
                authentication.getName().trim().toLowerCase()
        ).orElseThrow(() -> new ResponseStatusException(
                HttpStatus.FORBIDDEN,
                "Authenticated user not found"
        ));

        return user.getUserId();
    }

    @PostMapping("/{matchId}/respond")
    public AIMatch respondToMatch(
            @PathVariable Long matchId,
            @RequestBody MatchResponseRequest request,
            Authentication authentication) {

        if (request == null || request.getResponse() == null) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Response must be CONFIRMED or REJECTED"
            );
        }

        Long currentUserId = getCurrentUserId(authentication);

        try {
            return responseService.respond(
                    matchId,
                    currentUserId,
                    request.getResponse()
            );
        } catch (IllegalArgumentException exception) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    exception.getMessage()
            );
        } catch (SecurityException exception) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    exception.getMessage()
            );
        } catch (IllegalStateException exception) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    exception.getMessage()
            );
        }
    }
}