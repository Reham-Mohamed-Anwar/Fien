
package com.fien.backend.category;

public record CategoryResponse(
        Long categoryId,
        String categoryName,
        boolean sensitive
) {
    public static CategoryResponse from(Category category) {
        return new CategoryResponse(
                category.getCategoryId(),
                category.getCategoryName(),
                category.isSensitive()
        );
    }
}
