# UniHub - Team Integration Contract

**Status:** Draft for team agreement
**Repository:** UniHub
**Shared Backend:** `apps/backend`
**Database:** PostgreSQL
**ORM:** Prisma
**Backend Framework:** NestJS

This document defines how team members develop their assigned features and integrate them into one UniHub system.

It complements `UniHub_Project_Plan_Arabic.docx` and `docs/authentication-handoff.md`.

Proposals in this document must be agreed upon before being treated as final requirements.

---

## 1. Core Architecture Rules

UniHub is one integrated product, not a collection of independent applications.

The project contains:

| Application | Technology | Responsibility |
|---|---|---|
| Student App | Flutter | Student services |
| Kiosk | Flutter Windows | Self-service and local device integration |
| Dashboard | Next.js | Administration and operations |
| Verification | HTML, CSS, JavaScript | Public document verification |
| Backend | NestJS | Shared business logic and APIs |
| Database | PostgreSQL | Shared system data |

Mandatory rules:

- All applications communicate with one central Backend API.
- All features use the same PostgreSQL database.
- No team member creates a separate backend or duplicate database.
- Each feature owner implements their assigned frontend and feature-specific backend work according to team allocation.
- Each owner is responsible for documenting and testing their feature APIs.
- Features must follow the shared contracts before integration.

## 2. Backend Module Ownership

Feature-specific backend code must live inside:

`apps/backend/src/`

Proposed module boundaries:

| Feature | Suggested backend module | Main responsibility |
|---|---|---|
| Authentication | `auth/` | Login, identity verification, sessions and authorization |
| Students | `students/` | Student information and account status |
| Wallet | `wallet/` | Balance and transaction operations |
| Printing | `printing/` | PDF requests and print jobs |
| Documents | `documents/` | Official documents and verification |
| Queue | `queue/` | Tickets, queue states and Call Next |
| Feedback | `feedback/` | Ratings and complaints |
| UniMind | `unimind/` | AI-related services |
| Campus Map | `campus-map/` | Campus locations and map data |
| Kiosk Devices | `devices/` | Device registration and monitoring |

These are proposed boundaries, not a requirement to create every module immediately.

Each feature owner is responsible for the modules assigned to them.

Do not create empty modules just to fill the folder structure.

## 3. Rules for Shared Backend Files

The following files and infrastructure are shared:

- `src/main.ts`
- `src/app.module.ts`
- `src/prisma/`
- `src/common/filters/`
- `src/common/interceptors/`
- `src/common/decorators/`
- `prisma/schema.prisma`
- `prisma/migrations/`

Rules:

1. Do not modify shared infrastructure without coordinating with its owner.
2. Feature owners should create their own controllers, services, DTOs and tests.
3. Register new feature modules through the agreed integration process.
4. Do not create another PrismaClient.
5. Use the existing `PrismaService`.
6. Do not modify generated Prisma Client files manually.
7. Coordinate shared schema changes and migrations before implementation.

The Backend Foundation owner reviews shared changes and leads integration.

## 4. API Contract Rules

Every endpoint must have a documented contract before frontend integration.

The contract must specify:

- Feature and endpoint name.
- HTTP method.
- Route.
- Purpose.
- Authentication requirement.
- Required roles or permissions, if applicable.
- Request parameters and body.
- Request validation rules.
- Successful response data.
- Possible error cases.
- Expected HTTP status codes.

### Endpoint naming

Use clear resource-oriented routes.

Proposed examples:

- `POST /auth/student/login`
- `GET /students/:id`
- `GET /wallet/balance`
- `POST /printing/requests`
- `GET /queue/tickets`
- `POST /feedback/complaints`

These are examples, not final API contracts.

The API versioning strategy and global route prefix are still decisions to confirm.

### Request validation

The shared global ValidationPipe is already configured with:

- `whitelist: true`
- `forbidNonWhitelisted: true`
- `transform: true`
- `enableImplicitConversion: false`

