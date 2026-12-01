# Reports API

## Get Revenue

Get the revenue by day within a date range, calculated from the payments. Managers only.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/reports/revenue?from={from}&to={to}` |

Example base URL: `http://localhost:5000`

### Path Params

None.

### Query Params

| Param | Type | Required | Description |
|---|---|---|---|
| `from` | string | Yes | Start date, `YYYY-MM-DD` |
| `to` | string | Yes | End date, `YYYY-MM-DD` |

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
    "date": "2026-11-22",
    "revenue": 1350000
  },
  {
    "date": "2026-11-23",
    "revenue": 1850000
  }
]
```

| Field | Type | Description |
|---|---|---|
| `date` | string | Date, `YYYY-MM-DD` |
| `revenue` | integer | Revenue of that day |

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
| `400` | The date range is missing or invalid | `"Invalid date range"` |
| `403` | The user is not a manager | `"Permission denied"` |
| `500` | Unexpected server error | `"Internal server error"` |
