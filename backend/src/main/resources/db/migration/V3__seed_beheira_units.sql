-- Beheira Governorate administrative units.
-- Governorate ID: 5

INSERT INTO administrative_units
    (id, name_ar, name_en, unit_type, parent_id, source, is_active)
VALUES
    (501, 'أبو المطامير', 'Abu El Matamir', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (502, 'أبو حمص', 'Abu Hummus', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (503, 'إدكو', 'Edko', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (504, 'إيتاي البارود', 'Itay El Barud', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (505, 'الدلنجات', 'El Delengat', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (506, 'الرحمانية', 'El Rahmaniya', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (507, 'المحمودية', 'El Mahmoudia', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (508, 'بدر', 'Badr', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (509, 'حوش عيسى', 'Hosh Issa', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (510, 'دمنهور', 'Damanhur', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (511, 'رشيد', 'Rashid', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (512, 'شبراخيت', 'Shubrakhit', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (513, 'كفر الدوار', 'Kafr El Dawwar', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (514, 'كوم حمادة', 'Kom Hamada', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (515, 'وادي النطرون', 'Wadi El Natrun', 'MARKAZ_AND_CITY', 5, 'BEHEIRA_GOV_PORTAL', TRUE),
    (516, 'رشيد الجديدة', 'New Rashid', 'CITY', 5, 'NUCA', TRUE),
    (517, 'النوبارية الجديدة', 'New Nubaria', 'CITY', 5, 'NUCA', TRUE);