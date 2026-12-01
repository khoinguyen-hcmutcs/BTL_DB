# Areas API

## Get Areas

Get the list of areas, optionally only the real or only the virtual ones.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/areas?is_virtual={is_virtual}` |

Example base URL: `http://localhost:5000`

### Path Params

None.

### Query Params

| Param | Type | Required | Description |
|---|---|---|---|
| `is_virtual` | boolean | No | `true` for virtual areas only, `false` for real areas only |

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
    "name": "Tầng trệt",
    "manager_id": 2,
    "is_virtual": false,
    "table_count": 10
  }
]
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
| `500` | Unexpected server error | `"Internal server error"` |
