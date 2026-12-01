# Invoices API

## Create Invoice

Create the invoice for an order. Each order has exactly one invoice.

### Endpoint

| Method | URL |
|---|---|
| `POST` | `{BASE_URL}/api/invoices` |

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
| `order_id` | integer | Yes | ID of the order to invoice |

**Example**

```json
{
  "order_id": 101
}
```

### Response

#### 201 Created — Success

**Headers**

| Header | Value |
|---|---|
| `Content-Type` | `application/json` |

```json
{
  "order_id": 101,
  "created_at": "2026-11-23T09:10:00+07:00",
  "status": "CHUA_THANH_TOAN",
  "total": 120000,
  "payment_id": null
}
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
| `404` | The order does not exist | `"Order not found"` |
| `409` | The order already has an invoice | `"Order already has an invoice"` |
| `500` | Unexpected server error | `"Internal server error"` |
