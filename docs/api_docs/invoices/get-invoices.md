# Invoices API

## Get Invoices

Get the list of invoices, optionally filtered by status.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/invoices?status={status}` |

Example base URL: `http://localhost:5000`

### Path Params

None.

### Query Params

| Param | Type | Required | Description |
|---|---|---|---|
| `status` | string | No | Return only invoices with this status, e.g. `CHUA_THANH_TOAN` |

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
    "order_id": 101,
    "created_at": "2026-11-23T09:10:00+07:00",
    "status": "CHUA_THANH_TOAN",
    "total": 120000,
    "payment_id": null
  }
]
```

| Field | Type | Description |
|---|---|---|
| `order_id` | integer | ID of the order the invoice belongs to. An order has exactly one invoice |
| `created_at` | string | Time the invoice was created, ISO 8601 |
| `status` | string | Invoice status, e.g. `CHUA_THANH_TOAN` |
| `total` | integer | Total amount to collect. A derived value, not stored: the sum of quantity × unit price over the item lines and side-dish lines of the order |
| `payment_id` | integer \| null | ID of the payment, `null` if the invoice is not paid yet |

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
