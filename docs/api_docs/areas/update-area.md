# Areas API

## Update Area

Update an area. Only managers can set up areas.

### Endpoint

| Method | URL |
|---|---|
| `PATCH` | `{BASE_URL}/api/areas/{id}` |

Example base URL: `http://localhost:5000`

### Path Params

| Param | Type | Required | Description |
|---|---|---|---|
| `id` | integer | Yes | ID of the area |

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
| `name` | string | Yes | Area name |
| `manager_id` | integer | Yes | ID of the manager in charge. Every area must have exactly one manager |
| `is_virtual` | boolean | No | `true` to create a virtual area for online orders. Defaults to `false` |

**Example**

```json
{
  "name": "Tầng trệt",
  "manager_id": 2,
  "is_virtual": false
}
```

### Response

#### 200 OK — Success

**Headers**

| Header | Value |
|---|---|
| `Content-Type` | `application/json` |

Returns the area after the update.

```json
{
  "id": 1,
  "name": "Tầng trệt",
  "manager_id": 2,
  "is_virtual": false,
  "table_count": 10
}
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Area ID |
| `name` | string | Area name |
| `manager_id` | integer | ID of the manager in charge of the area (from Get Managers) |
| `is_virtual` | boolean | `true` for a virtual area, created by a manager to keep online orders apart from the real areas of the restaurant |
| `table_count` | integer | Number of tables in the area. A derived value computed from the tables, read-only |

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
| `400` | The data is invalid, or `manager_id` is not a manager | `"Invalid area data"` |
| `403` | The user is not a manager | `"Permission denied"` |
| `404` | The area does not exist | `"Area not found"` |
| `500` | Unexpected server error | `"Internal server error"` |
