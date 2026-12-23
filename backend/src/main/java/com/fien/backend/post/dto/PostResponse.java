
package com.fien.backend.post.dto;
import com.fien.backend.category.Category;
import com.fien.backend.location.Location;
import com.fien.backend.post.Post;
import com.fien.backend.user.NormalUser;

import com.fien.backend.post.PostStatus;
import com.fien.backend.post.PostType;

import java.time.LocalDate;
import java.time.LocalDateTime;

public class PostResponse {

    private Long postId;
    private PostType type;
    private String title;
    private String description;
    private LocalDate postDate;

    private Long categoryId;
    private String categoryName;
    private boolean sensitive;

    private Long locationId;
    private String governorate;
    private String city;
    private String street;

    private PostStatus status;
    private String imageReference;

    // Post owner information
    private Long ownerId;
    private String ownerName;
    private String ownerProfileImage;

    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public PostResponse(
            Long postId,
            PostType type,
            String title,
            String description,
            LocalDate postDate,
            Long categoryId,
            String categoryName,
            boolean sensitive,
            Long locationId,
            String governorate,
            String city,
            String street,
            PostStatus status,
            String imageReference,
            Long ownerId,
            String ownerName,
            String ownerProfileImage,
            LocalDateTime createdAt,
            LocalDateTime updatedAt) {

        this.postId = postId;
        this.type = type;
        this.title = title;
        this.description = description;
        this.postDate = postDate;
        this.categoryId = categoryId;
        this.categoryName = categoryName;
        this.sensitive = sensitive;
        this.locationId = locationId;
        this.governorate = governorate;
        this.city = city;
        this.street = street;
        this.status = status;
        this.imageReference = imageReference;
        this.ownerId = ownerId;
        this.ownerName = ownerName;
        this.ownerProfileImage = ownerProfileImage;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    /** Must be called while the post's lazy relations can still be loaded. */
    public static PostResponse from(Post post) {

        NormalUser owner = post.getOwner();
        Category category = post.getCategory();
        Location location = post.getLocation();

        return new PostResponse(
                post.getPostId(),
                post.getType(),
                post.getTitle(),
                post.getDescription(),
                post.getPostDate(),
                category.getCategoryId(),
                category.getCategoryName(),
                category.isSensitive(),
                location.getId(),
                location.getGovernorate(),
                location.getCity(),
                location.getStreet(),
                post.getStatus(),
                post.getImageReference(),

                // Post owner information
                owner.getUserId(),
                owner.getUserName(),
                owner.getProfileImage(),

                post.getCreatedAt(),
                post.getUpdatedAt()
        );
    }

    public Long getPostId() { return postId; }
    public PostType getType() { return type; }
    public String getTitle() { return title; }
    public String getDescription() { return description; }
    public LocalDate getPostDate() { return postDate; }
    public Long getCategoryId() { return categoryId; }
    public String getCategoryName() { return categoryName; }
    public boolean isSensitive() { return sensitive; }
    public Long getLocationId() { return locationId; }
    public String getGovernorate() { return governorate; }
    public String getCity() { return city; }
    public String getStreet() { return street; }
    public PostStatus getStatus() { return status; }
    public String getImageReference() { return imageReference; }

    public Long getOwnerId() { return ownerId; }
    public String getOwnerName() { return ownerName; }
    public String getOwnerProfileImage() { return ownerProfileImage; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public LocalDateTime getUpdatedAt() { return updatedAt; }
}
