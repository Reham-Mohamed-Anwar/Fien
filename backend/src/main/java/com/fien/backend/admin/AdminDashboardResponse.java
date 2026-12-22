
package com.fien.backend.admin;

public class AdminDashboardResponse {

    private long totalUsers;

    private long totalLostPosts;
    private long totalFoundPosts;
    private long pendingPosts;
    private long publishedPosts;
    private long matchedPosts;
    private long completedPosts;

    private long totalReports;
    private long pendingReports;
    private long reportsUnderReview;
    private long resolvedReports;
    private long rejectedReports;

    private long totalAIMatches;
    private long pendingAIMatches;
    private long notifiedAIMatches;
    private long confirmedAIMatches;
    private long rejectedAIMatches;

    public AdminDashboardResponse(
            long totalUsers,
            long totalLostPosts,
            long totalFoundPosts,
            long pendingPosts,
            long publishedPosts,
            long matchedPosts,
            long completedPosts,
            long totalReports,
            long pendingReports,
            long reportsUnderReview,
            long resolvedReports,
            long rejectedReports,
            long totalAIMatches,
            long pendingAIMatches,
            long notifiedAIMatches,
            long confirmedAIMatches,
            long rejectedAIMatches) {

        this.totalUsers = totalUsers;
        this.totalLostPosts = totalLostPosts;
        this.totalFoundPosts = totalFoundPosts;
        this.pendingPosts = pendingPosts;
        this.publishedPosts = publishedPosts;
        this.matchedPosts = matchedPosts;
        this.completedPosts = completedPosts;
        this.totalReports = totalReports;
        this.pendingReports = pendingReports;
        this.reportsUnderReview = reportsUnderReview;
        this.resolvedReports = resolvedReports;
        this.rejectedReports = rejectedReports;
        this.totalAIMatches = totalAIMatches;
        this.pendingAIMatches = pendingAIMatches;
        this.notifiedAIMatches = notifiedAIMatches;
        this.confirmedAIMatches = confirmedAIMatches;
        this.rejectedAIMatches = rejectedAIMatches;
    }

    public long getTotalUsers() { return totalUsers; }

    public long getTotalLostPosts() { return totalLostPosts; }
    public long getTotalFoundPosts() { return totalFoundPosts; }
    public long getPendingPosts() { return pendingPosts; }
    public long getPublishedPosts() { return publishedPosts; }
    public long getMatchedPosts() { return matchedPosts; }
    public long getCompletedPosts() { return completedPosts; }

    public long getTotalReports() { return totalReports; }
    public long getPendingReports() { return pendingReports; }
    public long getReportsUnderReview() { return reportsUnderReview; }
    public long getResolvedReports() { return resolvedReports; }
    public long getRejectedReports() { return rejectedReports; }

    public long getTotalAIMatches() { return totalAIMatches; }
    public long getPendingAIMatches() { return pendingAIMatches; }
    public long getNotifiedAIMatches() { return notifiedAIMatches; }
    public long getConfirmedAIMatches() { return confirmedAIMatches; }
    public long getRejectedAIMatches() { return rejectedAIMatches; }
}
