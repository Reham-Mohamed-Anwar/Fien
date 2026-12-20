
package com.fien.backend.user;

import com.fien.backend.post.PostService;
import com.fien.backend.post.PostType;
import com.fien.backend.post.dto.PostResponse;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/users")
public class PublicUserController {

    private final UserService userService;
    private final PostService postService;

    public PublicUserController(
            UserService userService,
            PostService postService) {
        this.userService = userService;
        this.postService = postService;
    }

    // Get another user's public profile
    @GetMapping("/{userId}")
    public ResponseEntity<PublicUserProfileResponse> getPublicUserProfile(
            @PathVariable Long userId) {

        PublicUserProfileResponse profile =
                userService.getPublicUserProfile(userId);

        return ResponseEntity.ok(profile);
    }

    // Get another user's public posts
    @GetMapping("/{userId}/posts")
    public ResponseEntity<List<PostResponse>> getPublicUserPosts(
            @PathVariable Long userId,
            @RequestParam(required = false) PostType type) {

        List<PostResponse> posts =
                postService.getPublicUserPosts(userId, type);

        return ResponseEntity.ok(posts);
    }
}
