package com.fien.backend.admin;

import com.fien.backend.post.Post;
import com.fien.backend.post.PostStatus;
import com.fien.backend.post.PostType;
import org.springframework.data.jpa.domain.Specification;

public class PostSpecification {

    private PostSpecification() {
    }

    public static Specification<Post> hasSearch(String search) {
        return (root, query, cb) -> {
            if (search == null || search.isBlank()) {
                return cb.conjunction();
            }

            String pattern = "%" + search.trim().toLowerCase() + "%";

            return cb.like(
                    cb.lower(root.get("title")),
                    pattern
            );
        };
    }

    public static Specification<Post> hasType(String type) {
        return (root, query, cb) -> {
            if (type == null || type.isBlank()) {
                return cb.conjunction();
            }

            return cb.equal(
                    root.get("type"),
                    PostType.valueOf(type.trim().toUpperCase())
            );
        };
    }

    public static Specification<Post> hasStatus(String status) {
        return (root, query, cb) -> {
            if (status == null || status.isBlank()) {
                return cb.conjunction();
            }

            return cb.equal(
                    root.get("status"),
                    PostStatus.valueOf(status.trim().toUpperCase())
            );
        };
    }

    public static Specification<Post> hasCategory(String category) {
        return (root, query, cb) -> {
            if (category == null || category.isBlank()) {
                return cb.conjunction();
            }

            return cb.equal(
                    cb.lower(root.join("category").get("categoryName")),
                    category.trim().toLowerCase()
            );
        };
    }

    public static Specification<Post> hasGovernorate(String governorate) {
        return (root, query, cb) -> {
            if (governorate == null || governorate.isBlank()) {
                return cb.conjunction();
            }

            return cb.equal(
                    cb.lower(root.join("location").get("governorate")),
                    governorate.trim().toLowerCase()
            );
        };
    }

    public static Specification<Post> hasCity(String city) {
        return (root, query, cb) -> {
            if (city == null || city.isBlank()) {
                return cb.conjunction();
            }

            return cb.equal(
                    cb.lower(root.join("location").get("city")),
                    city.trim().toLowerCase()
            );
        };
    }
}