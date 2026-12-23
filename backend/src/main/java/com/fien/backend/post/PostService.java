
package com.fien.backend.post;

import com.fien.backend.category.Category;
import com.fien.backend.category.CategoryRepository;
import com.fien.backend.location.Location;
import com.fien.backend.location.LocationRepository;
import com.fien.backend.matching.PostMatchingWorkflowService;
import com.fien.backend.matching.AIMatchRepository;
import com.fien.backend.post.dto.CreatePostRequest;
import com.fien.backend.post.dto.PostResponse;
import com.fien.backend.post.dto.UpdatePostRequest;
import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Service
public class PostService {

    private final PostRepository postRepository;
    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;
    private final LocationRepository locationRepository;
    private final PostMatchingWorkflowService postMatchingWorkflowService;
    private final AIMatchRepository aiMatchRepository;

    public PostService(
            PostRepository postRepository,
            UserRepository userRepository,
            CategoryRepository categoryRepository,
            LocationRepository locationRepository,
            PostMatchingWorkflowService postMatchingWorkflowService,
            AIMatchRepository aiMatchRepository) {

        this.postRepository = postRepository;
        this.userRepository = userRepository;
        this.categoryRepository = categoryRepository;
        this.locationRepository = locationRepository;
        this.postMatchingWorkflowService = postMatchingWorkflowService;
        this.aiMatchRepository = aiMatchRepository;
    }

    // Create a new post and process AI matching
    @Transactional
    public PostResponse createPost(
            CreatePostRequest request,
            String principal) {

        NormalUser owner = userRepository.findByPrincipal(principal)
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found"));

        Category category = categoryRepository.findById(
                request.getCategoryId()
        ).orElseThrow(() ->
                new IllegalArgumentException("Category not found"));

        Location location = locationRepository.findById(
                request.getLocationId()
        ).orElseThrow(() ->
                new IllegalArgumentException("Location not found"));

        validateSensitiveCategory(
                category,
                request.getDescription(),
                request.getImageReference()
        );

        Post post = new Post();

        post.setOwner(owner);
        post.setType(request.getType());
        post.setTitle(request.getTitle());
        post.setDescription(request.getDescription());
        post.setPostDate(request.getPostDate());
        post.setCategory(category);
        post.setLocation(location);
        post.setImageReference(request.getImageReference());

        Post savedPost = postRepository.save(post);

        // Run AI matching immediately after saving the post.
        postMatchingWorkflowService.processNewPost(savedPost);

        return PostResponse.from(savedPost);
    }

    // Get all posts created by the authenticated user
    @Transactional(readOnly = true)
    public List<PostResponse> getMyPosts(String principal) {

        NormalUser owner = userRepository.findByPrincipal(principal)
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found"));

        return postRepository
                .findAllByOwner_UserIdOrderByCreatedAtDesc(owner.getUserId())
                .stream()
                .map(PostResponse::from)
                .toList();
    }

    // Get another user's public posts
    @Transactional(readOnly = true)
    public List<PostResponse> getPublicUserPosts(Long userId, PostType type) {

        if (userId == null || !userRepository.existsById(userId)) {
            throw new IllegalArgumentException("User not found");
        }

        List<PostStatus> visibleStatuses = List.of(
                PostStatus.PUBLISHED,
                PostStatus.MATCHED
        );

        List<Post> posts;

        if (type == null) {
            posts = postRepository
                    .findAllByOwner_UserIdAndStatusInOrderByCreatedAtDesc(
                            userId,
                            visibleStatuses
                    );
        } else {
            posts = postRepository
                    .findAllByOwner_UserIdAndTypeAndStatusInOrderByCreatedAtDesc(
                            userId,
                            type,
                            visibleStatuses
                    );
        }

        return posts.stream()
                .map(PostResponse::from)
                .toList();
    }

    // Get published and matched posts for Browse
    @Transactional(readOnly = true)
    public List<PostResponse> getBrowsePosts() {
        return postRepository
                .findAllByStatusInOrderByCreatedAtDesc(
                        List.of(PostStatus.PUBLISHED, PostStatus.MATCHED)
                )
                .stream()
                .map(PostResponse::from)
                .toList();
    }

    private boolean isPublic(Post post) {
        return post.getStatus() == PostStatus.PUBLISHED
                || post.getStatus() == PostStatus.MATCHED;
    }

    // Get one post: public posts for everyone, any other post only for its
    // owner and for the owner of a post it was matched with
    @Transactional(readOnly = true)
    public PostResponse getPost(Long postId, String principal) {

        Long userId = userRepository.findByPrincipal(principal)
                .map(NormalUser::getUserId)
                .orElse(null);

        return postRepository.findById(postId)
                .filter(post -> isPublic(post)
                        || post.getOwner().getUserId().equals(userId)
                        || aiMatchRepository.isMatchedWithPostOf(
                                postId, userId))
                .map(PostResponse::from)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Post is no longer available"
                ));
    }

    // Update an existing post
    @Transactional
    public PostResponse updatePost(
            Long postId,
            UpdatePostRequest request,
            String principal) {

        // Locked, so a handover cannot complete the post during the update.
        Post post = postRepository.findByIdForUpdate(postId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Post is no longer available"
                ));

        if (!post.getOwner().getUserId().toString().equals(principal)) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "You can only edit your own posts"
            );
        }

        if (post.getStatus() == PostStatus.COMPLETED) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "A completed post cannot be edited"
            );
        }

        Category category = categoryRepository.findById(
                request.getCategoryId()
        ).orElseThrow(() ->
                new IllegalArgumentException("Category not found"));

        Location location = locationRepository.findById(
                request.getLocationId()
        ).orElseThrow(() ->
                new IllegalArgumentException("Location not found"));

        validateSensitiveCategory(
                category,
                request.getDescription(),
                request.getImageReference()
        );

        // Sensitive posts used to be saved as private, pending posts. Saving
        // one again publishes it; its owner decides, not a migration.
        if (post.getStatus() == PostStatus.PENDING
                && post.getCategory().isSensitive()) {
            post.setStatus(PostStatus.PUBLISHED);
        }

        post.setTitle(request.getTitle());
        post.setDescription(request.getDescription());
        post.setPostDate(request.getPostDate());
        post.setCategory(category);
        post.setLocation(location);
        post.setImageReference(request.getImageReference());

        return PostResponse.from(post);
    }

    // Validate sensitive categories
    private void validateSensitiveCategory(
            Category category,
            String description,
            String imageReference) {

        if (category.isSensitive()) {

            if (description == null || description.isBlank()) {
                throw new IllegalArgumentException(
                        "Description is required for sensitive categories"
                );
            }

            if (imageReference != null && !imageReference.isBlank()) {
                throw new IllegalArgumentException(
                        "Images are not allowed for sensitive categories"
                );
            }
        }
    }
}
