
# Fien Backend API Contracts

## 1. Chat APIs

### Create Conversation
- **Method:** POST
- **Endpoint:** `/api/chat/conversations`
- **Request Body:**
```json
{
  "userOneId": 10,
  "userTwoId": 20
}
```
- **Purpose:** Create a conversation between two users.
- **Status:** Initial Prototype

### Send Message
- **Method:** POST
- **Endpoint:** `/api/chat/messages`
- **Request Body:**
```json
{
  "conversationId": 1,
  "senderId": 10,
  "content": "Hello!"
}
```
- **Purpose:** Create a message inside a conversation.
- **Status:** Initial Prototype

## 2. Notification APIs

### Create Notification
- **Method:** POST
- **Endpoint:** `/api/notifications`
- **Request Body:**
```json
{
  "recipientUserId": 10,
  "title": "New Message",
  "message": "You received a new message",
  "type": "CHAT_MESSAGE"
}
```
- **Purpose:** Create a notification for a user.
- **Status:** Initial Prototype

## 3. AI Matching

- **Service:** `MatchScoringService`
- **Input:** Confidence Score (0.0 - 1.0)
- **Output:** Match Strength (LOW, MEDIUM, HIGH)

### Confidence Thresholds
- Below 0.50: LOW
- From 0.50 to below 0.80: MEDIUM
- 0.80 and above: HIGH

## 4. Important Notes

- Database integration is pending.
- User and Post models are pending from the other team members.
- Authentication and authorization are not implemented yet.
- Chat and Notification persistence is not implemented yet.
- API contracts are provisional and must be reviewed with the team.


## 5. AI Matching Integration

### Purpose
The AI Matching module is responsible for identifying potential matches between Lost Posts and Found Posts.

### Input
The matching process requires:
- Lost Post data.
- Found Post data.

**Note:** The exact Post fields are pending agreement with the team because the Post Model is not finalized yet.

### Processing
1. Receive Lost Post and Found Post data.
2. Analyze the available post information.
3. Calculate a Confidence Score.
4. Determine the Match Strength based on the Confidence Score.

### Output
The matching process produces:
- Confidence Score: A value between 0.0 and 1.0.
- Match Strength: LOW, MEDIUM, or HIGH.

### Confidence Score Thresholds

| Confidence Score | Match Strength |
|---|---|
| Below 0.50 | LOW |
| 0.50 to below 0.80 | MEDIUM |
| 0.80 and above | HIGH |

### Current Implementation Status
- MatchScoringService is implemented.
- Confidence Score validation is implemented.
- Match Strength calculation is implemented.
- Unit tests are passing.
- Actual AI Matching algorithm is not implemented yet.
- Integration with Lost Post and Found Post is pending.
- Database integration is pending.



## 6. Admin Module

### Purpose
The Admin module is responsible for managing users, posts, reports, and viewing platform statistics.

### Admin Permissions

The Admin module defines the following permissions:

- MANAGE_USERS
- MANAGE_POSTS
- HANDLE_REPORTS
- VIEW_STATISTICS

### Report Model

A Report represents a complaint submitted by a user against another user or a post.

Fields:

| Field | Type | Description |
|---|---|---|
| id | Long | Unique report identifier |
| reporterUserId | Long | ID of the user submitting the report |
| targetType | ReportTarget | USER or POST |
| targetId | Long | ID of the reported user or post |
| reason | String | Reason for the report |
| description | String | Additional details |
| status | ReportStatus | Current report status |
| createdAt | LocalDateTime | Report creation date and time |

### Report Enums

**ReportTarget**
- USER
- POST

**ReportStatus**
- PENDING
- UNDER_REVIEW
- RESOLVED
- REJECTED

### Proposed Admin Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /api/admin/reports | Retrieve all reports |
| GET | /api/admin/reports/{id} | Retrieve a specific report |
| PATCH | /api/admin/reports/{id}/status | Update report status |
| GET | /api/admin/users | Retrieve users |
| PATCH | /api/admin/users/{id}/status | Manage user status |
| GET | /api/admin/statistics | Retrieve platform statistics |

### Current Implementation Status

- Admin model is implemented.
- Permission enum is implemented.
- Report model is implemented.
- ReportTarget enum is implemented.
- ReportStatus enum is implemented.
- Admin API endpoints are not implemented yet.
- Authentication and authorization are pending.
- API contracts require team review and approval.

## 6. Contract Changes

