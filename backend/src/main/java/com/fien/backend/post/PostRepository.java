
package com.fien.backend.post;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface PostRepository extends JpaRepository<Post, Long> {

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

        // Get published and matched posts of a specific user
    List<Post> findAllByOwner_UserIdAndStatusInOrderByCreatedAtDesc(
            Long userId,
            List<PostStatus> statuses
    );

    // Get published and matched posts of a specific user by type
    List<Post> findAllByOwner_UserIdAndTypeAndStatusInOrderByCreatedAtDesc(
            Long userId,
            PostType type,
            List<PostStatus> statuses
    );

}
