-- IDs, passports, licenses and official documents are sensitive items: no
-- images, and never published (see F!EN_DOCUMENTAION.pdf, section 7).
UPDATE categories
SET is_sensitive = TRUE
WHERE LOWER(TRIM(category_name)) IN (
    'documents',
    'official documents',
    'identification'
);
