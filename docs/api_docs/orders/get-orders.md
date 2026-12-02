# Orders API

## Get Orders

Get the list of orders, optionally filtered by status.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/orders?status={status}` |

Example base URL: `http://localhost:5000`

### Path Params

None.

### Query Params

| Param | Type | Required | Description |
|---|---|---|---|
| `status` | string | No | Return only orders with this status, e.g. `DANG_PHUC_VU` |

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
]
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
| `500` | Unexpected server error | `"Internal server error"` |
