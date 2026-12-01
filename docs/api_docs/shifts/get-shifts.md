# Shifts API

## Get Shifts

Get the list of shifts, optionally filtered by status. Also used to list the open shifts to choose from when creating an order.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/shifts?status={status}` |

Example base URL: `http://localhost:5000`

### Path Params

None.

### Query Params

| Param | Type | Required | Description |
|---|---|---|---|
| `status` | string | No | Return only shifts with this status, e.g. `DANG_MO` |

### Request

**Headers**

| Header | Value | Required | Description |
|---|---|---|---|
| `Cookie` | Session cookie | Yes | Session started by Login. Sent automatically by the browser |
| `Accept` | `application/json` | No | Response format |

**Body**

None.

### Response

#### 200 OK — Success

**Headers**

| Header | Value |
|---|---|
| `Content-Type` | `application/json` |

```json
[
  {
    "id": 1,
    "employee_id": 1,
    "opened_at": "2026-11-23T08:00:00+07:00",
    "closed_at": null,
    "opening_cash": 200000,
    "status": "DANG_MO",
    "approved_by": null
  }
]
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
| `500` | Unexpected server error | `"Internal server error"` |
