# UniHub - PDF Printing Workflow API Contract

**Status:** Draft for team review
**Workflow:** Student PDF Upload -> Backend -> Kiosk -> Local Printing -> Dashboard
**Backend:** NestJS
**Database:** PostgreSQL + Prisma
**Repository:** UniHub

This document defines the proposed API contract for the first major end-to-end workflow.

It follows `UniHub_Project_Plan_Arabic.docx`.

All routes, fields, and status values are proposals until reviewed and approved by the relevant feature owners.

---

## 1. Workflow Objective

Allow a student to upload a PDF from the Student App, retrieve it at an authorized kiosk, print it through the local printer, and view the final result in the Dashboard.

The Backend is responsible for:
- Receiving and validating the PDF.
- Saving file metadata and its private storage location.
- Creating a print request and tracking code.
- Validating kiosk access to the request.
- Managing print-job states.
- Recording the final printing result.
- Providing status information to the Student App and Dashboard.

The Kiosk application is responsible for communicating with the physical printer.

The Backend does not directly control a USB printer connected to the kiosk computer.

## 2. Main Workflow

### Step 1 - Student uploads a PDF

The Student App sends a PDF file to the Backend.

The Backend:
1. Authenticates the student.
2. Validates the uploaded file.
3. Stores the file in private storage.
4. Saves the file metadata and storage reference.
5. Creates a print request.
6. Creates an initial PrintJob linked to the request, with `PENDING` status.
7. Generates a request code and QR payload.
8. Returns the request information to the Student App.

Expected initial request status:

`READY`

### Step 2 - Student visits the Kiosk

The student scans the QR code or enters the request code manually.

The Kiosk sends the received code to the Backend.

The Backend verifies:
- The request exists.
- The request has not expired.
- The request has not already been completed or cancelled.
- The kiosk is authorized.
- The request is eligible for printing.
- An initial pending PrintJob exists for the request.

The Backend returns the information required for a preview.

It must not expose the private storage path or an unrestricted public file URL.

### Step 3 - Student confirms printing

After previewing the request and selecting the available print settings, the student confirms.

The Kiosk asks the Backend to claim the print job.

The Backend must atomically prevent two kiosks from claiming the same active job.

### Step 4 - Kiosk downloads and prints

The authorized Kiosk downloads the PDF through a protected Backend endpoint.

The Kiosk application:
1. Receives the file.
2. Passes the file to its local device integration layer.
3. Sends the print command to the connected printer.
4. Collects the actual execution result.

The physical printer is controlled locally by the Kiosk application, not directly by the Backend.

### Step 5 - Kiosk reports the result

The Kiosk reports whether the print operation succeeded or failed.

The Backend:
- Validates the report.
- Updates the print-job and request status.
- Records the result and timestamp.
- Makes the result available to the Dashboard.
- Publishes a realtime update if the realtime service is enabled.

A successful download or a queued print command must never be treated as proof of successful printing.

### Step 6 - Dashboard displays the result

The Dashboard retrieves print jobs from the Backend.

It displays:
- Request or tracking code.
- Print-job status.
- Kiosk identifier.
- Submission and completion times.
- Failure information when applicable.

Private PDF contents must not be exposed to users who do not have the required permission.

---

## 3. Proposed API Endpoints

These endpoints are proposed for review.

| Method | Proposed endpoint | Client | Purpose |
|---|---|---|---|
| POST | `/printing/requests` | Student App | Upload a PDF and create a request |
| GET | `/printing/requests/:requestId` | Student App | Retrieve the student's request status |
| POST | `/kiosk/print-requests/resolve` | Kiosk | Resolve a QR payload or manual request code |
| POST | `/kiosk/print-jobs/:jobId/claim` | Kiosk | Claim a job after confirmation |
| GET | `/kiosk/print-jobs/:jobId/file` | Kiosk | Download the protected PDF |
| POST | `/kiosk/print-jobs/:jobId/result` | Kiosk | Report the actual printing result |
| GET | `/dashboard/print-jobs` | Dashboard | List and filter print jobs |
| GET | `/dashboard/print-jobs/:jobId` | Dashboard | Retrieve print-job details |

The final global API prefix and versioning strategy are still open decisions.

---

## 4. API Request and Response Contracts

All examples below are illustrative.

Successful JSON responses use the existing global response wrapper:

    {
      "status": "success",
      "data": {},
      "timestamp": "..."
    }

Feature controllers must return the actual data, not another manually created wrapper.

### 4.1 Upload PDF

**Endpoint**

`POST /printing/requests`

**Authorization**

Authenticated Student.

**Content-Type**

`multipart/form-data`

