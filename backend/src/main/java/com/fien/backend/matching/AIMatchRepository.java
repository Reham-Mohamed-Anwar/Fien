
package com.fien.backend.matching;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface AIMatchRepository extends JpaRepository<AIMatch, Long> {

    Optional<AIMatch> findByLostPostIdAndFoundPostId(
            Long lostPostId,
            Long foundPostId
    );

    // Dashboard statistics
    long countByStatus(MatchStatus status);
}
