# Shifts API

## Open Shift

The logged-in employee opens a work shift. The opening time is set by the server. An employee cannot have two open shifts at the same time.

### Endpoint

| Method | URL |
|---|---|
| `POST` | `{BASE_URL}/api/shifts` |

Example base URL: `http://localhost:5000`

### Path Params

None.

### Query Params

None.

### Request

**Headers**

| Header | Value | Required | Description |
|---|---|---|---|
| `Cookie` | Session cookie | Yes | Session started by Login. Sent automatically by the browser |
| `Content-Type` | `application/json` | Yes | Request body format |
| `Accept` | `application/json` | No | Response format |

**Body**

| Field | Type | Required | Description |
|---|---|---|---|
| `opening_cash` | integer | Yes | Cash in the drawer at the start of the shift |

**Example**

```json
{
  "opening_cash": 200000
}
```

### Response

#### 201 Created — Success

**Headers**

| Header | Value |
|---|---|
| `Content-Type` | `application/json` |

```json
{
  "id": 1,
  "employee_id": 1,
  "opened_at": "2026-11-23T08:00:00+07:00",
  "closed_at": null,
  "opening_cash": 200000,
  "status": "DANG_MO",
  "approved_by": null
}
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Shift ID |
| `employee_id` | integer | ID of the employee who opened the shift |
| `opened_at` | string | Time the shift was opened, ISO 8601 |
| `closed_at` | string \| null | Time the shift was closed, `null` while the shift is open |
| `opening_cash` | integer | Cash in the drawer when the shift was opened |
| `status` | string | Shift status: `DANG_MO` (open) or `DA_DONG` (closed) |
| `approved_by` | integer \| null | ID of the manager who approved the closed shift, `null` if not yet approved |

#### Error Responses

The HTTP status code tells the client what kind of error it is, so the body has only one field.

```json
{
  "message": "string"
}
```

| Field | Type | Description |
|---|---|---|
| `message` | string | Human-readable reason, safe to show to the user |

| Status | When | Example `message` |
|---|---|---|
| `400` | The opening cash amount is invalid | `"opening_cash is invalid"` |
| `409` | The employee already has an open shift | `"Employee already has an open shift"` |
| `500` | Unexpected server error | `"Internal server error"` |
