# SnowShine Laundry Backend – M-Pesa STK Push Integration

A Node.js/Express backend that handles M-Pesa (Safaricom) payment processing for SnowShine Laundry Services. This server implements the Daraja (M-Pesa) STK Push API to initiate payments directly on customer phones.

## Features

- ✅ M-Pesa STK Push initiation
- ✅ Payment status tracking
- ✅ Callback handling (payment confirmation & timeout)
- ✅ OAuth2 token management with caching
- ✅ Transaction history/logging
- ✅ Production-ready error handling

## Prerequisites

1. **Node.js** (v14+) and npm
2. **M-Pesa/Safaricom Daraja credentials** (from [Safaricom Daraja Portal](https://developer.safaricom.co.ke/))
   - Consumer Key
   - Consumer Secret
   - Business Short Code
   - Pass Key
3. **Public URL** (for callbacks) — use [ngrok](https://ngrok.com/) for local testing

## Setup

### 1. Install Dependencies

```bash
cd backend
npm install
```

### 2. Configure Environment

Copy `.env.example` to `.env` and fill in your Safaricom credentials:

```bash
cp .env.example .env
```

Edit `.env`:

```env
MPESA_CONSUMER_KEY=your-key
MPESA_CONSUMER_SECRET=your-secret
MPESA_BUSINESS_SHORTCODE=your-shortcode
MPESA_PASSKEY=your-passkey
MPESA_ENVIRONMENT=sandbox  # or production
MPESA_BASE_URL=https://sandbox.safaricom.co.ke  # or production URL
PORT=3000
STK_PUSH_CALLBACK_URL=https://your-public-url/api/payment/callback
TIMEOUT_URL=https://your-public-url/api/payment/timeout
```

### 3. Run the Server

**Development (with auto-reload):**
```bash
npm run dev
```

**Production:**
```bash
npm start
```

Server will start on `http://localhost:3000`

## API Endpoints

### 1. Initiate STK Push Payment

**POST** `/api/payment/initiate-stk-push`

Request body:
```json
{
  "phoneNumber": "0712345678",
  "amount": 1000,
  "orderId": "ORDER_12345",
  "accountReference": "Order-12345",
  "transactionDescription": "SnowShine Laundry Service"
}
```

Response (success):
```json
{
  "success": true,
  "data": {
    "checkoutRequestId": "ws_CO_DMZ_12345",
    "responseCode": "0",
    "message": "Success. Request accepted for processing",
    "transactionId": "ORDER_12345"
  }
}
```

### 2. Get Payment Status

**GET** `/api/payment/status/:orderId`

Response:
```json
{
  "success": true,
  "data": {
    "orderId": "ORDER_12345",
    "phoneNumber": "0712345678",
    "amount": 1000,
    "status": "completed",
    "mpesaReceiptNumber": "LGH61H4QX0",
    "transactionDate": "20231115123456",
    "createdAt": "2023-11-15T12:30:00Z",
    "updatedAt": "2023-11-15T12:35:00Z"
  }
}
```

### 3. List All Transactions (Testing)

**GET** `/api/payment/transactions`

Returns array of all transactions processed.

### 4. Health Check

**GET** `/health`

Verify server is running.

## Callback Flow (Automatic)

After user completes M-Pesa payment:

1. Safaricom sends POST to `/api/payment/callback`
2. Server processes and updates transaction status
3. Server stores receipt number, amount, and timestamp
4. Flutter app can query status via `/api/payment/status/:orderId`

## Integration with Flutter App

Update `lib/services/payment_service.dart`:

```dart
Future<bool> initiateMpesaPayment({
  required String phoneNumber,
  required double amount,
  required String orderId,
}) async {
  try {
    final response = await http.post(
      Uri.parse('http://your-backend-url/api/payment/initiate-stk-push'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'phoneNumber': phoneNumber,
        'amount': amount,
        'orderId': orderId,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      lastTransactionId = data['data']['checkoutRequestId'];
      _state = PaymentState.success;
      notifyListeners();
      return true;
    }
    throw Exception('Payment initiation failed');
  } catch (e) {
    lastError = e.toString();
    _state = PaymentState.failed;
    notifyListeners();
    return false;
  }
}
```

## Testing with Ngrok (Local)

1. Start the backend:
   ```bash
   npm run dev
   ```

2. Expose to internet:
   ```bash
   ngrok http 3000
   ```

3. Update `.env` with ngrok URL:
   ```env
   STK_PUSH_CALLBACK_URL=https://xxxxx.ngrok.io/api/payment/callback
   ```

4. Use ngrok URL in Flutter app for `initiateMpesaPayment` calls

## Environment Variables Reference

| Variable | Description | Example |
|----------|-------------|---------|
| `MPESA_CONSUMER_KEY` | Safaricom API consumer key | `abc123def456` |
| `MPESA_CONSUMER_SECRET` | Safaricom API consumer secret | `xyz789uvw012` |
| `MPESA_BUSINESS_SHORTCODE` | Business short code (for Till) | `174379` |
| `MPESA_PASSKEY` | Pass key (from Daraja portal) | `bfb279f9aa9bdbcf158e97dd1a503b00` |
| `MPESA_ENVIRONMENT` | `sandbox` or `production` | `sandbox` |
| `MPESA_BASE_URL` | M-Pesa API base URL | `https://sandbox.safaricom.co.ke` |
| `PORT` | Server port | `3000` |
| `NODE_ENV` | Node environment | `development` |
| `STK_PUSH_CALLBACK_URL` | Callback URL for payment confirmation | `https://yourapi.com/api/payment/callback` |

## Production Considerations

- Store transactions in a **database** (MongoDB, PostgreSQL, etc.) instead of in-memory
- Implement **request signing/verification** for callbacks
- Add **rate limiting** to prevent abuse
- Use **HTTPS** with valid certificates
- Implement **comprehensive logging** and monitoring
- Add **unit/integration tests**
- Set up **CI/CD pipeline** for automated deployment
- Use environment-based credentials (AWS Secrets Manager, etc.)
- Add **webhook verification** to confirm callbacks are from Safaricom

## Error Handling

Common error codes:
- `0` — Success
- `1` — Insufficient funds
- `402` — The phone number format is invalid
- `500` — Internal server error

See [Safaricom Daraja Docs](https://developer.safaricom.co.ke/docs) for complete error reference.

## Support & Links

- [Safaricom Daraja Portal](https://developer.safaricom.co.ke/)
- [M-Pesa API Documentation](https://developer.safaricom.co.ke/apis)
- [STK Push API Guide](https://developer.safaricom.co.ke/docs)

## License

MIT
