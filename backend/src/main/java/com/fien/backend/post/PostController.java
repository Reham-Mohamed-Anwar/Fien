
package com.fien.backend.post;

import com.fien.backend.post.dto.CreatePostRequest;
import com.fien.backend.post.dto.PostResponse;
import com.fien.backend.post.dto.UpdatePostRequest;

import jakarta.validation.Valid;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/posts")
public class PostController {

    private final PostService postService;
    private final PostDeletionService postDeletionService;

    public PostController(
            PostService postService,
            PostDeletionService postDeletionService) {

        this.postService = postService;
        this.postDeletionService = postDeletionService;
    }

    // Create a new Lost or Found post
    @PostMapping
    public ResponseEntity<PostResponse> createPost(
            @Valid @RequestBody CreatePostRequest request,
            Authentication authentication) {

        PostResponse response = postService.createPost(
                request,
                authentication.getName()
        );

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(response);
    }

    // Get published and matched posts for Browse
    @GetMapping
    public ResponseEntity<List<PostResponse>> getBrowsePosts() {

        List<PostResponse> posts = postService.getBrowsePosts();

        return ResponseEntity.ok(posts);
    }

    // Get posts created by the authenticated user
    @GetMapping("/my-posts")
    public ResponseEntity<List<PostResponse>> getMyPosts(
            Authentication authentication) {

        List<PostResponse> posts = postService.getMyPosts(
                authentication.getName()
        );

        return ResponseEntity.ok(posts);
    }

    // Get a single post for the details screen
    @GetMapping("/{postId}")
    public ResponseEntity<PostResponse> getPost(
            @PathVariable Long postId,
            Authentication authentication) {

        return ResponseEntity.ok(
                postService.getPost(postId, authentication.getName())
        );
    }

    // Update an existing post
    @PutMapping("/{postId}")
    public ResponseEntity<PostResponse> updatePost(
            @PathVariable Long postId,
            @Valid @RequestBody UpdatePostRequest request,
            Authentication authentication) {

        PostResponse response = postService.updatePost(
                postId,
                request,
                authentication.getName()
        );

        return ResponseEntity.ok(response);
    }

    // Delete an existing post
    @DeleteMapping("/{postId}")
    public ResponseEntity<Void> deletePost(
            @PathVariable Long postId,
            Authentication authentication) {

        postDeletionService.deletePost(
                postId,
                authentication.getName()
        );

        return ResponseEntity.noContent().build();
    }
}