**Proposed request fields**

| Field | Type | Description |
|---|---|---|
| file | PDF file | Selected document |
| options | Optional JSON | Agreed print settings, if supported |

A client-generated `Idempotency-Key` header is recommended to protect against duplicate request creation when the user retries after a network interruption.

**Example successful response data**

    {
      "requestId": "uuid",
      "requestCode": "PRINT-EXAMPLE",
      "qrPayload": "opaque-random-token",
      "status": "READY",
      "createdAt": "..."
    }

The QR payload should contain an opaque, unpredictable token rather than student details or a direct public file link.

The exact token lifetime and reuse policy must be agreed upon.

### 4.2 Student checks request status

**Endpoint**

`GET /printing/requests/:requestId`

**Authorization**

Authenticated Student who owns the request.

**Example response data**

    {
      "requestId": "uuid",
      "requestCode": "PRINT-EXAMPLE",
      "status": "READY",
      "createdAt": "...",
      "updatedAt": "..."
    }

A student must not be able to retrieve another student's private request.

### 4.3 Kiosk resolves a request

**Endpoint**

`POST /kiosk/print-requests/resolve`

**Authorization**

Authenticated and authorized Kiosk device.

**Proposed request body**

    {
      "qrPayload": "opaque-random-token"
    }

For manual entry, the request code may be sent instead.

The final implementation must validate the input and prevent unauthorized access.

**Example response data**

    {
      "requestId": "uuid",
      "jobId": "uuid",
      "requestCode": "PRINT-EXAMPLE",
      "status": "READY",
      "fileName": "document.pdf",
      "pageCount": 4,
      "availableOptions": []
    }

Only information needed for the kiosk preview should be returned.

The actual file is downloaded through the protected file endpoint after the job is claimed.

### 4.4 Kiosk claims a print job

**Endpoint**

`POST /kiosk/print-jobs/:jobId/claim`

**Authorization**

Authenticated and authorized Kiosk device.

A client-generated `Idempotency-Key` is recommended.

The Backend must perform the claim atomically.

If another kiosk has already claimed the active job, the request must be rejected with an appropriate conflict response.

**Example response data**

    {
      "jobId": "uuid",
      "status": "CLAIMED",
      "claimedAt": "...",
      "kioskId": "uuid"
    }

When the claim succeeds, the PrintJob changes from `PENDING` to `CLAIMED`, and the associated PrintRequest changes from `READY` to `IN_PROGRESS`.

### 4.5 Kiosk downloads the PDF

**Endpoint**

`GET /kiosk/print-jobs/:jobId/file`

**Authorization**

The kiosk must be authorized for the claimed job.

**Response**

- HTTP 200.
- `Content-Type: application/pdf`.
- Binary PDF content.

The controller should return a NestJS `StreamableFile` or use the approved file-stream mechanism.

The shared response interceptor automatically excludes `StreamableFile`.

Other raw stream responses must use `@SkipResponseTransform()` where appropriate.

The file endpoint must verify access every time it is called.

It must not expose the underlying storage path or unrestricted public storage URLs.

### 4.6 Kiosk reports the printing result

**Endpoint**

`POST /kiosk/print-jobs/:jobId/result`

**Authorization**

The kiosk that owns the claimed job.

**Proposed request body - success**

    {
      "status": "COMPLETED",
      "completedAt": "...",
      "printerIdentifier": "optional-device-id"
    }

**Proposed request body - failure**

    {
      "status": "FAILED",
      "completedAt": "...",
      "errorCode": "PRINTER_OFFLINE",
      "errorMessage": "Printer is unavailable"
    }

The final error codes and fields must be agreed with the Kiosk owner.

A client-generated `Idempotency-Key` is recommended.

Repeated reports with the same key and same payload must not create duplicate operations.

Conflicting reports must be handled safely.

**Example response data**

    {
      "jobId": "uuid",
      "status": "COMPLETED",
      "updatedAt": "..."
    }

The Backend must not mark a job as completed merely because:
- The PDF was downloaded.
- The Kiosk received the print command.
- The local application queued the command.

Completion requires a confirmed execution result from the Kiosk.

If the Kiosk loses its connection before reporting the result, the Backend must not invent success. A reconciliation mechanism is required before retrying a potentially printed job.

### 4.7 Dashboard lists print jobs

**Endpoint**

`GET /dashboard/print-jobs`

**Authorization**

Authenticated employee with the required dashboard permission.

**Proposed query parameters**

| Parameter | Purpose |
|---|---|
| status | Filter by job status |
| from | Start date |
| to | End date |
| page | Page number |
| limit | Page size |

