
package com.fien.backend.like;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/posts/{postId}/like")
public class LikeController {

    private final LikeService likeService;

    public LikeController(LikeService likeService) {
        this.likeService = likeService;
    }

    // Add a like
    @PostMapping
    public ResponseEntity<Map<String, String>> addLike(
            @PathVariable Long postId,
            Authentication authentication) {

        likeService.addLike(postId, authentication.getName());

        return ResponseEntity.ok(
                Map.of("message", "Post liked successfully")
        );
    }

    // Remove the user's like
    @DeleteMapping
    public ResponseEntity<Void> removeLike(
            @PathVariable Long postId,
            Authentication authentication) {

        likeService.removeLike(postId, authentication.getName());

        return ResponseEntity.noContent().build();
    }

    // Get total likes count
    @GetMapping("/count")
    public ResponseEntity<Map<String, Long>> getLikesCount(
            @PathVariable Long postId) {

        long count = likeService.getLikesCount(postId);

        return ResponseEntity.ok(
                Map.of("likesCount", count)
        );
    }

    // Check if the authenticated user liked the post
   // Check if the authenticated user liked the post
    @GetMapping("/status")
public ResponseEntity<Map<String, Boolean>> getLikeStatus(
        @PathVariable Long postId,
        Authentication authentication) {

    boolean liked = likeService.hasUserLikedPost(
            postId,
            authentication.getName()
    );

    return ResponseEntity.ok(
            Map.of("liked", liked)
    );
}
}
