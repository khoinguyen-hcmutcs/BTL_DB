# Menu Groups API

## Update Menu Group

Rename a menu group. Only managers can set up the menu.

### Endpoint

| Method | URL |
|---|---|
| `PATCH` | `{BASE_URL}/api/menu-groups/{id}` |

Example base URL: `http://localhost:5000`

### Path Params

| Param | Type | Required | Description |
|---|---|---|---|
| `id` | integer | Yes | ID of the menu group |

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
| `name` | string | Yes | Menu group name |

**Example**

```json
{
  "name": "Món chính"
}
```

### Response

#### 200 OK — Success

**Headers**

| Header | Value |
|---|---|
| `Content-Type` | `application/json` |

Returns the menu group after the update.

```json
{
  "id": 1,
  "name": "Món chính"
}
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Menu group ID |
| `name` | string | Menu group name |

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
| `400` | The data is invalid | `"name is required"` |
| `403` | The user is not a manager | `"Permission denied"` |
| `404` | The menu group does not exist | `"Menu group not found"` |
| `500` | Unexpected server error | `"Internal server error"` |
