import 'dart:async';
import 'dart:convert';

import 'api_config.dart';
import 'auth_service.dart';

class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.amount,
    required this.currency,
    required this.status,
    required this.purpose,
  });

  final String id;
  final double amount;
  final String currency;
  final String status;
  final String purpose;

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String) {
      throw const PaymentException('The payment request failed.');
    }
    return PaymentRecord(
      id: id,
      amount: json['amount'] is num ? (json['amount'] as num).toDouble() : 0,
      currency: json['currency'] is String ? json['currency'] as String : 'HKD',
      status: json['status'] is String ? json['status'] as String : 'pending',
      purpose: json['purpose'] is String ? json['purpose'] as String : '',
    );
  }
}

class PaymentException implements Exception {
  const PaymentException(this.message);
  final String message;
}

class PaymentApi {
  const PaymentApi({required this.authService, required this.token});

  final AuthService authService;
  final String token;

  Future<List<PaymentRecord>> list() async {
    final decoded = await _send('GET', '/api/payments');
    final rows = decoded['payments'];
    if (rows is! List) {
      throw const PaymentException('The payment request failed.');
    }
    return [
      for (final row in rows)
        if (row is Map<String, dynamic>) PaymentRecord.fromJson(row),
    ];
  }

  Future<String> checkout(String paymentId, {String returnUrl = ''}) async {
    final decoded = await _send(
      'POST',
      '/api/payments/$paymentId/checkout',
      body: {'returnUrl': returnUrl},
    );
    final url = decoded['approveUrl'];
    if (url is! String || url.isEmpty) {
      throw const PaymentException('The payment request failed.');
    }
    return url;
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? body,
  }) async {
    final root = authService.baseUrl ?? apiBaseUrl;
    final client = authService.client ?? AuthService.sharedClient;
    final uri = Uri.parse('$root$path');
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
    try {
      final response = method == 'GET'
          ? await client.get(uri, headers: headers).timeout(const Duration(seconds: 12))
          : await client
              .post(uri, headers: headers, body: jsonEncode(body ?? <String, String>{}))
              .timeout(const Duration(seconds: 12));
      final decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300 && decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map<String, dynamic> && decoded['message'] is String) {
        throw PaymentException(decoded['message'] as String);
      }
      throw const PaymentException('The payment request failed.');
    } on PaymentException {
      rethrow;
    } catch (_) {
      throw const PaymentException('The payment request failed.');
    }
  }
}
