-- The conversation a NEW_MESSAGE notification opens.
ALTER TABLE notifications
ADD COLUMN conversationid BIGINT;

ALTER TABLE notifications
ADD CONSTRAINT fk_notifications_conversation
FOREIGN KEY (conversationid)
REFERENCES conversations(conversationid)
ON DELETE SET NULL;

CREATE INDEX idx_notifications_conversationid
ON notifications(conversationid);

-- Older notifications were saved right after their message. They are linked
-- only when exactly one conversation of the recipient fits.
UPDATE notifications
SET conversationid = (
    SELECT MIN(m.conversationid)
    FROM messages m
    JOIN conversationparticipants p ON p.conversationid = m.conversationid
    WHERE p.userid = notifications.userid
      AND m.senderid <> notifications.userid
      AND m.created_at BETWEEN notifications.created_at - INTERVAL '2 seconds'
                           AND notifications.created_at
    HAVING COUNT(DISTINCT m.conversationid) = 1
)
WHERE type = 'NEW_MESSAGE';
