# Orders API

## Create Order

Create an order in a shift. The logged-in employee is recorded as the creator, and the creation time is set by the server. An order has at least one table and at least one menu item, and it can have several tables. A table cannot belong to two independent orders that are being served at the same time. Side dishes are ordered as regular lines of `items`, and each side dish must be attached to another item in the order. The server sets the unit price of every line from the item's list price.

### Endpoint

| Method | URL |
|---|---|
| `POST` | `{BASE_URL}/api/orders` |

Example base URL: `http://localhost:5000`

### Path Params

None.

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
| `shift_id` | integer | Yes | ID of an open shift (from Get Shifts with `status=DANG_MO`) |
| `table_ids` | array of integer | Yes | IDs of the tables of the order. At least one |
| `note` | string | No | Order note |
| `items` | array of object | Yes | Ordered menu items, side dishes included. At least one. An item appears at most once |
| `items[].menu_item_id` | integer | Yes | ID of the menu item. A side dish must be attached to another item in the order |
| `items[].quantity` | integer | Yes | Quantity, greater than 0 |

**Example**

```json
{
  "shift_id": 1,
  "table_ids": [
    1,
    2
  ],
  "note": "Ít hành",
  "items": [
    {
      "menu_item_id": 1,
      "quantity": 2
    },
    {
      "menu_item_id": 5,
      "quantity": 2
    }
  ]
}
```

### Response

#### 201 Created — Success

**Headers**

| Header | Value |
|---|---|
| `Content-Type` | `application/json` |

Returns the new order.

```json
{
  "id": 101,
  "shift_id": 1,
  "employee_id": 1,
  "table_ids": [
    1,
    2
  ],
  "status": "DANG_PHUC_VU",
  "note": "Ít hành",
  "created_at": "2026-11-23T09:00:00+07:00",
  "items": [
    {
      "menu_item_id": 1,
      "quantity": 2,
      "unit_price": 55000
    },
    {
      "menu_item_id": 5,
      "quantity": 2,
      "unit_price": 5000
    }
  ]
}
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Order ID |
| `shift_id` | integer | ID of the shift the order belongs to |
| `employee_id` | integer | ID of the employee who created the order |
| `table_ids` | array of integer | IDs of the tables of the order |
| `status` | string | Order status, e.g. `DANG_PHUC_VU` |
| `note` | string | Order note |
| `created_at` | string | Time the order was created, ISO 8601 |
| `items` | array of object | Order lines: the ordered menu items, side dishes included |
| `items[].menu_item_id` | integer | ID of the menu item |
| `items[].quantity` | integer | Quantity ordered, greater than 0 |
| `items[].unit_price` | integer | Unit price of the item in this order |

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
| `400` | The data is invalid: no table or no menu item, an item listed twice, a quantity not greater than 0, or a side dish that is not attached to another ordered item | `"items must not be empty"` |
| `404` | The shift, a table or a menu item does not exist | `"Table not found"` |
| `409` | The shift is closed, or a table already belongs to another order that is being served | `"Table is already in use"` |
| `500` | Unexpected server error | `"Internal server error"` |
