ALTER TABLE administrative_units
DROP CONSTRAINT chk_administrative_unit_type;

ALTER TABLE administrative_units
ADD CONSTRAINT chk_administrative_unit_type
CHECK (
    unit_type IN (
        'GOVERNORATE',
        'CITY',
        'MARKAZ',
        'QISM',
        'MARKAZ_AND_CITY',
        'DISTRICT',
        'NEIGHBORHOOD',
        'VILLAGE',
        'STREET',
        'SHIYAKHA'
    )
);
