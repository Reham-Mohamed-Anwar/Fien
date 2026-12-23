-- An account needs an email or a phone number, not necessarily both.
ALTER TABLE normalusers
ALTER COLUMN email DROP NOT NULL;

ALTER TABLE normalusers
ADD CONSTRAINT chk_normalusers_email_or_phone
CHECK (email IS NOT NULL OR phone_num IS NOT NULL);

-- Accounts without an email sign in with their phone number. Older accounts
-- may share a number, so it is unique only where it is the only login.
CREATE UNIQUE INDEX uq_normalusers_phone_only
ON normalusers(phone_num)
WHERE email IS NULL;
