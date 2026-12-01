# Auth API

## Get Current User

Get the information of the logged-in employee. The response has the same shape as Login.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/auth/me` |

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
{
  "employee_id": 1,
  "last_name": "Nguyễn Văn",
  "first_name": "An",
  "role": "NHAN_VIEN"
}
```

| Field | Type | Description |
|---|---|---|
| `employee_id` | integer | ID of the logged-in employee |
| `last_name` | string | Last name (including middle name), the first part of the full name |
| `first_name` | string | First name, the second part of the full name |
| `role` | string | Account type: `NHAN_VIEN` (sales staff) or `QUAN_LY` (manager) |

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
| `401` | The user is not logged in | `"Not logged in"` |
| `500` | Unexpected server error | `"Internal server error"` |
