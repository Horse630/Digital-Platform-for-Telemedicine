import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'auth_service.dart';

class AdminCollectionSummary {
  const AdminCollectionSummary({
    required this.key,
    required this.count,
    required this.readOnly,
    required this.statuses,
  });

  final String key;
  final int count;
  final bool readOnly;
  final List<String> statuses;

  factory AdminCollectionSummary.fromJson(Map<String, dynamic> json) {
    final rawStatuses = json['statuses'];
    return AdminCollectionSummary(
      key: json['key'] is String ? json['key'] as String : '',
      count: json['count'] is num ? (json['count'] as num).toInt() : 0,
      readOnly: json['readOnly'] == true,
      statuses: rawStatuses is List
          ? rawStatuses.whereType<String>().toList()
          : const [],
    );
  }
}

class AdminRecord {
  const AdminRecord({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.createdAt,
    required this.fields,
  });

  final String id;
  final String title;
  final String subtitle;
  final String status;
  final String createdAt;
  final Map<String, dynamic> fields;

  factory AdminRecord.fromJson(Map<String, dynamic> json) {
    final rawFields = json['fields'];
    return AdminRecord(
      id: json['id'] is String ? json['id'] as String : '',
      title: json['title'] is String ? json['title'] as String : '',
      subtitle: json['subtitle'] is String ? json['subtitle'] as String : '',
      status: json['status'] is String ? json['status'] as String : '',
      createdAt: json['createdAt'] is String ? json['createdAt'] as String : '',
      fields: rawFields is Map<String, dynamic>
          ? Map<String, dynamic>.from(rawFields)
          : <String, dynamic>{},
    );
  }
}

class AdminCollectionList {
  const AdminCollectionList({
    required this.collection,
    required this.readOnly,
    required this.statuses,
    required this.records,
  });

  final String collection;
  final bool readOnly;
  final List<String> statuses;
  final List<AdminRecord> records;
}

class AdminException implements Exception {
  const AdminException(this.message);

  final String message;
}

/// Client for `/api/admin` Django-style management endpoints.
class AdminApi {
  const AdminApi({required this.authService, required this.token});

  final AuthService authService;
  final String token;

  Future<List<AdminCollectionSummary>> overview() async {
    final decoded = await _send('GET', '/api/admin/overview');
    if (decoded is! Map<String, dynamic>) {
      return const [];
    }
    final raw = decoded['collections'];
    if (raw is! List) {
      return const [];
    }
    return raw
        .whereType<Map<String, dynamic>>()
        .map(AdminCollectionSummary.fromJson)
        .toList();
  }

  Future<AdminCollectionList> list(
    String collection, {
    String query = '',
    String status = '',
  }) async {
    final params = <String, String>{};
    if (query.trim().isNotEmpty) {
      params['q'] = query.trim();
    }
    if (status.trim().isNotEmpty) {
      params['status'] = status.trim();
    }
    final qs = params.isEmpty ? '' : '?${Uri(queryParameters: params).query}';
    final decoded = await _send('GET', '/api/admin/$collection$qs');
    if (decoded is! Map<String, dynamic>) {
      return AdminCollectionList(
        collection: collection,
        readOnly: false,
        statuses: const [],
        records: const [],
      );
    }
    final rawStatuses = decoded['statuses'];
    final rawRecords = decoded['records'];
    return AdminCollectionList(
      collection: decoded['collection'] is String
          ? decoded['collection'] as String
          : collection,
      readOnly: decoded['readOnly'] == true,
      statuses: rawStatuses is List
          ? rawStatuses.whereType<String>().toList()
          : const [],
      records: rawRecords is List
          ? rawRecords
              .whereType<Map<String, dynamic>>()
              .map(AdminRecord.fromJson)
              .toList()
          : const [],
    );
  }

  Future<AdminRecord> update(
    String collection,
    String id,
    Map<String, Object?> fields,
  ) async {
    final decoded = await _send(
      'PATCH',
      '/api/admin/$collection/$id',
      body: fields,
    );
    if (decoded is! Map<String, dynamic>) {
      throw const AdminException('Could not update the record.');
    }
    return AdminRecord.fromJson(decoded);
  }

  Future<void> delete(String collection, String id) async {
    await _send('DELETE', '/api/admin/$collection/$id');
  }

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, Object?>? body,
  }) async {
    final root = authService.baseUrl ?? apiBaseUrl;
    final client = authService.client ?? AuthService.sharedClient;
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
    final uri = Uri.parse('$root$path');
    const timeout = Duration(seconds: 10);

    try {
      final http.Response response;
      if (method == 'GET') {
        response = await client.get(uri, headers: headers).timeout(timeout);
      } else if (method == 'DELETE') {
        response = await client.delete(uri, headers: headers).timeout(timeout);
      } else {
        response = await client
            .patch(
              uri,
              headers: headers,
              body: jsonEncode(body ?? <String, Object?>{}),
            )
            .timeout(timeout);
      }
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) {
          return null;
        }
        return jsonDecode(response.body);
      }
      throw AdminException(_message(response.body));
    } on AdminException {
      rethrow;
    } catch (_) {
      throw const AdminException(
        'Cannot reach the service. Check your connection and try again.',
      );
    }
  }

  String _message(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['message'] is String) {
        return decoded['message'] as String;
      }
    } catch (_) {
      // A failed response may have an empty body.
    }
    return 'Could not update the record.';
  }
}
