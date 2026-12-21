import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:digital_platform_for_telemedicine/language/app_localizations.dart';
import 'package:digital_platform_for_telemedicine/language/language_settings.dart';
import 'package:digital_platform_for_telemedicine/screens/payment_screen.dart';
import 'package:digital_platform_for_telemedicine/services/auth_service.dart';
import 'package:digital_platform_for_telemedicine/theme/app_theme.dart';

void main() {
  testWidgets('a pending fee shows the PayPal button', (tester) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      LanguageScope(
        settings: LanguageSettings(),
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PaymentScreen(
            authService: AuthService(
              baseUrl: 'http://localhost:3000',
              client: MockClient((request) async {
                if (request.method == 'GET' &&
                    request.url.path == '/api/payments') {
                  return http.Response(
                    jsonEncode({
                      'payments': [
                        {
                          'id': 'pay-1',
                          'amount': 200,
                          'currency': 'HKD',
                          'status': 'pending',
                          'purpose': 'consultation',
                        },
                      ],
                    }),
                    200,
                  );
                }
                return http.Response('{}', 404);
              }),
            ),
            user: const SignedInUser(
              username: 'patient',
              role: 'patient',
              fullName: 'Demo Patient',
              token: 'test-token',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('HKD 200'), findsOneWidget);
    expect(find.text('Pay with PayPal'), findsOneWidget);
    expect(find.byKey(const Key('pay-pay-1')), findsOneWidget);
  });
}
