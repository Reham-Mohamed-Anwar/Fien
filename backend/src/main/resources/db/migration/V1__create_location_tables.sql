-- Create the unified administrative hierarchy.
CREATE TABLE administrative_units (
    id BIGINT PRIMARY KEY,
    name_ar VARCHAR(200) NOT NULL,
    name_en VARCHAR(200),
    unit_type VARCHAR(30) NOT NULL,
    parent_id BIGINT,
    source VARCHAR(50),
    external_id VARCHAR(150),
    latitude NUMERIC(10, 7),
    longitude NUMERIC(10, 7),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT fk_administrative_unit_parent
        FOREIGN KEY (parent_id)
        REFERENCES administrative_units(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_administrative_unit_type
        CHECK (
            unit_type IN (
                'GOVERNORATE',
                'CITY',
                'MARKAZ',
                'MARKAZ_AND_CITY',
                'DISTRICT',
                'NEIGHBORHOOD',
                'VILLAGE',
                'STREET'
            )
        ),

    CONSTRAINT chk_administrative_unit_not_self_parent
        CHECK (parent_id IS NULL OR parent_id <> id),

    CONSTRAINT chk_administrative_unit_coordinates
        CHECK (
            (
            latitude IS NULL AND longitude IS NULL
        )
        OR (
            latitude IS NOT NULL
            AND longitude IS NOT NULL
            AND latitude BETWEEN -90 AND 90
            AND longitude BETWEEN -180 AND 180
        )
        )
);

-- Preserve the existing locations table and its primary key.
ALTER TABLE locations
    ADD COLUMN administrative_unit_id BIGINT,
    ADD COLUMN building_number VARCHAR(50),
    ADD COLUMN landmark VARCHAR(250),
    ADD COLUMN latitude NUMERIC(10, 7),
    ADD COLUMN longitude NUMERIC(10, 7);

ALTER TABLE locations
    ADD CONSTRAINT fk_location_administrative_unit
    FOREIGN KEY (administrative_unit_id)
    REFERENCES administrative_units(id)
    ON DELETE RESTRICT;

ALTER TABLE locations
    ADD CONSTRAINT chk_location_coordinates
    CHECK (
        (latitude IS NULL AND longitude IS NULL)
        OR (
            latitude IS NOT NULL
            AND longitude IS NOT NULL
            AND latitude BETWEEN -90 AND 90
            AND longitude BETWEEN -180 AND 180
        )
    );

-- Indexes for hierarchical browsing and location lookup.
CREATE INDEX idx_administrative_units_parent_id
    ON administrative_units(parent_id);

CREATE INDEX idx_administrative_units_unit_type
    ON administrative_units(unit_type);

CREATE INDEX idx_administrative_units_name_ar
    ON administrative_units(name_ar);

CREATE INDEX idx_locations_administrative_unit_id
    ON locations(administrative_unit_id);