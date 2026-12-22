ALTER TABLE notifications
ADD COLUMN matchid BIGINT;

ALTER TABLE notifications
ADD CONSTRAINT fk_notifications_aimatch
FOREIGN KEY (matchid)
REFERENCES aimatches(matchid)
ON DELETE SET NULL;

CREATE INDEX idx_notifications_matchid
ON notifications(matchid);