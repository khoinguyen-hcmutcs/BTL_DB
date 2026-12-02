# Menu Items API

## Update Menu Item

Update a menu item. Only managers can set up the menu.

### Endpoint

| Method | URL |
|---|---|
| `PATCH` | `{BASE_URL}/api/menu-items/{id}` |

Example base URL: `http://localhost:5000`

### Path Params

| Param | Type | Required | Description |
|---|---|---|---|
| `id` | integer | Yes | ID of the menu item |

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
| `name` | string | Yes | Menu item name |
| `price` | integer | Yes | List price of the item, not negative |
| `status` | string | Yes | Sale status, e.g. `DANG_BAN` |
| `group_ids` | array of integer | Yes | IDs of the menu groups the item belongs to. Must contain at least one group |
| `is_side_dish` | boolean | No | `true` to make the item a side dish, hidden from the main menu. Defaults to `false` |
| `side_item_ids` | array of integer | No | IDs of the side dishes (items with `is_side_dish` = `true`) to offer when this item is selected. An item cannot be its own side dish. A side dish can be attached to many items |

**Example**

```json
{
  "name": "Phở bò tái",
  "price": 55000,
  "status": "DANG_BAN",
  "group_ids": [
    1,
    3
  ],
  "is_side_dish": false,
  "side_item_ids": [
    5,
    6
  ]
}
```

### Response

#### 200 OK — Success

**Headers**

| Header | Value |
|---|---|
| `Content-Type` | `application/json` |

Returns the menu item after the update.

```json
{
  "id": 1,
  "name": "Phở bò tái",
  "price": 55000,
  "status": "DANG_BAN",
  "group_ids": [
    1,
    3
  ],
  "is_side_dish": false,
  "side_item_ids": [
    5,
    6
  ]
}
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Menu item ID |
| `name` | string | Menu item name |
| `price` | integer | List price of the item |
| `status` | string | Sale status, e.g. `DANG_BAN` |
| `group_ids` | array of integer | IDs of the menu groups the item belongs to (at least one) |
| `is_side_dish` | boolean | `true` for a side dish: a regular menu item that is hidden from the main menu and offered only when an item it is attached to is selected |
| `side_item_ids` | array of integer | IDs of the side dishes attached to this item, offered as options when this item is selected. Empty if there are none |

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
| `400` | The data is invalid: negative price, no menu group, an unknown group, a `side_item_ids` entry that is not a side dish, or an item set as its own side dish | `"Invalid menu item data"` |
| `403` | The user is not a manager | `"Permission denied"` |
| `404` | The menu item does not exist | `"Menu item not found"` |
| `500` | Unexpected server error | `"Internal server error"` |
