
package com.fien.backend.matching;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import jakarta.persistence.LockModeType;
import org.springframework.stereotype.Repository;

@Repository
public interface AIMatchRepository extends JpaRepository<AIMatch, Long> {

    Optional<AIMatch> findByLostPostIdAndFoundPostId(
            Long lostPostId,
            Long foundPostId
    );

    List<AIMatch> findAllByLostPostIdOrFoundPostId(
            Long lostPostId,
            Long foundPostId
    );

    List<AIMatch> findAllByLostPostIdOrFoundPostIdAndStatusIn(
            Long lostPostId,
            Long foundPostId,
            List<MatchStatus> statuses
    );

    long countByStatus(MatchStatus status);

    // Whether the user owns a post that was matched with this post
    @Query("""
            SELECT COUNT(m) > 0
            FROM AIMatch m, Post mine
            WHERE mine.owner.userId = :userId
              AND m.status IN (com.fien.backend.matching.MatchStatus.NOTIFIED,
                               com.fien.backend.matching.MatchStatus.CONFIRMED)
              AND ((m.lostPostId = :postId AND m.foundPostId = mine.postId)
                OR (m.foundPostId = :postId AND m.lostPostId = mine.postId))
            """)
    boolean isMatchedWithPostOf(
            @Param("postId") Long postId,
            @Param("userId") Long userId
    );

    // Open or confirmed matches between the posts of two users, newest first
    @Query("""
            SELECT m
            FROM AIMatch m, Post lost, Post found
            WHERE m.lostPostId = lost.postId
              AND m.foundPostId = found.postId
              AND m.status IN (com.fien.backend.matching.MatchStatus.NOTIFIED,
                               com.fien.backend.matching.MatchStatus.CONFIRMED)
              AND ((lost.owner.userId = :userId
                        AND found.owner.userId = :otherUserId)
                OR (lost.owner.userId = :otherUserId
                        AND found.owner.userId = :userId))
            ORDER BY m.createdAt DESC, m.id DESC
            """)
    List<AIMatch> findAllBetweenUsers(
            @Param("userId") Long userId,
            @Param("otherUserId") Long otherUserId
    );

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT m FROM AIMatch m WHERE m.id = :matchId")
    Optional<AIMatch> findByIdForUpdate(@Param("matchId") Long matchId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("""
            SELECT m FROM AIMatch m
            WHERE m.lostPostId = :postId OR m.foundPostId = :postId
            ORDER BY m.id
            """)
    List<AIMatch> findAllOfPostForUpdate(@Param("postId") Long postId);
}
