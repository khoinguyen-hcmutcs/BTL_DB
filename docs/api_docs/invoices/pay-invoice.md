# Invoices API

## Pay Invoice

Pay the invoice of an order. This creates the payment: the receipt information the customer sees, and a record that revenue is calculated from. An invoice is paid by one payment with one payment method. A payment cannot be changed or deleted after it is created. A closed shift cannot receive new payments.

### Endpoint

| Method | URL |
|---|---|
| `POST` | `{BASE_URL}/api/invoices/{order_id}/payments` |

Example base URL: `http://localhost:5000`

### Path Params

| Param | Type | Required | Description |
|---|---|---|---|
| `order_id` | integer | Yes | ID of the order |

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
| `method_id` | integer | Yes | ID of the payment method (from Get Payment Methods) |
| `amount` | integer | Yes | Amount to pay, not negative |
| `note` | string | No | Note with transaction information |

**Example**

```json
{
  "method_id": 2,
  "amount": 120000,
  "note": "Mã giao dịch 123456"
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
  "id": 501,
  "invoice_order_id": 101,
  "method_id": 2,
  "amount": 120000,
  "status": "THANH_CONG",
  "paid_at": "2026-11-23T09:15:00+07:00",
  "note": "Mã giao dịch 123456"
}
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
| `400` | Payment data is missing or the amount is negative | `"amount is invalid"` |
| `404` | The order, invoice or payment method does not exist | `"Invoice not found"` |
| `409` | The invoice is already paid, or its shift is closed | `"Invoice is already paid"` |
| `500` | Unexpected server error | `"Internal server error"` |
