package com.fien.backend.post;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;

@Repository
public interface PostRepository extends
        JpaRepository<Post, Long>,
        JpaSpecificationExecutor<Post> {

    // Get all posts created by a specific user
    List<Post> findAllByOwner_UserIdOrderByCreatedAtDesc(Long userId);

    // Find a post only if it belongs to the specified user
    Optional<Post> findByPostIdAndOwner_UserId(Long postId, Long userId);

    // Get published posts, newest first
    List<Post> findAllByStatusOrderByCreatedAtDesc(PostStatus status);

    // Get published and matched posts, newest first
    List<Post> findAllByStatusInOrderByCreatedAtDesc(
            List<PostStatus> statuses
    );

    // Dashboard statistics
    long countByType(PostType type);

    long countByStatus(PostStatus status);

    // Website statistics: count posts of one type in one city
    long countByLocation_CityAndLocation_GovernorateAndTypeAndStatusIn(
            String city,
            String governorate,
            PostType type,
            List<PostStatus> statuses
    );

    // Website statistics: the 5 newest posts in one city
    List<Post> findTop5ByLocation_CityAndLocation_GovernorateAndStatusInOrderByCreatedAtDesc(
            String city,
            String governorate,
            List<PostStatus> statuses
    );
}