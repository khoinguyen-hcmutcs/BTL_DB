# Reports API

## Get Shift Revenue

Get the revenue of one shift: the total of the payments of the invoices of the orders in the shift. Managers only.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/reports/shift-revenue?shift_id={shift_id}` |

Example base URL: `http://localhost:5000`

### Path Params

None.

### Query Params

| Param | Type | Required | Description |
|---|---|---|---|
| `shift_id` | integer | Yes | ID of the shift |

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
  "shift_id": 1,
  "revenue": 1850000
}
```

| Field | Type | Description |
|---|---|---|
| `shift_id` | integer | Shift ID |
| `revenue` | integer | Revenue of the shift |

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
| `400` | The shift ID is missing | `"shift_id is required"` |
| `403` | The user is not a manager | `"Permission denied"` |
| `404` | The shift does not exist | `"Shift not found"` |
| `500` | Unexpected server error | `"Internal server error"` |
