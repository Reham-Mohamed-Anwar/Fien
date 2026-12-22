package com.fien.backend.admin;

import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class AdminUserService {

    private final UserRepository userRepository;

    public AdminUserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    public Page<AdminUserResponse> getAllUsers(
            int page,
            int size,
            String search,
            String status,
            String governorate,
            Boolean emailVerified) {

        int safePage = Math.max(page, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);

        Pageable pageable = PageRequest.of(
                safePage,
                safeSize,
                Sort.by(Sort.Direction.DESC, "createdAt")
        );

        Specification<NormalUser> specification =
                Specification.where(UserSpecification.hasSearch(search))
                        .and(UserSpecification.hasAccountStatus(status))
                        .and(UserSpecification.hasGovernorate(governorate))
                        .and(UserSpecification.hasEmailVerified(emailVerified));

        return userRepository.findAll(specification, pageable)
                .map(this::toResponse);
    }

    private AdminUserResponse toResponse(NormalUser user) {
        return new AdminUserResponse(
                user.getUserId(),
                user.getUserName(),
                user.getEmail(),
                user.getPhoneNum(),
                user.getDateOfBirth(),
                user.getGovernorate(),
                user.getProfileImage(),
                user.isEmailVerified(),
                user.getAccountStatus(),
                user.getCreatedAt()
        );
    }
}