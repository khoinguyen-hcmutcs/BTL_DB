# Payments API

## Get Payments

Get the payment log. Payments are read-only after creation, and revenue is calculated from them.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/payments?from={from}&to={to}` |

Example base URL: `http://localhost:5000`

### Path Params

None.

### Query Params

| Param | Type | Required | Description |
|---|---|---|---|
| `from` | string | No | Return only payments made on or after this date, `YYYY-MM-DD` |
| `to` | string | No | Return only payments made on or before this date, `YYYY-MM-DD` |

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
    "id": 501,
    "invoice_order_id": 101,
    "method_id": 2,
    "amount": 120000,
    "status": "THANH_CONG",
    "paid_at": "2026-11-23T09:15:00+07:00",
    "note": "Mã giao dịch 123456"
  }
]
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Payment ID |
| `invoice_order_id` | integer | `order_id` of the invoice this payment pays |
| `method_id` | integer | ID of the payment method |
| `amount` | integer | Amount paid |
| `status` | string | Payment status, e.g. `THANH_CONG` |
| `paid_at` | string | Time of payment, ISO 8601 |
| `note` | string \| null | Optional note with transaction information, `null` if there is none |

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
| `400` | The date range is invalid | `"Invalid date range"` |
| `500` | Unexpected server error | `"Internal server error"` |
