CREATE TABLE aimatchresponses (
    responseid BIGINT GENERATED ALWAYS AS IDENTITY,
    matchid BIGINT NOT NULL,
    userid BIGINT NOT NULL,
    response VARCHAR(20) NOT NULL,
    responded_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT aimatchresponses_pkey
        PRIMARY KEY (responseid),

    CONSTRAINT fk_aimatchresponse_match
        FOREIGN KEY (matchid)
        REFERENCES aimatches(matchid)
        ON DELETE CASCADE,

    CONSTRAINT fk_aimatchresponse_user
        FOREIGN KEY (userid)
        REFERENCES normalusers(userid)
        ON DELETE CASCADE,

    CONSTRAINT uq_aimatchresponse_match_user
        UNIQUE (matchid, userid),

    CONSTRAINT chk_aimatchresponse_value
        CHECK (response IN ('CONFIRMED', 'REJECTED'))
);

CREATE INDEX idx_aimatchresponses_userid
    ON aimatchresponses(userid);
