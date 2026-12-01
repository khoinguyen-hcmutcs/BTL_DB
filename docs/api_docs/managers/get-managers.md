# Managers API

## Get Managers

Get the list of managers to choose from (for example as the manager of an area).

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/managers` |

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
    "id": 2,
    "last_name": "Trần Thị",
    "first_name": "Bình",
    "management_level": "Quản lý ca"
  }
]
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Manager ID (same as the employee ID) |
| `last_name` | string | Last name (including middle name) |
| `first_name` | string | First name |
| `management_level` | string | Management level, e.g. owner or shift manager |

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
