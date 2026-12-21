import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:digital_platform_for_telemedicine/language/app_localizations.dart';
import 'package:digital_platform_for_telemedicine/language/language_settings.dart';
import 'package:digital_platform_for_telemedicine/main.dart';
import 'package:digital_platform_for_telemedicine/screens/delivery_map_screen.dart';
import 'package:digital_platform_for_telemedicine/screens/startup_screen.dart';
import 'package:digital_platform_for_telemedicine/services/auth_service.dart';
import 'package:digital_platform_for_telemedicine/theme/theme_settings.dart';

void main() {
  testWidgets('the startup animation ends on the sign-in screen', (tester) async {
    final settings = ThemeSettings();
    final language = LanguageSettings();
    await tester.pumpWidget(
      StartupHost(
        themeSettings: settings,
        languageSettings: language,
        next: TelemedicineApp(
          authService: _testAuth(),
          themeSettings: settings,
          languageSettings: language,
        ),
      ),
    );

    expect(find.byKey(const Key('startupAnimation')), findsOneWidget);
    expect(find.byKey(const Key('loginButton')), findsNothing);

    await tester.pump(StartupHost.duration + const Duration(milliseconds: 50));
    await tester.pump();

    expect(find.byKey(const Key('startupAnimation')), findsNothing);
    expect(find.byKey(const Key('loginButton')), findsOneWidget);
  });

  testWidgets('sign-in welcomes the username before the home screen', (
    tester,
  ) async {
    await _pumpPhone(tester);
    await tester.enterText(find.byKey(const Key('usernameField')), 'doctor');
    await tester.enterText(find.byKey(const Key('passwordField')), 'Doctor123!');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Welcome, doctor'), findsOneWidget);
    expect(find.text('Welcome back, Demo Doctor'), findsNothing);

    await tester.pumpAndSettle();

    expect(find.text('Welcome, doctor'), findsNothing);
    expect(find.text('Welcome back, Demo Doctor'), findsOneWidget);
  });

  testWidgets('the login screen can switch to Traditional Chinese', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await _pumpPhone(tester);

    expect(find.byKey(const Key('loginLanguagePicker')), findsOneWidget);
    await tester.tap(find.text('繁體中文'));
    await tester.pumpAndSettle();

    expect(find.text('登入'), findsOneWidget);
    expect(find.text('遠距醫療數位平台'), findsOneWidget);
  });

  testWidgets('the delivery map pins Hong Kong Baptist University', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LanguageScope(
          settings: LanguageSettings(),
          child: const DeliveryMapScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('deliveryHeadquarters')), findsOneWidget);
    expect(find.text('Hong Kong Baptist University'), findsOneWidget);
    expect(DeliveryMapScreen.headquarters.latitude, closeTo(22.3379, 0.0001));
    expect(DeliveryMapScreen.headquarters.longitude, closeTo(114.1820, 0.0001));
  });

  testWidgets('empty sign-in asks for both fields', (tester) async {
    await _pumpPhone(tester);

    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump();

    expect(find.text('Enter your username'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('a wrong password stays on the login screen', (tester) async {
    await _pumpPhone(tester);

    await tester.enterText(find.byKey(const Key('usernameField')), 'doctor');
    await tester.enterText(find.byKey(const Key('passwordField')), 'wrong');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();

    expect(find.text('Username or password is incorrect.'), findsOneWidget);
    expect(find.text('Welcome back, Demo Doctor'), findsNothing);
  });

  testWidgets('Admin can open the dashboard, a tab, and log out', (
    tester,
  ) async {
    await _pumpPhone(tester);
    await _signIn(tester);

    expect(find.text('Welcome back, Demo Doctor'), findsOneWidget);
    expect(find.text('Doctor dashboard'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Appointments'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No appointment'), findsOneWidget);
    expect(find.text('Make an appointment'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });

  testWidgets('an unavailable service tells the person to wait', (
    tester,
  ) async {
    await _pumpPhone(tester);
    await _signIn(tester);

    final payment = find.text('Payment');
    await tester.ensureVisible(payment);
    await tester.pumpAndSettle();
    await tester.tap(payment);
    await tester.pumpAndSettle();

    expect(find.text('No payment yet.'), findsOneWidget);
    expect(find.text('This is PayPal Sandbox. Sign in with the sandbox personal account. No real money is taken.'), findsOneWidget);
  });

  testWidgets('easy mode keeps four home actions and drops the meetings tab', (
    tester,
  ) async {
    final settings = ThemeSettings(easyMode: true);
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TelemedicineApp(authService: _testAuth(), themeSettings: settings),
    );
    await _signIn(tester);

    expect(find.text('Payment'), findsNothing);
    expect(find.text('Discussion'), findsNothing);
    expect(find.text('Sick leave'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Meetings'),
      ),
      findsNothing,
    );

    expect(find.byType(BackButton), findsNothing);
    await tester.tap(find.text('Meetings'));
    await tester.pumpAndSettle();

    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text('Today\'s visits'), findsWidgets);
  });

  testWidgets('wide windows use the side rail', (tester) async {
    await _pumpSurface(tester, const Size(1200, 800));
    await _signIn(tester);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('text on pages is selectable by mouse drag', (tester) async {
    await _pumpSurface(tester, const Size(1200, 800));
    await _signIn(tester);

    expect(find.byType(SelectionArea), findsWidgets);

    final greeting = find.text('Welcome back, Demo Doctor');
    expect(greeting, findsOneWidget);
    final rect = tester.getRect(greeting);
    final gesture = await tester.startGesture(
      Offset(rect.left + 2, rect.center.dy),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    await gesture.moveTo(Offset(rect.right - 2, rect.center.dy));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpPhone(WidgetTester tester) {
  return _pumpSurface(tester, const Size(800, 600));
}

Future<void> _pumpSurface(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(TelemedicineApp(authService: _testAuth()));
}

AuthService _testAuth() {
  return AuthService(
    baseUrl: 'http://localhost:3000',
    client: MockClient((request) async {
      if (request.method == 'GET' && request.url.path == '/api/appointments') {
        return http.Response('[]', 200);
      }
      if (request.method == 'GET' &&
          (request.url.path == '/api/messages' ||
              request.url.path == '/api/discussions')) {
        return http.Response('[]', 200);
      }
      if (request.method == 'GET' && request.url.path == '/api/payments') {
        return http.Response(jsonEncode({'payments': []}), 200);
      }
      if (request.method == 'GET' && request.url.path == '/api/meetings') {
        return http.Response(
          jsonEncode({'roomCode': '', 'meetings': []}),
          200,
        );
      }
      if (request.method == 'GET' && request.url.path == '/api/profile') {
        return http.Response(
          jsonEncode({
            'username': 'doctor',
            'role': 'doctor',
            'fullName': 'Demo Doctor',
            'description': '',
            'avatarBase64': '',
            'avatarMime': '',
          }),
          200,
        );
      }
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (body['username'] == 'doctor' && body['password'] == 'Doctor123!') {
        return http.Response(
          jsonEncode({
            'username': 'doctor',
            'role': 'doctor',
            'fullName': 'Demo Doctor',
            'token': 'test-token',
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({'message': 'Username or password is incorrect.'}),
        401,
      );
    }),
  );
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('usernameField')), 'doctor');
  await tester.enterText(find.byKey(const Key('passwordField')), 'Doctor123!');
  await tester.tap(find.byKey(const Key('loginButton')));
  await tester.pumpAndSettle();
}
