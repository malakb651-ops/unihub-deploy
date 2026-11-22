# UniHub - Authentication Technical Handoff

**Status:** Draft for team review
**Owner:** Authentication feature owner
**Shared backend:** `apps/backend`
**Database:** PostgreSQL + Prisma
**Framework:** NestJS

> This document follows `UniHub_Project_Plan_Arabic.docx`.
> Proposed API routes and authentication details must be confirmed before implementation.
> Do not assume an identity provider, password policy, or token-storage method that has not been agreed upon.

---

## 1. Goal

Implement authentication for UniHub users while using the existing central Backend API and shared PostgreSQL database.

Authentication must support:
- Student login.
- Employee login.
- Employee roles and permissions.
- Session creation, refresh, and termination.
- Student identity verification at the kiosk.

All applications must communicate with the same backend. Do not create another backend or a separate user database.

## 2. Existing shared foundation

The following infrastructure already exists and should be reused:

- NestJS application and central `AppModule`.
- PostgreSQL database connection.
- Prisma 7 and generated Prisma Client.
- `PrismaService` and `PrismaModule`.
- Global `ValidationPipe`.
- Global `HttpExceptionFilter`.
- Global `TransformResponseInterceptor`.
- Standard success and error response formats.

### Existing account models

The current Prisma schema includes:

**Student**
- `id`
- `universityCode`
- `fullName`
- `status`

**Employee**
- `id`
- `employeeCode`
- `fullName`
- `status`
- Employee roles relation

**Role**
- Employee role definitions.

**EmployeeRole**
- Relation between employees and roles.

Important:
- Do not create duplicate Student or Employee models.
- Credential storage and session persistence have not yet been added to the shared schema.
- Coordinate any Prisma schema changes and migrations with the Backend Foundation owner.
- Never edit generated Prisma Client files manually.

## 3. Authentication scope

The Authentication owner is responsible for the feature-specific implementation:

1. Student authentication.
2. Employee authentication.
3. Session management.
4. Token validation and refresh, according to the agreed design.
5. Authentication guards and role/permission guards.
6. Kiosk student identity verification.
7. Authentication unit and integration tests.
8. Documentation of the implemented API.

The shared Backend Foundation owner remains responsible for the common backend infrastructure and integration review.

## 4. Proposed API routes

These routes are initial proposals, not final approved contracts.

| Method | Proposed route | Purpose |
|---|---|---|
| POST | `/auth/student/login` | Student login |
| POST | `/auth/employee/login` | Employee login |
| POST | `/auth/kiosk/student/verify` | Verify student identity at kiosk |
| POST | `/auth/refresh` | Refresh an active session |
| POST | `/auth/logout` | Terminate/revoke a session |
| GET | `/auth/me` | Return the authenticated user's profile |

The request DTOs for login must not be finalized until the credential source and verification method are agreed upon.

**Security requirement:** A university code by itself must not automatically be treated as proof of identity. The team must agree on an approved verification mechanism.

The kiosk verification flow must also distinguish student identity verification from QR codes used for print requests.

## 5. Authentication and session rules

- Only valid and active accounts may authenticate.
- Inactive or suspended accounts must be rejected.
- Authentication must be performed on the server.
- Employee permissions must be enforced by backend guards, not only by hiding frontend buttons.
- Student accounts must not receive employee privileges.
- Session expiration and revocation must be supported.
- Refresh credentials must not be stored as plaintext in the database.
- Passwords, tokens, and sensitive credentials must never appear in application logs.
- Do not return password hashes or private authentication data in API responses.

The credential method, token strategy, refresh-token transport, expiration periods, and session persistence design are decisions that still need team approval.

## 6. Standard API response contract

The global interceptor already wraps successful responses.

Feature controllers should return their actual data. They must not create a second response wrapper manually.

Example successful response:

    {
      "status": "success",
      "data": {
        "accessToken": "...",
        "tokenType": "Bearer",
        "expiresIn": 900,
        "user": {
          "id": "...",
          "accountType": "STUDENT",
          "displayName": "...",
          "roles": []
        }
      },
      "timestamp": "..."
    }

This is an illustrative response. The final token fields and session transport depend on the approved authentication design.

### Error response contract

Use NestJS exceptions and the existing global `HttpExceptionFilter`.

Example:

    {
      "status": "fail",
      "error": {
        "code": "UNAUTHORIZED",
        "message": "Authentication failed"
      },
      "timestamp": "...",
      "path": "/auth/student/login",
      "method": "POST"
    }

Do not build a second error-response format inside the Auth module.

## 7. Implementation conventions

- Implement the feature inside `apps/backend/src/auth`.
- Use a NestJS module, controller, service, DTOs, and guards as needed.
- Use `PrismaService` for database operations.
- Import `PrismaModule` where required; do not instantiate another PrismaClient.
- Use DTO validation decorators such as `class-validator`.
- The global validation pipe is already configured. Do not register another global pipe.
- Follow the existing TypeScript import convention, including `.js` extensions where used by the project.
- Do not modify `main.ts`, the shared exception filter, or the global response interceptor without coordinating with the Backend Foundation owner.
- Any new schema changes must be reviewed and introduced through Prisma migrations.
- Do not introduce hardcoded production users or credentials.

## 8. Decisions required before final implementation

The following items are still open:

1. **Student identity source:** Where will the university code be verified? University API, approved university data, or a controlled demo authentication source?
2. **Student credential method:** What proves that the person entering the university code is its owner?
3. **Employee credential method:** Local password credentials or an external university identity provider?
4. **Kiosk QR:** What data does the QR contain, how long is it valid, and can it be reused?
5. **Session strategy:** Access-token lifetime, refresh mechanism, revocation, and storage across Flutter, Windows Kiosk, and Next.js.
6. **Roles and permissions:** Confirm the actual employee roles and the actions each role may perform.

Do not silently turn proposed values into final requirements.

## 9. Required tests and acceptance criteria

The feature is not considered complete until these cases are tested:

- Valid student authentication.
- Invalid student credentials.
- Inactive or suspended student.
- Valid employee authentication.
- Invalid employee credentials.
- Inactive or suspended employee.
- Employee attempting an unauthorized operation.
- Expired or invalid session.
- Successful session refresh.
- Logout and session revocation.
- Invalid, expired, and reused kiosk QR.
- Missing or malformed request fields.
- No sensitive credentials in returned responses or logs.

The Authentication owner must provide:
- Implemented source code.
- Required Prisma schema changes and migrations, if any.
- API request/response examples.
- Tests and their results.
- A list of remaining integration requirements.

## 10. Team integration

The Authentication owner implements the authentication feature-specific backend work and coordinates any related frontend work assigned to them.

The Backend Foundation owner:
- Maintains the shared infrastructure.
- Reviews shared schema and migration changes.
- Coordinates API contract consistency.
- Leads integration and cross-application testing.

All work remains inside the same UniHub repository and central backend.

## 11. Additional schema and kiosk integration notes

### Roles and permissions

The current database schema contains:
- `Role`
- `EmployeeRole`

It does not yet contain a separate `Permission` model or a role-permission mapping.

Therefore:
- Do not assume granular permissions are already implemented.
- Agree on the initial role-based authorization rules with the team.
- Any new permission models or relationships must be reviewed before creating migrations.

### Kiosk device verification

Student identity verification and kiosk device authentication are two different concerns.

- The server must validate the student identity; it must not trust identity data supplied by the kiosk alone.
- The kiosk verification endpoint must not be treated as an unrestricted public endpoint.
- The method used to authenticate registered kiosk devices is still an open decision.
- Student identity QR codes and print-request QR codes must remain separate flows.
