# Tables API

## Get Tables

Get the tables of an area.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/tables?area_id={area_id}` |

Example base URL: `http://localhost:5000`

### Path Params

None.

### Query Params

| Param | Type | Required | Description |
|---|---|---|---|
| `area_id` | integer | No | Return only the tables of this area |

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
[
  {
    "id": 1,
    "name": "Bàn 01",
    "area_id": 1,
    "status": "TRONG"
  }
]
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
| `500` | Unexpected server error | `"Internal server error"` |
