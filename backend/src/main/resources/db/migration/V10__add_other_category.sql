-- Items that do not fit any other category. Existing rows are not touched.
INSERT INTO categories (category_name, is_sensitive)
SELECT 'Other', FALSE
WHERE NOT EXISTS (
    SELECT 1
    FROM categories
    WHERE LOWER(TRIM(category_name)) = 'other'
);
