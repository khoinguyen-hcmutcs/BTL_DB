# Tables API

## Update Table

Update a table, including the area it belongs to. Only managers can set up tables. The service status follows from orders and payments and cannot be set.

### Endpoint

| Method | URL |
|---|---|
| `PATCH` | `{BASE_URL}/api/tables/{id}` |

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
| `Content-Type` | `application/json` | Yes | Request body format |
| `Accept` | `application/json` | No | Response format |

**Body**

| Field | Type | Required | Description |
|---|---|---|---|
| `name` | string | Yes | Table name |
| `area_id` | integer | Yes | ID of the area the table belongs to. A table belongs to exactly one area |

**Example**

```json
{
  "name": "Bàn 01",
  "area_id": 1
}
```

### Response

#### 200 OK — Success

**Headers**

| Header | Value |
|---|---|
| `Content-Type` | `application/json` |

Returns the table after the update.

```json
{
  "id": 1,
  "name": "Bàn 01",
  "area_id": 1,
  "status": "TRONG"
}
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Table ID |
| `name` | string | Table name |
| `area_id` | integer | ID of the area the table belongs to |
| `status` | string | Service status of the table, e.g. `TRONG`. Derived by the system from the orders and payments of the table, read-only |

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
| `400` | The data is invalid, or the area does not exist | `"Invalid table data"` |
| `403` | The user is not a manager | `"Permission denied"` |
| `404` | The table does not exist | `"Table not found"` |
| `500` | Unexpected server error | `"Internal server error"` |