Therefore:

- Every request body should use an appropriate DTO.
- Validate required fields and data formats.
- Reject unexpected fields.
- Do not depend on automatic conversion of arbitrary input types.
- Do not duplicate the global ValidationPipe in feature modules.

## 5. Standard Successful Responses

The global `TransformResponseInterceptor` is responsible for wrapping successful responses.

Expected format:

    {
      "status": "success",
      "data": {
        "id": "example-id"
      },
      "timestamp": "..."
    }

Important:

- Controllers return the actual data.
- Do not manually add another `status`, `data` or `timestamp` wrapper.
- Do not create a different success format for individual features.

Health endpoints are intentionally excluded from the wrapper.

### File and stream responses

- `StreamableFile` responses are automatically excluded by the shared interceptor.
- Other raw stream or file responses must use `@SkipResponseTransform()` where appropriate.
- File owners must test real downloads, not just JSON responses.

## 6. Standard Error Responses

The shared `HttpExceptionFilter` handles errors.

Expected format:

    {
      "status": "fail",
      "error": {
        "code": "NOT_FOUND",
        "message": "Resource not found"
      },
      "timestamp": "...",
      "path": "/example",
      "method": "GET"
    }

Feature owners should:

- Use the appropriate NestJS exceptions.
- Provide useful and safe error messages.
- Avoid exposing database details, secrets or internal stack traces.
- Avoid creating custom error wrappers.
- Never report an operation as successful when the result is unknown.

The existing global filter remains the shared error-handling mechanism.

## 7. Database and Prisma Rules

All features use the same PostgreSQL database.

Existing database models include:

- Student
- Employee
- Role
- EmployeeRole
- Wallet
- WalletTransaction

Rules:

1. Check the existing schema before proposing a new model.
2. Reuse existing entities and relations when appropriate.
3. Do not create duplicate account or wallet tables.
4. Every schema modification must have an agreed owner.
5. Communicate schema changes before creating migrations.
6. Never edit an already-applied migration to change database history.
7. Use Prisma migrations for schema changes.
8. Review foreign keys, indexes, unique constraints and deletion behavior.
9. Test database operations, including failure and repeated-request scenarios.
10. Do not commit `.env` files or database passwords.

### Migration coordination

Prisma schema changes can conflict when multiple feature branches modify the same schema.

Before generating a migration:

- Inform the Backend Foundation owner.
- Confirm that no conflicting migration is being prepared.
- Coordinate the order of schema changes.
- Review the generated SQL.
- Apply and test the migration.
- Commit the migration with its related schema changes.

The current Prisma configuration uses:

    npx prisma migrate dev --config ./prisma7.config.ts

After an approved schema change, regenerate the client using:

    npx prisma generate --config ./prisma7.config.ts

Do not run migrations against a shared environment without coordination.

## 8. Feature Development Workflow

Every feature follows this sequence:

1. Confirm the feature requirements.
2. Identify the owner and dependencies.
3. Define the API contract.
4. Implement the assigned frontend and backend components.
5. Implement database changes if required and approved.
6. Test the feature independently.
7. Document the endpoints and response examples.
8. Submit the feature for integration review.
9. Fix integration issues.
10. Run cross-application tests.

A feature is not complete just because its UI looks correct or its API compiles.

## 9. Git and Branching Rules

The shared repository is:

`https://github.com/Semsemagamal/UniHub.git`

Recommended workflow:

- `main` contains the integrated project.
- Each feature owner works on a separate feature branch.
- Example branches:
  - `feature/authentication`
  - `feature/printing`
  - `feature/queue`
  - `feature/feedback`
  - `feature/dashboard`

Rules:

1. Do not let multiple members independently commit unfinished work directly to `main`.
2. Pull the latest agreed project changes before starting integration work.
3. Keep commits focused and use descriptive commit messages.
4. Do not commit `.env`, passwords, tokens or local dependencies.
5. Submit changes through a Pull Request for review.
6. Resolve conflicts before merging.
7. Run the required build and tests before merging.
8. Avoid merging unreviewed changes to shared files.

