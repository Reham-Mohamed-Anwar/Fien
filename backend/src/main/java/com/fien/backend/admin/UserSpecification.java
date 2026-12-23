package com.fien.backend.admin;

import com.fien.backend.user.NormalUser;
import org.springframework.data.jpa.domain.Specification;

public class UserSpecification {

    private UserSpecification() {
    }

    public static Specification<NormalUser> hasSearch(String search) {
        return (root, query, criteriaBuilder) -> {
            if (search == null || search.isBlank()) {
                return criteriaBuilder.conjunction();
            }

            String pattern = "%" + search.trim().toLowerCase() + "%";

            return criteriaBuilder.or(
                    criteriaBuilder.like(
                            criteriaBuilder.lower(root.get("userName")),
                            pattern
                    ),
                    criteriaBuilder.like(
                            criteriaBuilder.lower(root.get("email")),
                            pattern
                    ),
                    criteriaBuilder.like(root.get("phoneNum"), pattern)
            );
        };
    }

    public static Specification<NormalUser> hasAccountStatus(String status) {
        return (root, query, criteriaBuilder) -> {
            if (status == null || status.isBlank()) {
                return criteriaBuilder.conjunction();
            }

            return criteriaBuilder.equal(
                    criteriaBuilder.upper(root.get("accountStatus")),
                    status.trim().toUpperCase()
            );
        };
    }

    public static Specification<NormalUser> hasGovernorate(String governorate) {
        return (root, query, criteriaBuilder) -> {
            if (governorate == null || governorate.isBlank()) {
                return criteriaBuilder.conjunction();
            }

            return criteriaBuilder.equal(
                    criteriaBuilder.lower(root.get("governorate")),
                    governorate.trim().toLowerCase()
            );
        };
    }

    public static Specification<NormalUser> hasEmailVerified(Boolean verified) {
        return (root, query, criteriaBuilder) -> {
            if (verified == null) {
                return criteriaBuilder.conjunction();
            }

            return criteriaBuilder.equal(root.get("emailVerified"), verified);
        };
    }
}