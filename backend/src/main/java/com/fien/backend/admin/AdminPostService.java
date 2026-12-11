package com.fien.backend.admin;

import com.fien.backend.post.Post;
import com.fien.backend.post.PostRepository;
import com.fien.backend.user.NormalUser;
import com.fien.backend.category.Category;
import com.fien.backend.location.Location;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class AdminPostService {

    private final PostRepository postRepository;

    public AdminPostService(PostRepository postRepository) {
        this.postRepository = postRepository;
    }

    public Page<AdminPostResponse> getAllPosts(
            int page,
            int size,
            String search,
            String type,
            String status,
            String category,
            String governorate,
            String city) {

        int safePage = Math.max(page, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);

        Pageable pageable = PageRequest.of(
                safePage,
                safeSize,
                Sort.by(Sort.Direction.DESC, "createdAt")
        );

        Specification<Post> specification =
                Specification.where(PostSpecification.hasSearch(search))
                        .and(PostSpecification.hasType(type))
                        .and(PostSpecification.hasStatus(status))
                        .and(PostSpecification.hasCategory(category))
                        .and(PostSpecification.hasGovernorate(governorate))
                        .and(PostSpecification.hasCity(city));

        return postRepository.findAll(specification, pageable)
                .map(this::toResponse);
    }

    private AdminPostResponse toResponse(Post post) {
        NormalUser owner = post.getOwner();
        Category category = post.getCategory();
        Location location = post.getLocation();

        return new AdminPostResponse(
                post.getPostId(),
                post.getType().name(),
                post.getTitle(),
                post.getDescription(),
                post.getPostDate(),
                post.getStatus().name(),
                post.getImageReference(),
                post.getCreatedAt(),
                post.getUpdatedAt(),

                owner.getUserId(),
                owner.getUserName(),
                owner.getEmail(),

                category.getCategoryId(),
                category.getCategoryName(),
                category.isSensitive(),

                location.getId(),
                location.getGovernorate(),
                location.getCity(),
                location.getStreet()
        );
    }
}