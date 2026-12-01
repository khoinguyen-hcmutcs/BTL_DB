# Employees API

## Get Employee

Get the information of one employee, with the same shape as in the list.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/employees/{id}` |

Example base URL: `http://localhost:5000`

### Path Params

| Param | Type | Required | Description |
|---|---|---|---|
| `id` | integer | Yes | ID of the employee |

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
| `404` | The employee does not exist | `"Employee not found"` |
| `500` | Unexpected server error | `"Internal server error"` |
