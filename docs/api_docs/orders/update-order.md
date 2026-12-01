# Orders API

## Update Order

Edit the note and the quantities of an order that is being served (`DANG_PHUC_VU`), before payment is confirmed. Only the note and the quantities of lines already in the order can be edited.

### Endpoint

| Method | URL |
|---|---|
| `PATCH` | `{BASE_URL}/api/orders/{id}` |

Example base URL: `http://localhost:5000`

### Path Params

| Param | Type | Required | Description |
|---|---|---|---|
| `id` | integer | Yes | ID of the order |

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
| `note` | string | No | Order note |
| `items` | array of object | No | Quantities to change |
| `items[].menu_item_id` | integer | Yes | ID of a menu item already in the order |
| `items[].quantity` | integer | Yes | New quantity, greater than 0 |
| `side_items` | array of object | No | Side-dish quantities to change |
| `side_items[].line_no` | integer | Yes | Sequence number of a side-dish line already in the order |
| `side_items[].quantity` | integer | Yes | New quantity, greater than 0 |

**Example**

```json
{
  "note": "Không hành",
  "items": [
    {
      "menu_item_id": 1,
      "quantity": 3
    }
  ]
}
```

### Response

#### 200 OK — Success

**Headers**

| Header | Value |
|---|---|
| `Content-Type` | `application/json` |

Returns the updated order.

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
  "note": "Không hành",
  "created_at": "2026-11-23T09:00:00+07:00",
  "items": [
    {
      "menu_item_id": 1,
      "quantity": 3,
      "unit_price": 55000
    }
  ],
  "side_items": [
    {
      "line_no": 1,
      "side_item_id": 5,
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
| `items` | array of object | Ordered menu items |
| `items[].menu_item_id` | integer | ID of the menu item |
| `items[].quantity` | integer | Quantity ordered, greater than 0 |
| `items[].unit_price` | integer | Unit price of the item in this order |
| `side_items` | array of object | Side-dish lines of the order |
| `side_items[].line_no` | integer | Sequence number of the line within the order |
| `side_items[].side_item_id` | integer | ID of the side-dish menu item |
| `side_items[].quantity` | integer | Quantity, greater than 0 |
| `side_items[].unit_price` | integer | Unit price of the side dish in this order |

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
| `400` | The data is invalid: a quantity not greater than 0, or a line that is not in the order | `"quantity must be greater than 0"` |
| `404` | The order does not exist | `"Order not found"` |
| `409` | The order can no longer be edited: it is already paid, or its shift is closed | `"Order can no longer be edited"` |
| `500` | Unexpected server error | `"Internal server error"` |
