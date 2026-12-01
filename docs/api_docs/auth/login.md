# Auth API

## Login

Authenticate an employee by employee ID and password and start a session. The password is checked against the stored one-way hash.

### Endpoint

| Method | URL |
|---|---|
| `POST` | `{BASE_URL}/api/auth/login` |

Example base URL: `http://localhost:5000`

### Path Params

None.

### Query Params

None.

### Request

**Headers**

| Header | Value | Required | Description |
|---|---|---|---|
| `Content-Type` | `application/json` | Yes | Request body format |
| `Accept` | `application/json` | No | Response format |

**Body**

| Field | Type | Required | Description |
|---|---|---|---|
| `employee_id` | integer | Yes | Employee ID |
| `password` | string | Yes | Password |

**Example**

```json
{
  "employee_id": 1,
  "password": "secret123"
}
```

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
| `400` | Data is missing or has an invalid format | `"employee_id is required"` |
| `401` | Wrong employee ID or password | `"Invalid employee ID or password"` |
| `500` | Unexpected server error | `"Internal server error"` |
