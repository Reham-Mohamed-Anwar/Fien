-- Egypt's 27 governorates.
-- Source: Initial project governorate dataset.

INSERT INTO administrative_units
    (id, name_ar, name_en, unit_type, parent_id, source, is_active)
VALUES
    (1, 'الشرقية', 'Sharqia', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (2, 'الإسكندرية', 'Alexandria', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (3, 'أسوان', 'Aswan', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (4, 'أسيوط', 'Assiut', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (5, 'البحيرة', 'Beheira', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (6, 'بني سويف', 'Beni Suef', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (7, 'القاهرة', 'Cairo', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (8, 'الدقهلية', 'Dakahlia', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (9, 'دمياط', 'Damietta', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (10, 'الفيوم', 'Faiyum', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (11, 'الغربية', 'Gharbia', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (12, 'الجيزة', 'Giza', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (13, 'الإسماعيلية', 'Ismailia', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (14, 'كفر الشيخ', 'Kafr El Sheikh', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (15, 'الأقصر', 'Luxor', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (16, 'مطروح', 'Matrouh', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (17, 'المنيا', 'Minya', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (18, 'المنوفية', 'Monufia', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (19, 'الوادي الجديد', 'New Valley', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (20, 'شمال سيناء', 'North Sinai', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (21, 'بورسعيد', 'Port Said', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (22, 'القليوبية', 'Qalyubia', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (23, 'قنا', 'Qena', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (24, 'البحر الأحمر', 'Red Sea', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (25, 'سوهاج', 'Sohag', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (26, 'جنوب سيناء', 'South Sinai', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE),
    (27, 'السويس', 'Suez', 'GOVERNORATE', NULL, 'PROJECT_DATASET', TRUE);