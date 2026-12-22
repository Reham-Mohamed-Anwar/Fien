
package com.fien.backend.post;

import com.fien.backend.category.Category;
import com.fien.backend.category.CategoryRepository;
import com.fien.backend.location.Location;
import com.fien.backend.location.LocationRepository;
import com.fien.backend.matching.PostMatchingWorkflowService;
import com.fien.backend.post.dto.CreatePostRequest;
import com.fien.backend.post.dto.PostResponse;
import com.fien.backend.post.dto.UpdatePostRequest;
import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class PostService {

    private final PostRepository postRepository;
    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;
    private final LocationRepository locationRepository;
    private final PostMatchingWorkflowService postMatchingWorkflowService;

    public PostService(
            PostRepository postRepository,
            UserRepository userRepository,
            CategoryRepository categoryRepository,
            LocationRepository locationRepository,
            PostMatchingWorkflowService postMatchingWorkflowService) {

        this.postRepository = postRepository;
        this.userRepository = userRepository;
        this.categoryRepository = categoryRepository;
        this.locationRepository = locationRepository;
        this.postMatchingWorkflowService = postMatchingWorkflowService;
    }

    // Create a new post and process AI matching
    @Transactional
    public PostResponse createPost(
            CreatePostRequest request,
            String userEmail) {

        NormalUser owner = userRepository.findByEmail(userEmail)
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

        return toResponse(savedPost);
    }

    // Get all posts created by the authenticated user
    @Transactional(readOnly = true)
    public List<PostResponse> getMyPosts(String userEmail) {

        NormalUser owner = userRepository.findByEmail(userEmail)
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found"));

        return postRepository
                .findAllByOwner_UserIdOrderByCreatedAtDesc(owner.getUserId())
                .stream()
                .map(this::toResponse)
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
                .map(this::toResponse)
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
                .map(this::toResponse)
                .toList();
    }

    // Update an existing post
    @Transactional
    public PostResponse updatePost(
            Long postId,
            UpdatePostRequest request,
            String userEmail) {

        NormalUser owner = userRepository.findByEmail(userEmail)
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found"));

        Post post = postRepository
                .findByPostIdAndOwner_UserId(postId, owner.getUserId())
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Post not found or you are not the owner"
                        ));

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

        post.setTitle(request.getTitle());
        post.setDescription(request.getDescription());
        post.setPostDate(request.getPostDate());
        post.setCategory(category);
        post.setLocation(location);
        post.setImageReference(request.getImageReference());

        return toResponse(post);
    }

    // Delete a post owned by the authenticated user
    @Transactional
    public void deletePost(Long postId, String userEmail) {

        NormalUser owner = userRepository.findByEmail(userEmail)
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found"));

        Post post = postRepository
                .findByPostIdAndOwner_UserId(postId, owner.getUserId())
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Post not found or you are not the owner"
                        ));

        postRepository.delete(post);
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

    // Convert Post entity to PostResponse
    private PostResponse toResponse(Post post) {

        NormalUser owner = post.getOwner();

        return new PostResponse(
                post.getPostId(),
                post.getType(),
                post.getTitle(),
                post.getDescription(),
                post.getPostDate(),
                post.getCategory().getCategoryId(),
                post.getCategory().getCategoryName(),
                post.getLocation().getId(),
                post.getLocation().getGovernorate(),
                post.getLocation().getCity(),
                post.getLocation().getStreet(),
                post.getStatus(),
                post.getImageReference(),

                // Post owner information
                owner.getUserId(),
                owner.getUserName(),
                owner.getProfileImage(),

                post.getCreatedAt(),
                post.getUpdatedAt()
        );
    }
}
