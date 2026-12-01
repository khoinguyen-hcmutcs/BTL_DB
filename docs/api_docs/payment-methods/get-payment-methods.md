# Payment Methods API

## Get Payment Methods

Get the list of payment methods.

### Endpoint

| Method | URL |
|---|---|
| `GET` | `{BASE_URL}/api/payment-methods` |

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
    "name": "Tiền mặt",
    "is_online": false
  },
  {
    "id": 2,
    "name": "Chuyển khoản",
    "is_online": true
  }
]
```

| Field | Type | Description |
|---|---|---|
| `id` | integer | Payment method ID |
| `name` | string | Payment method name |
| `is_online` | boolean | `true` if the method is an online payment |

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
