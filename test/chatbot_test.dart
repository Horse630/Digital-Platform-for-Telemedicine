import 'dart:convert';

import 'package:digital_platform_for_telemedicine/language/app_localizations.dart';
import 'package:digital_platform_for_telemedicine/screens/guide_screen.dart';
import 'package:digital_platform_for_telemedicine/services/auth_service.dart';
import 'package:digital_platform_for_telemedicine/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const user = SignedInUser(
    username: 'patient',
    role: 'patient',
    fullName: 'Demo Patient',
    token: 'demo-token',
  );

  Widget wrap(Widget child) {
    return MaterialApp(
      locale: const Locale('en'),
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
  }

  testWidgets('chatbot loads history, sends a prompt, and clears chat', (
    tester,
  ) async {
    final stored = <Map<String, Object?>>[
      {
        'id': 'm1',
        'speaker': 'assistant',
        'text': 'Hello! How can I help?',
        'createdAt': '2026-12-20T01:00:00.000Z',
      },
    ];
    String? sentText;
    var cleared = false;

    final client = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer demo-token');
      if (request.method == 'GET' && request.url.path == '/api/chatbot') {
        return http.Response(
          jsonEncode({
            'model': 'deepseek-v4.1-flash',
            'configured': true,
            'messages': stored,
          }),
          200,
        );
      }
      if (request.method == 'POST' && request.url.path == '/api/chatbot') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        sentText = body['text'] as String?;
        return http.Response(
          jsonEncode({
            'model': 'deepseek-v4.1-flash',
            'userMessage': {
              'id': 'm2',
              'speaker': 'user',
              'text': sentText,
              'createdAt': '2026-12-20T01:01:00.000Z',
            },
            'assistantMessage': {
              'id': 'm3',
              'speaker': 'assistant',
              'text': 'Open Appointments to book an available slot.',
              'createdAt': '2026-12-20T01:01:02.000Z',
            },
          }),
          201,
        );
      }
      if (request.method == 'DELETE' && request.url.path == '/api/chatbot') {
        cleared = true;
        stored.clear();
        return http.Response(jsonEncode({'ok': true}), 200);
      }
      return http.Response('{}', 404);
    });

    final auth = AuthService(client: client, baseUrl: 'http://test.local');
    await tester.pumpWidget(wrap(GuideScreen(authService: auth, user: user)));
    await tester.pumpAndSettle();

    expect(find.text('Hello! How can I help?'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('chatbotInputField')),
      'How do I book?',
    );
    await tester.tap(find.byKey(const Key('chatbotSendButton')));
    await tester.pumpAndSettle();

    expect(sentText, 'How do I book?');
    expect(find.text('How do I book?'), findsOneWidget);
    expect(
      find.text('Open Appointments to book an available slot.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('chatbotClearButton')));
    await tester.pumpAndSettle();

    expect(cleared, isTrue);
    expect(
      find.text('Open Appointments to book an available slot.'),
      findsNothing,
    );
  });

  testWidgets('chatbot shows suggested prompts when history is empty', (
    tester,
  ) async {
    final client = MockClient((request) async {
      if (request.method == 'GET' && request.url.path == '/api/chatbot') {
        return http.Response(
          jsonEncode({
            'model': 'deepseek-v4.1-flash',
            'configured': true,
            'messages': const [],
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final auth = AuthService(client: client, baseUrl: 'http://test.local');
    await tester.pumpWidget(wrap(GuideScreen(authService: auth, user: user)));
    await tester.pumpAndSettle();

    expect(find.text('How do I book or cancel an appointment?'), findsOneWidget);
    expect(
      find.text('How do video meetings and the waiting room work?'),
      findsOneWidget,
    );
    expect(find.text('How does medication delivery work?'), findsOneWidget);
  });
}