**Example response data**

    {
      "items": [
        {
          "jobId": "uuid",
          "requestCode": "PRINT-EXAMPLE",
          "status": "COMPLETED",
          "kioskId": "uuid",
          "createdAt": "...",
          "completedAt": "..."
        }
      ],
      "pagination": {
        "page": 1,
        "limit": 20,
        "total": 1
      }
    }

The Dashboard must display backend-confirmed statuses rather than assuming success from frontend actions.

---

## 5. Proposed Status Lifecycle

The status model must be reviewed by the Printing and Kiosk owners before implementation.

### Print Request

| Status | Meaning |
|---|---|
| READY | Upload accepted and request is available for kiosk use |
| IN_PROGRESS | A print job is being processed |
| COMPLETED | Printing result was confirmed successfully |
| FAILED | Printing failed and the result was recorded |
| EXPIRED | Request is no longer valid |
| CANCELLED | Request was cancelled |

### Print Job

| Status | Meaning |
|---|---|
| PENDING | Job created and waiting for kiosk confirmation |
| CLAIMED | A kiosk has claimed the job |
| COMPLETED | Kiosk reported confirmed success |
| FAILED | Kiosk reported a printing failure |
| EXPIRED | The unclaimed job was invalidated because its request expired |
| CANCELLED | The unclaimed job was cancelled with its request |
| UNKNOWN | Result could not be confirmed and requires reconciliation |

### Status Transition Rules

The following transitions are proposed:

1. Upload accepted: PrintRequest = READY, PrintJob = PENDING.
2. Kiosk claim succeeds: PrintRequest = IN_PROGRESS, PrintJob = CLAIMED.
3. Printing succeeds: PrintRequest = COMPLETED, PrintJob = COMPLETED.
4. Printing fails with a confirmed result: PrintRequest = FAILED, PrintJob = FAILED.
5. Request expires before the job is claimed: PrintRequest = EXPIRED, PrintJob = EXPIRED.
6. Request is cancelled before the job is claimed: PrintRequest = CANCELLED, PrintJob = CANCELLED.

Additional rules:

- A job in UNKNOWN must not be treated as successful or automatically reassigned. Its request remains IN_PROGRESS until reconciliation determines the outcome.
- Expiration or cancellation after a job has been claimed requires an agreed recovery policy. Do not automatically release or reassign a job because printing may already have occurred.
- Retrying a failed or uncertain print operation requires an explicit policy to prevent duplicate physical printing.
- Terminal jobs cannot be claimed again.
- The exact transition rules, timeout values, and retry policy require agreement.

---

## 6. Proposed Data Model

The project plan identifies these proposed entities:

- `PrintRequests`
- `PrintJobs`

The current database schema does not yet include these entities.

Suggested responsibilities:

### PrintRequest

Stores:
- Request ID.
- Student reference.
- Unique request code.
- QR token hash or secure token reference.
- Private file storage reference.
- Original file name.
- File size.
- File content type.
- File hash, if approved.
- Request status.
- Expiration time.
- Created and updated timestamps.

### PrintJob

An initial PrintJob is created when the upload request is accepted. It starts with `PENDING` status.

Stores:
- Job ID.
- Print request reference.
- Kiosk reference.
- Job status.
- Claim time.
- Print start time, if available.
- Completion or failure time.
- Result details.
- Idempotency reference, where appropriate.

These fields are proposals, not an approved Prisma schema.

The Printing owner must coordinate all database changes with the Backend Foundation owner before generating migrations.

---

## 7. File Storage and Upload Security

Mandatory considerations:

- PDF files must be stored privately.
- The database stores file metadata and the storage reference, not unrestricted public access.
- Validate the actual file content, not only the submitted filename or MIME type.
- Enforce an agreed maximum file size.
- Reject unsupported or invalid files.
- Generate safe storage names instead of trusting user-provided paths.
- Restrict file retrieval to the request owner or authorized kiosk workflow.
- Avoid exposing file contents in logs.
- Apply an agreed retention and deletion policy.

The following decisions remain open:

1. Storage provider and development storage strategy.
2. Maximum PDF size.
3. Maximum page count, if required.
4. Whether malware scanning is available and required.
5. File retention period.
6. Supported print settings and printer capabilities.

Do not assume these values without team approval.

---

## 8. Authorization and Ownership

Every operation must verify both identity and access rights.

| Operation | Required access |
|---|---|
| Upload PDF | Authenticated Student |
| View own request | Request-owning Student |
| Resolve request | Authenticated and authorized Kiosk |
| Claim job | Authorized Kiosk |
| Download PDF | Kiosk authorized for the claimed job |
| Report result | Kiosk that owns the claimed job |
| View dashboard jobs | Authorized employee |

