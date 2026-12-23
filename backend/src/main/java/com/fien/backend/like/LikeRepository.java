
package com.fien.backend.like;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface LikeRepository extends JpaRepository<Like, Long> {

    // Check if the user already liked the post
    boolean existsByUser_UserIdAndPost_PostId(
            Long userId,
            Long postId
    );

    // Find a like by user and post
    Optional<Like> findByUser_UserIdAndPost_PostId(
            Long userId,
            Long postId
    );

    // Count likes for a specific post
    long countByPost_PostId(Long postId);

    List<Like> findAllByPost_PostId(Long postId);
}
