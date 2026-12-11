
package com.fien.backend.admin;

import com.fien.backend.user.UserRepository;
import com.fien.backend.post.PostRepository;
import com.fien.backend.post.PostType;
import com.fien.backend.post.PostStatus;
import com.fien.backend.matching.AIMatchRepository;
import com.fien.backend.matching.MatchStatus;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class AdminDashboardService {

    private final UserRepository userRepository;
    private final PostRepository postRepository;
    private final ReportRepository reportRepository;
    private final AIMatchRepository aiMatchRepository;

    public AdminDashboardService(
            UserRepository userRepository,
            PostRepository postRepository,
            ReportRepository reportRepository,
            AIMatchRepository aiMatchRepository) {

        this.userRepository = userRepository;
        this.postRepository = postRepository;
        this.reportRepository = reportRepository;
        this.aiMatchRepository = aiMatchRepository;
    }

    public AdminDashboardResponse getDashboardStatistics() {

        return new AdminDashboardResponse(

                // Users
                userRepository.count(),

                // Posts
                postRepository.countByType(PostType.LOST),
                postRepository.countByType(PostType.FOUND),
                postRepository.countByStatus(PostStatus.PENDING),
                postRepository.countByStatus(PostStatus.PUBLISHED),
                postRepository.countByStatus(PostStatus.MATCHED),
                postRepository.countByStatus(PostStatus.COMPLETED),

                // Reports
                reportRepository.count(),
                reportRepository.countByStatus(ReportStatus.PENDING),
                reportRepository.countByStatus(ReportStatus.UNDER_REVIEW),
                reportRepository.countByStatus(ReportStatus.RESOLVED),
                reportRepository.countByStatus(ReportStatus.REJECTED),

                // AI Matches
                aiMatchRepository.count(),
                aiMatchRepository.countByStatus(MatchStatus.PENDING),
                aiMatchRepository.countByStatus(MatchStatus.NOTIFIED),
                aiMatchRepository.countByStatus(MatchStatus.CONFIRMED),
                aiMatchRepository.countByStatus(MatchStatus.REJECTED)
        );
    }
}
