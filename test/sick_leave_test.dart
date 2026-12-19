import 'dart:convert';

import 'package:digital_platform_for_telemedicine/language/app_localizations.dart';
import 'package:digital_platform_for_telemedicine/screens/sick_leave_screen.dart';
import 'package:digital_platform_for_telemedicine/services/sick_leave_api.dart';
import 'package:digital_platform_for_telemedicine/services/sick_leave_pdf.dart';
import 'package:digital_platform_for_telemedicine/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sample = SickLeaveCertificate(
    id: 'cert-1',
    certificateNumber: 'SL-DEMO-0001',
    appointmentId: 'appt-1',
    issuedOn: DateTime(2026, 11, 3, 10, 0),
    validFrom: DateTime(2026, 11, 3),
    validTo: DateTime(2026, 11, 4),
    dayCount: 2,
    patientAddress: 'Kowloon, Hong Kong',
    unfitFor: 'work',
    summary: 'Peptic Ulcer',
    signature: 'Demo Doctor',
    patient: const SickLeavePerson(
      id: 'p1',
      fullName: 'Chan Tai Man',
      licenseNumber: '',
    ),
    doctor: const SickLeavePerson(
      id: 'd1',
      fullName: 'Demo Doctor',
      licenseNumber: 'DEMO-HK-DOCTOR-001',
    ),
  );

  test('HK date, doctor title, and PDF helpers format cleanly', () async {
    expect(certificateDisplayDate(DateTime(2025, 9, 8)), '08 Sep, 2025');
    expect(certificateSlashDate(DateTime(2025, 9, 8)), '08/09/2025');
    expect(certificateDoctorTitle('Demo Doctor'), 'Dr. Demo Doctor');
    expect(certificateDoctorTitle('Dr. Wong'), 'Dr. Wong');
    expect(certificateUnfitChinese('work'), '工作');
    expect(certificateUnfitChinese('school'), '上學');

    final pdfBytes = await buildCertificatePdf(sample);
    expect(pdfBytes.length, greaterThan(500));
    // Every valid PDF file starts with "%PDF-".
    expect(String.fromCharCodes(pdfBytes.take(5)), '%PDF-');

    // A 1x1 white PNG embedded into A4 PDF via buildCertificatePdfFromImage.
    final tinyPng = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4//8/AAX+Av4N70a4AAAAAElFTkSuQmCC',
    );
    final imagePdf = await buildCertificatePdfFromImage(tinyPng);
    expect(imagePdf.length, greaterThan(400));
    expect(String.fromCharCodes(imagePdf.take(5)), '%PDF-');
  });

  testWidgets('SickLeaveCertificateSheet renders HK bilingual format and stamp', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SickLeaveCertificateSheet(certificate: sample),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Certificate of Sickness'), findsOneWidget);
    expect(find.text('病假證明書'), findsOneWidget);
    expect(find.text('To Whom It May Concern'), findsOneWidget);
    expect(find.text('03 Nov, 2026'), findsOneWidget);
    expect(find.byKey(const Key('certificateDiagnosis')), findsOneWidget);
    expect(find.text('Peptic Ulcer'), findsOneWidget);
    expect(find.byKey(const Key('certificateStamp')), findsOneWidget);
  });
}
