package com.fien.backend.admin;

import org.springframework.data.domain.Page;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/admin/dashboard")
public class AdminDashboardController {

    private final AdminDashboardService dashboardService;
    private final AdminUserService adminUserService;
    private final AdminPostService adminPostService;

    public AdminDashboardController(
            AdminDashboardService dashboardService,
            AdminUserService adminUserService,
            AdminPostService adminPostService) {
        this.dashboardService = dashboardService;
        this.adminUserService = adminUserService;
        this.adminPostService = adminPostService;
    }

    @GetMapping("/statistics")
    @PreAuthorize("hasAuthority('ADMIN_VIEW_STATISTICS')")
    public ResponseEntity<AdminDashboardResponse> getStatistics() {
        return ResponseEntity.ok(
                dashboardService.getDashboardStatistics()
        );
    }

    @GetMapping("/users")
    @PreAuthorize("hasAuthority('ADMIN_MANAGE_USERS')")
    public ResponseEntity<Page<AdminUserResponse>> getAllUsers(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String governorate,
            @RequestParam(required = false) Boolean emailVerified) {

        return ResponseEntity.ok(
                adminUserService.getAllUsers(
                        page, size, search, status, governorate, emailVerified
                )
        );
    }

    @GetMapping("/posts")
    @PreAuthorize("hasAuthority('ADMIN_MANAGE_POSTS')")
    public ResponseEntity<Page<AdminPostResponse>> getAllPosts(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String type,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String governorate,
            @RequestParam(required = false) String city) {

        return ResponseEntity.ok(
                adminPostService.getAllPosts(
                        page, size, search, type, status,
                        category, governorate, city
                )
        );
    }
}