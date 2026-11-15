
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
  