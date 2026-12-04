# API Conventions

## 1. Purpose

This document defines the common API development conventions for the Fien backend.

All team members should follow these conventions when creating or modifying backend APIs to maintain consistency, readability, and easier integration between modules.

## 2. REST API Naming Conventions

- Use RESTful API design.
- Use lowercase letters for endpoint paths.
- Use plural nouns for resource names.
- Separate words using hyphens when needed.
- Use HTTP methods according to their purpose.

### Examples

| Method | Endpoint          | Purpose           |
| ------ | ----------------- | ----------------- |
| GET    | `/api/posts`      | Get all posts     |
| GET    | `/api/posts/{id}` | Get a post by ID  |
| POST   | `/api/posts`      | Create a new post |
| PUT    | `/api/posts/{id}` | Update a post     |
| DELETE | `/api/posts/{id}` | Delete a post     |

**Note:** Using an API version prefix such as `/api/v1/` can be considered later if the team agrees on it.

## 3. DTO Structure

- Use DTOs (Data Transfer Objects) to transfer data between the client and backend.
- Do not expose database entities directly in API responses.
- Keep request DTOs and response DTOs separate.
- Use clear and descriptive DTO names.

### Naming Examples

- `CreatePostRequest`
- `UpdatePostRequest`
- `PostResponse`
- `CreateMessageRequest`
- `MessageResponse`

## 4. Validation

Use Jakarta Bean Validation annotations to validate incoming request data.

Common annotations include:

| Annotation  | Purpose                                |
| ----------- | -------------------------------------- |
| `@NotNull`  | Value must not be null                 |
| `@NotBlank` | String must not be null or empty       |
| `@NotEmpty` | Collection or string must not be empty |
| `@Size`     | Defines minimum or maximum size        |
| `@Email`    | Validates email format                 |
| `@Min`      | Defines minimum numeric value          |
| `@Max`      | Defines maximum numeric value          |

Use `@Valid` in controller methods to trigger request validation.

## 5. Standard Error Response

All API errors should follow a consistent JSON structure.

### Example

```json
{
  "timestamp": "2026-11-14T12:00:00",
  "status": 400,
  "error": "Bad Request",
  "message": "Validation failed",
  "path": "/api/posts",
  "details": ["title must not be blank"]
}
```

- `timestamp`: Time when the error occurred.
- `status`: HTTP status code.
- `error`: Short error description.
- `message`: Main error message.
- `path`: API endpoint that caused the error.
- `details`: Additional validation or error details, when applicable.

Do not expose stack traces or sensitive internal information in API responses.

## 6. HTTP Status Codes

Use appropriate HTTP status codes in API responses.

| Status Code | Meaning               | Usage                                    |
| ----------- | --------------------- | ---------------------------------------- |
| 200         | OK                    | Successful request                       |
| 201         | Created               | Resource successfully created            |
| 204         | No Content            | Successful request with no response body |
| 400         | Bad Request           | Invalid request data                     |
| 401         | Unauthorized          | Authentication is required or invalid    |
| 403         | Forbidden             | User does not have permission            |
| 404         | Not Found             | Requested resource does not exist        |
| 409         | Conflict              | Conflict with existing resource or state |
| 500         | Internal Server Error | Unexpected server-side error             |

## 7. JSON Naming Conventions

- Use `camelCase` for JSON property names.
- Keep property names clear and descriptive.
- Use consistent naming across requests and responses.

### Example

```json
{
  "userId": 10,
  "postTitle": "Lost Wallet",
  "createdAt": "2026-11-14T12:00:00"
}
```

## 8. Documentation and Team Coordination

- Document every new endpoint in the relevant API documentation.
- Include the HTTP method, endpoint, request body, response body, and possible error responses.
- Coordinate changes to shared models and API contracts with the team before implementation.
- Keep API documentation updated whenever an endpoint changes.

## 9. Team Agreement

The conventions in this document are proposed as shared backend standards.

Any changes to these conventions, including API versioning or response structure, should be discussed and agreed upon by the team before being applied.

**Status:** Proposed — Pending Team Review and Approval.