The authentication mechanism for Kiosk devices is still an open decision.

Do not expose private file access through a public endpoint.

---

## 9. Realtime Dashboard Update

The project plan proposes this event:

`print.job.updated`

**Proposed payload**

    {
      "jobId": "uuid",
      "requestCode": "PRINT-EXAMPLE",
      "status": "COMPLETED",
      "kioskId": "uuid",
      "updatedAt": "..."
    }

The payload must not contain:
- PDF file content.
- Private storage paths.
- Access tokens.
- Sensitive student information that the subscriber is not authorized to see.

The Dashboard should use REST to retrieve the current authoritative job state.

Realtime events notify connected clients that something changed. They are not the only source of truth.

Socket.IO authentication, room strategy, and exact payload contracts must be agreed before implementation.

---

## 10. Error Scenarios

The feature owners must define and test safe responses for:

| Scenario | Expected behavior |
|---|---|
| Invalid file | Reject upload and return a clear validation error |
| File too large | Reject upload |
| Upload interrupted | Do not create a false successful request |
| Unknown request code | Return a safe not-found response |
| Expired request | Reject the print attempt |
| Reused QR token | Apply the agreed one-time or reuse policy |
| Two kiosks claim one job | Only one valid claim succeeds |
| Unauthorized kiosk | Reject access |
| PDF download fails | Do not start printing |
| Printer offline | Report a failed print result |
| Kiosk disconnects during printing | Do not assume success |
| Duplicate result submission | Handle idempotently |
| Dashboard access denied | Reject unauthorized access |

All errors must use the existing global `HttpExceptionFilter`.

---

## 11. Feature Ownership and Responsibilities

### Student App owner

- PDF selection UI.
- Upload request integration.
- Upload progress and error handling.
- Display request code and QR.
- Display current request status.

### Printing Backend owner

- Printing module and APIs.
- File validation and storage integration.
- Print request and job lifecycle.
- Authorization checks.
- Database models and migrations, coordinated with the foundation owner.
- Idempotency and safe state transitions.
- Backend tests and API documentation.

### Kiosk owner

- QR or manual code input.
- Request resolution.
- Preview and confirmation UI.
- Secure PDF download.
- Local printer integration.
- Reporting actual print results.
- Handling printer and network failures.

### Dashboard owner

- Print jobs list and details.
- Status display.
- Filtering and pagination.
- Realtime updates where available.
- Permission-aware data display.

### Backend Foundation owner

- Maintain shared NestJS and Prisma infrastructure.
- Review shared schema and migrations.
- Review API response and error consistency.
- Coordinate integration dependencies.
- Lead end-to-end testing.
- Avoid implementing feature-specific work assigned to other owners.

The exact names and task allocation remain subject to the team's agreed ownership plan.

---

## 12. Acceptance Tests

The workflow is not complete until the team tests:

### Upload
- Valid PDF upload.
- Invalid file upload.
- File exceeding the agreed limit.
- Duplicate upload retry.
- Student attempting to access another student's request.

### Kiosk
- Valid QR scan.
- Valid manual code.
- Unknown or expired request.
- Reused request token.
- Unauthorized kiosk.
- Two kiosks attempting to claim the same job.

### Printing
- Successful local print.
- Printer offline.
- Printer error.
- PDF download failure.
- Kiosk disconnects during printing.
- Duplicate result submission.
- Result cannot be confirmed.

### Dashboard
- Correct job status.
- Correct request and tracking code.
- Failed jobs appear as failed.
- Unauthorized employee cannot view restricted data.
- Realtime update and REST refresh remain consistent.

### End-to-End

A real test must demonstrate:

1. Student uploads a PDF.
2. Backend stores the file privately and creates a request.
3. Student receives a request code and QR.
4. Kiosk resolves and claims the request.
5. Kiosk downloads the protected file.
6. Local printer executes the print.
7. Kiosk reports the actual result.
8. Backend stores the final status.
9. Dashboard displays the confirmed result.

Only after this flow succeeds should the team mark the first End-to-End milestone complete.

---

## 13. Open Decisions Before Implementation

The following must be agreed upon:

1. File storage provider.
2. Maximum file size and page count.
3. QR payload format, lifetime, and reuse policy.
4. Kiosk device authentication.
5. Print settings supported by the actual printer.
6. Exact request and job status transitions.
7. Timeout and reconciliation strategy.
8. File retention and deletion policy.
9. Realtime authentication and event delivery.
10. Final endpoint naming and API version prefix.

**Core rule:** A print request is not a successful print until the Kiosk reports a confirmed execution result and the Backend records it.
