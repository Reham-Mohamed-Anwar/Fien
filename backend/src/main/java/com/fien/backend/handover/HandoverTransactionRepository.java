package com.fien.backend.handover;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface HandoverTransactionRepository
        extends JpaRepository<HandoverTransaction, Long> {

    Optional<HandoverTransaction>
            findFirstByLostPostIdAndFoundPostIdOrderByIdDesc(
                    Long lostPostId,
                    Long foundPostId
            );

    List<HandoverTransaction> findAllByLostPostIdOrFoundPostId(
            Long lostPostId,
            Long foundPostId
    );

    boolean existsByLostPostIdAndStatus(Long lostPostId, HandoverStatus status);

    boolean existsByFoundPostIdAndStatus(Long foundPostId, HandoverStatus status);
}
