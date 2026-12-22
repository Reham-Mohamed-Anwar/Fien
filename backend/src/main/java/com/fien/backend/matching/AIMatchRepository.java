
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

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT m FROM AIMatch m WHERE m.id = :matchId")
    Optional<AIMatch> findByIdForUpdate(@Param("matchId") Long matchId);
}
