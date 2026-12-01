# Shifts API

## Close Shift

Close a work shift. The closing time is set by the server and is after the opening time. A closed shift cannot receive new orders or payments.

### Endpoint

| Method | URL |
|---|---|
| `POST` | `{BASE_URL}/api/shifts/{id}/close` |

Example base URL: `http://localhost:5000`

### Path Params

| Param | Type | Required | Description |
|---|---|---|---|
| `id` | integer | Yes | ID of the shift |

### Query Params

None.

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
{
  "id": 1,
  "status": "DA_DONG",
  "closed_at": "2026-11-23T16:00:00+07:00",
  "approved_by": null
}
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Shift ID |
| `status` | string | Shift status: `DANG_MO` (open) or `DA_DONG` (closed) |
| `closed_at` | string \| null | Time the shift was closed, `null` while the shift is open |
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
| `404` | The shift does not exist | `"Shift not found"` |
| `409` | The shift is not in a state that allows this action | `"Shift cannot be closed"` |
| `500` | Unexpected server error | `"Internal server error"` |
