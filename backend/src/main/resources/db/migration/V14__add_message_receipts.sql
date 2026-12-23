-- When a message reached the other user's app and when they opened the chat.
ALTER TABLE messages
ADD COLUMN delivered_at TIMESTAMP WITHOUT TIME ZONE;

ALTER TABLE messages
ADD COLUMN seen_at TIMESTAMP WITHOUT TIME ZONE;

-- Older messages the other user has already seen. Deleting a chat also sets
-- last_seen_at, but that does not mean the messages were read.
UPDATE messages
SET delivered_at = p.last_seen_at,
    seen_at = p.last_seen_at
FROM conversationparticipants p
WHERE p.conversationid = messages.conversationid
  AND p.userid <> messages.senderid
  AND p.last_seen_at >= messages.created_at
  AND p.last_seen_at IS DISTINCT FROM p.deleted_at
  AND p.last_seen_at IS DISTINCT FROM p.visible_from;

-- The app asks for new messages every few seconds.
CREATE INDEX idx_messages_undelivered
ON messages(conversationid)
WHERE delivered_at IS NULL;
