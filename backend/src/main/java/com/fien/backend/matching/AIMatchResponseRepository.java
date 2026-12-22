package com.fien.backend.matching;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface AIMatchResponseRepository
        extends JpaRepository<AIMatchResponse, Long> {

    List<AIMatchResponse> findByMatchId(Long matchId);

    Optional<AIMatchResponse> findByMatchIdAndUserId(
            Long matchId,
            Long userId
    );

    long countByMatchIdAndResponse(
            Long matchId,
            AIMatchResponse.ResponseValue response
    );
}
