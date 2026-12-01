# Tables API

## Delete Table

Delete a table. Only managers can set up tables.

### Endpoint

| Method | URL |
|---|---|
| `DELETE` | `{BASE_URL}/api/tables/{id}` |

Example base URL: `http://localhost:5000`

### Path Params

| Param | Type | Required | Description |
|---|---|---|---|
| `id` | integer | Yes | ID of the table |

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

The table is deleted. The response has no body.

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
| `404` | The table does not exist | `"Table not found"` |
| `409` | The table is referenced by orders | `"Table is still in use"` |
| `500` | Unexpected server error | `"Internal server error"` |