- `GET /api/posts/{postId}` (new): returns one post in the same format as the
  posts list. Requires a session. Returns 404 when the post was deleted or is
  not public (its owner can always open it).
- `AI_MATCH` notifications: `postId` is now the other user's matching post, not
  the recipient's own post. It is null once that post is deleted.
- `POST /api/chat/conversations/with/{targetUserId}`: always returns the
  existing conversation of the two users, even after one of them hid or
  deleted it.
- `POST /api/chat/messages`: a new message makes a hidden or deleted
  conversation visible again for the recipient. The recipient then sees only
  messages sent after hiding or deleting it, in the messages, the last message
  and the unread count. The other participant keeps the full history. A manual
  unhide without a new message keeps the history.
- Categories: `Other` is a normal category. It can match every category.
- Posts have a new `sensitive` field (from their category). Sensitive posts
  need a description and cannot have an image. They are published immediately
  and are as visible as any other post. A sensitive post that is still
  `PENDING` from an earlier version is published when its owner saves it.
- The category stored as `Documents` is shown as "Sensitive Item" by the app.
  The API and the database keep the old name.
- `POST /api/auth/register`: `email` and `phoneNum` are both optional, but one
  of them is required (400 otherwise). A phone number that is invalid or
  already used returns 409.
- `POST /api/auth/register`: `password` needs 8 to 72 characters with letters,
  numbers and symbols (400 otherwise). Existing passwords keep working.
- `POST /api/auth/login`: `login` is an email or a phone number. The old
  `email` field is still accepted. A number shared by several old accounts
  cannot be used to log in.
- `email` can be null in the login, `/me`, profile and admin responses.
- `PUT /api/auth/profile`: 409 when the new phone number is invalid or used, or
  when it is removed from an account without an email.
- `NEW_MESSAGE` notifications have a `conversationId`. It is null when the
  conversation no longer exists and for some old notifications.
- Messages have `deliveredAt` and `seenAt`, both null at first. The recipient's
  `GET /api/chat/conversations` sets `deliveredAt`, and their
  `POST /api/chat/conversations/{conversationId}/last-seen` sets `seenAt`.
- `GET /api/chat/conversations/{conversationId}` (new): one conversation in the
  same format as the list. 403 for anyone who is not a participant, 400 when
  the user deleted it. It never creates or restores a conversation.
- `PUT /api/posts/{postId}`: 404 for a missing post, 403 when the user is not
  the owner, 409 when the post is `COMPLETED`.
- `DELETE /api/posts/{postId}`: 204. 404 for a missing post, 403 when the user
  is not the owner (both were 409), 409 when the post is `COMPLETED` or has a
  `PENDING` handover. Its likes and matches are deleted with it. The other post
  of a confirmed match becomes `PUBLISHED` again and its owner gets a `GENERAL`
  notification. Reports of the post are kept and then point to its owner.
- `POST /api/matches/{matchId}/respond`: same request and response. 409 when a
  post is already `COMPLETED`. When both owners confirm, both posts become
  `MATCHED`.
- `GENERAL` notifications can carry a `matchId` (match confirmed, handover
  requested, confirmed or rejected).

## 7. Matches and Handover

All endpoints require a session and work only for the owners of the two posts.

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /api/matches/{matchId} | One match |
| GET | /api/matches/with/{otherUserId} | Matches with another user |
| POST | /api/matches/{matchId}/handover | Finder: the item was handed over |
| POST | /api/matches/{matchId}/handover/confirm | Owner of the lost item: received |
| POST | /api/matches/{matchId}/handover/reject | Owner of the lost item: not received |

Every endpoint returns the match (the second one a list):
`matchId`, `status`, `strength`, `score`, `lostPost`, `foundPost`, `finder`
(whether the signed-in user is the finder), `otherUserId`, `otherUserName`,
`myResponse`, `otherResponse`, `handoverStatus` (null, `PENDING`, `COMPLETED`
or `CANCELLED`), `handoverCompletedAt` and `availableActions`.

`availableActions` lists what the signed-in user may do now:
`RESPOND_TO_MATCH`, `REQUEST_HANDOVER`, `CONFIRM_RECEIPT`, `REJECT_HANDOVER`.
Clients should show only these actions. An action by the wrong person returns
403 and an action that no longer fits the status returns 409.

Confirming the receipt makes both posts `COMPLETED`. After a rejection the
posts stay active and the finder can send a new request.
