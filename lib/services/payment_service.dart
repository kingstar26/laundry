import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

enum PaymentMethod {
  mpesa,
  card,
  bankTransfer,
}

enum PaymentState { idle, initiating, success, failed }

class PaymentService with ChangeNotifier {
  PaymentState _state = PaymentState.idle;
  PaymentState get state => _state;

  String? lastTransactionId;
  String? lastError;

  // Backend URL — update this to your deployed backend URL (or use env variable)
  static const String backendUrl = 'http://localhost:3000'; // Local dev
  // For production, use: String backendUrl = const String.fromEnvironment('BACKEND_URL');

  Future<bool> processPayment({
    required String orderId,
    required double amount,
    required String phoneNumber,
    String? email,
    PaymentMethod method = PaymentMethod.mpesa,
  }) async {
    _state = PaymentState.initiating;
    notifyListeners();

    try {
      // Mock payment processing for non-M-Pesa methods
      await Future.delayed(const Duration(seconds: 2));

      _state = PaymentState.success;
      lastTransactionId = DateTime.now().millisecondsSinceEpoch.toString();
      notifyListeners();
      return true;
    } catch (e) {
      lastError = e.toString();
      _state = PaymentState.failed;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyPayment(String transactionId) async {
    try {
      final response = await http.get(
        Uri.parse('$backendUrl/api/payment/status/$transactionId'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] && data['data'] != null) {
          lastTransactionId = transactionId;
          _state = PaymentState.success;
          notifyListeners();
          return true;
        }
      }

      lastError = 'Payment verification failed';
      _state = PaymentState.failed;
      notifyListeners();
      return false;
    } catch (e) {
      lastError = e.toString();
      _state = PaymentState.failed;
      notifyListeners();
      return false;
    }
  }

  /// Initiate M-Pesa STK Push payment via backend
  /// Call this when user taps "Pay with M-Pesa"
  /// Phone must be in format 07XXXXXXXX or +2547XXXXXXXX
  Future<bool> initiateMpesaPayment({
    required String phoneNumber,
    required double amount,
    required String orderId,
  }) async {
    _state = PaymentState.initiating;
    notifyListeners();

    try {
      // Normalize phone number to international format if needed
      String normalizedPhone = phoneNumber;
      if (phoneNumber.startsWith('0')) {
        normalizedPhone = '+254${phoneNumber.substring(1)}';
      }

      // Call backend to initiate STK Push
      final response = await http.post(
        Uri.parse('$backendUrl/api/payment/initiate-stk-push'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phoneNumber': normalizedPhone,
          'amount': amount.toInt(),
          'orderId': orderId,
          'accountReference': 'Order-$orderId',
          'transactionDescription': 'SnowShine Laundry Service',
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] && data['data'] != null) {
          lastTransactionId = data['data']['checkoutRequestId'] ?? orderId;
          _state = PaymentState.success;
          notifyListeners();
          return true;
        }
      }

      lastError = response.statusCode == 200
          ? jsonDecode(response.body)['error'] ?? 'Payment initiation failed'
          : 'Backend error: ${response.statusCode}';
      _state = PaymentState.failed;
      notifyListeners();
      return false;
    } catch (e) {
      lastError = 'Error: ${e.toString()}. Ensure backend is running at $backendUrl';
      _state = PaymentState.failed;
      notifyListeners();
      return false;
    }
  }
}

