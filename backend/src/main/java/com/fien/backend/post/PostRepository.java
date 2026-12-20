
package com.fien.backend.post;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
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

    // Get posts by status, newest first
    List<Post> findAllByStatusOrderByCreatedAtDesc(PostStatus status);

    // Get posts by multiple statuses, newest first
    List<Post> findAllByStatusInOrderByCreatedAtDesc(
            List<PostStatus> statuses
    );

    // Lock a post for update
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT p FROM Post p WHERE p.postId = :postId")
    Optional<Post> findByIdForUpdate(@Param("postId") Long postId);

    // Dashboard statistics
    long countByType(PostType type);

    long countByStatus(PostStatus status);

    // Get posts of a specific user by multiple statuses
    List<Post> findAllByOwner_UserIdAndStatusInOrderByCreatedAtDesc(
            Long userId,
            List<PostStatus> statuses
    );

    // Get posts of a specific user by type and multiple statuses
    List<Post> findAllByOwner_UserIdAndTypeAndStatusInOrderByCreatedAtDesc(
            Long userId,
            PostType type,
            List<PostStatus> statuses
    );

    // Get posts by type and status, excluding a specific post
    List<Post> findAllByTypeAndStatusAndPostIdNotOrderByCreatedAtDesc(
            PostType type,
            PostStatus status,
            Long postId
    );

    // Get matching candidates by type and multiple statuses,
    // excluding the newly created post
    List<Post> findAllByTypeAndStatusInAndPostIdNotOrderByCreatedAtDesc(
            PostType type,
            List<PostStatus> statuses,
            Long postId
    );
}
