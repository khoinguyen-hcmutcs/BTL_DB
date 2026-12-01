# Employees API

## Create Employee

Add a new employee or manager. The server assigns the employee ID and stores only a one-way hash of the password, which is never returned.

### Endpoint

| Method | URL |
|---|---|
| `POST` | `{BASE_URL}/api/employees` |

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
| `last_name` | string | Yes | Last name (including middle name) |
| `first_name` | string | Yes | First name |
| `password` | string | Yes | Password |
| `hired_at` | string | Yes | Hire date, `YYYY-MM-DD` |
| `phone_numbers` | array of string | No | Phone numbers |
| `role` | string | No | `NHAN_VIEN` (default) or `QUAN_LY` |
| `management_level` | string | Managers only | Management level. Required when `role` is `QUAN_LY` |

**Example**

```json
{
  "last_name": "Nguyễn Văn",
  "first_name": "An",
  "password": "secret123",
  "hired_at": "2026-01-10",
  "phone_numbers": [
    "0901234567"
  ],
  "role": "NHAN_VIEN"
}
```

### Response

#### 201 Created — Success

**Headers**

| Header | Value |
|---|---|
| `Content-Type` | `application/json` |

Returns the new employee.

```json
{
  "id": 1,
  "last_name": "Nguyễn Văn",
  "first_name": "An",
  "hired_at": "2026-01-10",
  "phone_numbers": [
    "0901234567"
  ],
  "role": "NHAN_VIEN",
  "management_level": null
}
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Employee ID. Also the login ID |
| `last_name` | string | Last name (including middle name) |
| `first_name` | string | First name |
| `hired_at` | string | Hire date, `YYYY-MM-DD` |
| `phone_numbers` | array of string | Phone numbers. An employee can have several |
| `role` | string | `NHAN_VIEN` (sales staff) or `QUAN_LY` (manager). A manager can do everything a staff member can |
| `management_level` | string \| null | Management level of a manager, e.g. owner or shift manager. `null` for staff |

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
| `400` | The data is invalid, for example a manager without a management level | `"Invalid employee data"` |
| `403` | The user is not a manager | `"Permission denied"` |
| `500` | Unexpected server error | `"Internal server error"` |
