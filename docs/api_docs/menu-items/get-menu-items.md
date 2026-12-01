# Menu Items API

## Get Menu Items

Get the list of menu items. Supports searching, filtering and sorting.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/menu-items?search={search}&group_id={group_id}&status={status}&sort={sort}` |

Example base URL: `http://localhost:5000`

### Path Params

None.

### Query Params

| Param | Type | Required | Description |
|---|---|---|---|
| `search` | string | No | Search keyword, e.g. `ga` |
| `group_id` | integer | No | Return only items in this menu group |
| `status` | string | No | Return only items with this status, e.g. `DANG_BAN` |
| `sort` | string | No | Sort field, e.g. `name` |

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
    "name": "Phở bò tái",
    "price": 55000,
    "status": "DANG_BAN",
    "group_ids": [
      1
    ],
    "side_item_ids": [
      5,
      6
    ]
  }
]
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Menu item ID |
| `name` | string | Menu item name |
| `price` | integer | List price of the item |
| `status` | string | Sale status, e.g. `DANG_BAN` |
| `group_ids` | array of integer | IDs of the menu groups the item belongs to (at least one) |
| `side_item_ids` | array of integer | IDs of the menu items that can be chosen as side dishes of this item. Empty if the item has no side dishes |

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