Branch protection and Pull Request requirements must be configured and agreed upon by the repository owner.

## 10. Realtime Integration

The project plan proposes Socket.IO for realtime updates.

Potential events include:

- `queue.ticket.created`
- `queue.ticket.called`
- `queue.ticket.status_changed`
- `kiosk.status_changed`
- `print.job.updated`
- `complaint.status_changed`

Before implementing an event, its owner must document:

- Event name.
- Producing backend module.
- Subscribed applications.
- Payload structure.
- Required authorization.
- Expected behavior when the connection is lost.

These event names are proposed contracts until confirmed.

REST APIs remain the normal way to retrieve current data. Realtime events should notify connected clients of changes, not be the only source of truth.

Push notifications are a separate concern from Socket.IO.

## 11. File Storage and Device Integration

### File storage

PDF upload and download must follow the shared storage design.

- Store file metadata and storage location in the database.
- Apply appropriate access controls.
- Do not expose private PDF files through unrestricted public links.
- Validate file type and size.
- Keep print-request status separate from actual print completion.

The selected storage provider and configuration remain subject to the project architecture decisions.

### Kiosk devices

The Kiosk application communicates with local hardware through its local device integration layer.

The Backend API coordinates requests and records results, but it does not directly control a USB printer connected to the kiosk computer.

The device owner must document:
- Device type.
- Local integration method.
- Backend communication requirements.
- Device status format.
- Failure and reconnection behavior.

Do not assume a printer, camera, RFID reader or sensor exists until its hardware is confirmed.

## 12. Integration Testing

The Backend Foundation owner leads overall integration testing with the feature owners.

Required test categories:

- Successful request.
- Invalid request data.
- Unauthorized request.
- Forbidden operation.
- Missing resource.
- Duplicate request.
- Database failure.
- Repeated button submission.
- Network interruption.
- Reconnection and state recovery.
- Cross-application consistency.

The first major end-to-end milestone remains:

Student PDF upload -> Backend -> Kiosk -> Local printing -> Print result -> Dashboard.

The print result must only be recorded as successful after the kiosk reports confirmed execution.

## 13. Feature Handoff Checklist

Before handing over a feature, its owner must provide:

- [ ] Feature implementation.
- [ ] Backend module and related frontend work.
- [ ] API contract documentation.
- [ ] Request and response examples.
- [ ] Database changes and migrations, if any.
- [ ] Unit and integration test results.
- [ ] Error-handling behavior.
- [ ] Integration dependencies.
- [ ] Known limitations and unresolved decisions.

The receiving team must be able to understand and run the feature without guessing undocumented behavior.

## 14. Responsibilities

### Feature owners

- Implement assigned feature-specific frontend and backend components.
- Maintain their API contracts.
- Coordinate shared database changes.
- Test their own features.
- Fix issues found during integration.

### Backend Foundation owner

- Maintain shared backend infrastructure.
- Maintain common response and error conventions.
- Coordinate database and migration integration.
- Review shared architecture changes.
- Lead integration and end-to-end testing.
- Keep technical documentation up to date.

### Project team

- Agree on unresolved architecture decisions.
- Communicate breaking changes before implementation.
- Avoid duplicate work.
- Keep all applications aligned with the same backend contracts.

---

## 15. Open Decisions

The following are not finalized by this document:

1. API version prefix.
2. Final authentication and session strategy.
3. Role and permission matrix.
4. File storage provider.
5. Socket.IO event payload contracts.
6. Hosting and deployment environment.
7. GitHub branch protection and review rules.
8. Exact feature ownership and team assignments.

These decisions must be recorded when agreed upon.

**Core rule:** One product, one central Backend, one shared database, documented contracts, and coordinated integration.
