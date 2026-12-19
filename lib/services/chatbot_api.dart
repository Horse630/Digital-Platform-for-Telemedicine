import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'auth_service.dart';

class ChatbotMessageRecord {
  const ChatbotMessageRecord({
    required this.id,
    required this.speaker,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String speaker;
  final String text;
  final DateTime createdAt;

  bool get isUser => speaker == 'user';

  factory ChatbotMessageRecord.fromJson(Map<String, dynamic> json) {
    final created = json['createdAt'] is String
        ? DateTime.tryParse(json['createdAt'] as String)
        : null;
    return ChatbotMessageRecord(
      id: json['id'] is String ? json['id'] as String : '',
      speaker: json['speaker'] is String ? json['speaker'] as String : 'assistant',
      text: json['text'] is String ? json['text'] as String : '',
      createdAt: created ?? DateTime.now(),
    );
  }
}

class ChatbotHistory {
  const ChatbotHistory({
    required this.model,
    required this.configured,
    required this.messages,
  });

  final String model;
  final bool configured;
  final List<ChatbotMessageRecord> messages;
}

class ChatbotReply {
  const ChatbotReply({
    required this.model,
    required this.userMessage,
    required this.assistantMessage,
  });

  final String model;
  final ChatbotMessageRecord userMessage;
  final ChatbotMessageRecord assistantMessage;
}

class ChatbotException implements Exception {
  const ChatbotException(this.message);

  final String message;
}

/// Client for `/api/chatbot`, which forwards prompts to the HKBU GenAI API.
class ChatbotApi {
  const ChatbotApi({required this.authService, required this.token});

  final AuthService authService;
  final String token;

  Future<ChatbotHistory> list() async {
    final decoded = await _send(
      'GET',
      '/api/chatbot',
      timeout: const Duration(seconds: 10),
    );
    if (decoded is! Map<String, dynamic>) {
      return const ChatbotHistory(
        model: '',
        configured: false,
        messages: [],
      );
    }
    final rawMessages = decoded['messages'];
    final messages = rawMessages is List
        ? rawMessages
            .whereType<Map<String, dynamic>>()
            .map(ChatbotMessageRecord.fromJson)
            .toList()
        : const <ChatbotMessageRecord>[];
    return ChatbotHistory(
      model: decoded['model'] is String ? decoded['model'] as String : '',
      configured: decoded['configured'] == true,
      messages: messages,
    );
  }

  Future<ChatbotReply> send(String text) async {
    final decoded = await _send(
      'POST',
      '/api/chatbot',
      body: {'text': text},
      timeout: const Duration(seconds: 50),
    );
    if (decoded is! Map<String, dynamic>) {
      throw const ChatbotException('The AI assistant could not reply right now.');
    }
    final userRaw = decoded['userMessage'];
    final assistantRaw = decoded['assistantMessage'];
    if (userRaw is! Map<String, dynamic> || assistantRaw is! Map<String, dynamic>) {
      throw const ChatbotException('The AI assistant could not reply right now.');
    }
    return ChatbotReply(
      model: decoded['model'] is String ? decoded['model'] as String : '',
      userMessage: ChatbotMessageRecord.fromJson(userRaw),
      assistantMessage: ChatbotMessageRecord.fromJson(assistantRaw),
    );
  }

  Future<void> clear() async {
    await _send(
      'DELETE',
      '/api/chatbot',
      timeout: const Duration(seconds: 10),
    );
  }

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, Object?>? body,
    required Duration timeout,
  }) async {
    final root = authService.baseUrl ?? apiBaseUrl;
    final client = authService.client ?? AuthService.sharedClient;
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
    final uri = Uri.parse('$root$path');
    try {
      final http.Response response;
      if (method == 'GET') {
        response = await client.get(uri, headers: headers).timeout(timeout);
      } else if (method == 'DELETE') {
        response = await client.delete(uri, headers: headers).timeout(timeout);
      } else {
        response = await client
            .post(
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
      throw ChatbotException(_message(response.body));
    } on ChatbotException {
      rethrow;
    } catch (_) {
      throw const ChatbotException(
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
    return 'The AI assistant could not reply right now.';
  }
}
