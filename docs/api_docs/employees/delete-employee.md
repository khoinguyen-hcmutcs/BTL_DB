# Employees API

## Delete Employee

Delete an employee, only if the employee is not referenced elsewhere.

### Endpoint

| Method | URL |
|---|---|
| `DELETE` | `{BASE_URL}/api/employees/{id}` |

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

#### 204 No Content — Success

The employee is deleted. The response has no body.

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
| `403` | The user is not a manager | `"Permission denied"` |
| `404` | The employee does not exist | `"Employee not found"` |
| `409` | The employee is still referenced by an order, a shift or an area | `"Employee is still referenced"` |
| `500` | Unexpected server error | `"Internal server error"` |
