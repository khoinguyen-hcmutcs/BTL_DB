# Menu Groups API

## Delete Menu Group

Delete a menu group. Only managers can set up the menu.

### Endpoint

| Method | URL |
|---|---|
| `DELETE` | `{BASE_URL}/api/menu-groups/{id}` |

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
| `Accept` | `application/json` | No | Response format |

**Body**

None.

### Response

#### 204 No Content — Success

The menu group is deleted. The response has no body.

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
| `404` | The menu group does not exist | `"Menu group not found"` |
| `409` | The group is the only group of at least one menu item, because every item must belong to at least one group | `"Menu group is still in use"` |
| `500` | Unexpected server error | `"Internal server error"` |
