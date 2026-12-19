import 'dart:convert';

import 'package:digital_platform_for_telemedicine/language/app_localizations.dart';
import 'package:digital_platform_for_telemedicine/screens/admin_screen.dart';
import 'package:digital_platform_for_telemedicine/services/auth_service.dart';
import 'package:digital_platform_for_telemedicine/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const admin = SignedInUser(
    username: 'admin',
    role: 'admin',
    fullName: 'Demo Admin',
    token: 'admin-token',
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

  testWidgets('admin panel loads collections, edits an appointment, and deletes it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, dynamic>? patchedBody;
    var deleted = false;
    var appointmentStatus = 'scheduled';

    final client = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer admin-token');
      if (request.method == 'GET' && request.url.path == '/api/admin/overview') {
        return http.Response(
          jsonEncode({
            'collections': [
              {
                'key': 'appointments',
                'count': deleted ? 0 : 1,
                'readOnly': false,
                'statuses': ['available', 'scheduled', 'completed', 'cancelled'],
              },
              {
                'key': 'sick_leave_certificates',
                'count': 1,
                'readOnly': true,
                'statuses': [],
              },
            ],
          }),
          200,
        );
      }
      if (request.method == 'GET' && request.url.path == '/api/admin/appointments') {
        return http.Response(
          jsonEncode({
            'collection': 'appointments',
            'readOnly': false,
            'statuses': ['available', 'scheduled', 'completed', 'cancelled'],
            'records': deleted
                ? []
                : [
                    {
                      'id': 'appt-1',
                      'title': 'Demo Doctor · Demo Patient',
                      'subtitle': 'Sore throat',
                      'status': appointmentStatus,
                      'createdAt': '2026-11-03T02:00:00.000Z',
                      'fields': {
                        'status': appointmentStatus,
                        'scheduledAt': '2026-11-03T02:00:00.000Z',
                        'doctorName': 'Demo Doctor',
                        'patientName': 'Demo Patient',
                        'reason': 'Sore throat',
                        'visitNote': '',
                      },
                    },
                  ],
          }),
          200,
        );
      }
      if (request.method == 'PATCH' &&
          request.url.path == '/api/admin/appointments/appt-1') {
        patchedBody = jsonDecode(request.body) as Map<String, dynamic>;
        appointmentStatus = patchedBody!['status'] as String;
        return http.Response(
          jsonEncode({
            'id': 'appt-1',
            'title': 'Demo Doctor · Demo Patient',
            'subtitle': 'Sore throat',
            'status': appointmentStatus,
            'createdAt': '2026-11-03T02:00:00.000Z',
            'fields': {
              'status': appointmentStatus,
              'scheduledAt': '2026-11-03T02:00:00.000Z',
              'doctorName': 'Demo Doctor',
              'patientName': 'Demo Patient',
              'reason': 'Sore throat',
              'visitNote': patchedBody!['visitNote'] ?? '',
            },
          }),
          200,
        );
      }
      if (request.method == 'DELETE' &&
          request.url.path == '/api/admin/appointments/appt-1') {
        deleted = true;
        return http.Response(jsonEncode({'ok': true}), 200);
      }
      if (request.method == 'GET' &&
          request.url.path == '/api/admin/sick_leave_certificates') {
        return http.Response(
          jsonEncode({
            'collection': 'sick_leave_certificates',
            'readOnly': true,
            'statuses': [],
            'records': [
              {
                'id': 'cert-1',
                'title': 'SL-DEMO-0001 · Demo Patient',
                'subtitle': 'Demo Doctor · 2 day(s)',
                'status': 'read_only',
                'createdAt': '2026-11-03T02:00:00.000Z',
                'fields': {
                  'certificateNumber': 'SL-DEMO-0001',
                  'summary': 'Sample sore throat',
                },
              },
            ],
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final auth = AuthService(client: client, baseUrl: 'http://test.local');
    await tester.pumpWidget(wrap(AdminScreen(authService: auth, user: admin)));
    await tester.pumpAndSettle();

    expect(find.text('Demo Doctor · Demo Patient'), findsOneWidget);

    await tester.tap(find.text('Demo Doctor · Demo Patient'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('adminField_visitNote')),
      'Rest for two days',
    );
    await tester.tap(find.byKey(const Key('adminSaveButton')));
    await tester.pumpAndSettle();

    expect(patchedBody?['visitNote'], 'Rest for two days');

    await tester.tap(find.text('Demo Doctor · Demo Patient'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('adminDeleteButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(deleted, isTrue);
    expect(find.text('No matching records.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('adminCollection_sick_leave_certificates')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SL-DEMO-0001 · Demo Patient'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('adminSaveButton')), findsNothing);
    expect(find.byKey(const Key('adminDeleteButton')), findsNothing);
    expect(find.text('SL-DEMO-0001'), findsOneWidget);
  });

  testWidgets('admin panel works on narrow screens with AppTheme', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      if (request.method == 'GET' && request.url.path == '/api/admin/overview') {
        return http.Response(
          jsonEncode({
            'collections': [
              {
                'key': 'appointments',
                'count': 1,
                'readOnly': false,
                'statuses': ['available', 'scheduled', 'completed', 'cancelled'],
              },
            ],
          }),
          200,
        );
      }
      if (request.method == 'GET' && request.url.path == '/api/admin/appointments') {
        return http.Response(
          jsonEncode({
            'collection': 'appointments',
            'readOnly': false,
            'statuses': ['available', 'scheduled', 'completed', 'cancelled'],
            'records': [
              {
                'id': 'appt-1',
                'title': 'Demo Doctor · Demo Patient',
                'subtitle': 'Sore throat',
                'status': 'scheduled',
                'createdAt': '2026-11-03T02:00:00.000Z',
                'fields': {
                  'status': 'scheduled',
                  'scheduledAt': '2026-11-03T02:00:00.000Z',
                  'doctorName': 'Demo Doctor',
                  'patientName': 'Demo Patient',
                  'reason': 'Sore throat',
                  'visitNote': '',
                },
              },
            ],
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final auth = AuthService(client: client, baseUrl: 'http://test.local');
    await tester.pumpWidget(wrap(AdminScreen(authService: auth, user: admin)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('adminCollection_appointments')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('adminSearchButton')), findsOneWidget);
    expect(find.text('Demo Doctor · Demo Patient'), findsOneWidget);
  });
}
