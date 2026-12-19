import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'sick_leave_api.dart';

const _months = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String certificateDate(DateTime value) {
  final local = value.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '${local.year}-$month-$day';
}

/// Hong Kong certificate issue date format, e.g. `08 Sep, 2025`.
String certificateDisplayDate(DateTime value) {
  final local = value.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = _months[local.month - 1];
  return '$day $month, ${local.year}';
}

/// Hong Kong day-first slash format, e.g. `08/09/2025`.
String certificateSlashDate(DateTime value) {
  final local = value.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

/// Formats a doctor name with a `Dr.` prefix unless it already has one.
String certificateDoctorTitle(String fullName) {
  final trimmed = fullName.trim();
  if (trimmed.isEmpty) {
    return 'Dr. -';
  }
  if (RegExp(r'^dr\.?\s', caseSensitive: false).hasMatch(trimmed)) {
    return trimmed;
  }
  return 'Dr. $trimmed';
}

/// Maps common English unfit-for labels to natural Traditional Chinese wording.
String certificateUnfitChinese(String unfitFor) {
  final trimmed = unfitFor.trim();
  switch (trimmed.toLowerCase()) {
    case 'work':
    case 'duty':
    case 'duties':
      return '工作';
    case 'school':
    case 'class':
    case 'classes':
    case 'study':
      return '上學';
    case 'work and school':
    case 'work/school':
      return '工作或上學';
    case 'physical exercise':
    case 'exercise':
    case 'sports':
      return '體力活動';
    default:
      return trimmed.isEmpty ? '工作' : trimmed;
  }
}

/// Builds a read-only A4 PDF modeled on a Hong Kong Certificate of Sickness.
Future<Uint8List> buildCertificatePdf(SickLeaveCertificate certificate) async {
  final document = pw.Document();
  final stampBlue = PdfColor.fromHex('#1D4ED8');
  final ink = PdfColors.grey900;
  final muted = PdfColors.grey700;

  final doctorLabel = certificateDoctorTitle(certificate.doctor.fullName);
  final patientName = certificate.patient.fullName.trim().isEmpty
      ? '-'
      : certificate.patient.fullName.trim();
  final unfitFor = certificate.unfitFor.trim().isEmpty
      ? 'work'
      : certificate.unfitFor.trim();
  final summary = certificate.summary.trim().isEmpty
      ? '-'
      : certificate.summary.trim();
  final address = certificate.patientAddress.trim();
  final signature = certificate.signature.trim().isEmpty
      ? doctorLabel
      : certificate.signature.trim();
  final licence = certificate.doctor.licenseNumber.trim().isEmpty
      ? '-'
      : certificate.doctor.licenseNumber.trim();

  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(54, 48, 54, 48),
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            // Centered clinic letterhead.
            pw.Center(
              child: pw.Text(
                'Digital Platform for Telemedicine',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: ink,
                ),
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Center(
              child: pw.Text(
                doctorLabel,
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: ink,
                ),
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Center(
              child: pw.Text(
                'Hong Kong Baptist University, Kowloon Tong, Hong Kong',
                style: pw.TextStyle(fontSize: 10, color: muted),
              ),
            ),
            pw.SizedBox(height: 12),
            // Double horizontal rule like a Hong Kong clinic letterhead.
            pw.Container(height: 1.6, color: ink),
            pw.SizedBox(height: 2),
            pw.Container(height: 0.6, color: muted),
            pw.SizedBox(height: 22),

            // Title.
            pw.Center(
              child: pw.Text(
                'Certificate of Sickness',
                style: pw.TextStyle(
                  fontSize: 15,
                  fontWeight: pw.FontWeight.bold,
                  color: ink,
                ),
              ),
            ),
            pw.SizedBox(height: 14),

            // Reference number on left, issue date on right.
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Ref No.: ${certificate.certificateNumber}',
                  style: pw.TextStyle(fontSize: 10, color: muted),
                ),
                pw.Text(
                  certificateDisplayDate(certificate.issuedOn),
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    color: ink,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 24),

            // Salutation.
            pw.Text(
              'To Whom It May Concern',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                fontStyle: pw.FontStyle.italic,
                color: ink,
              ),
            ),
            pw.SizedBox(height: 20),

            // Certification sentence.
            pw.RichText(
              text: pw.TextSpan(
                style: pw.TextStyle(fontSize: 12, color: ink, lineSpacing: 4),
                children: [
                  const pw.TextSpan(text: 'This is to certify that  '),
                  pw.TextSpan(
                    text: patientName,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  const pw.TextSpan(text: '  is suffering from'),
                ],
              ),
            ),
            pw.SizedBox(height: 16),

            // Indented diagnosis.
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 42),
              child: pw.Text(
                summary,
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  fontStyle: pw.FontStyle.italic,
                  color: ink,
                ),
              ),
            ),
            if (address.isNotEmpty) ...[
              pw.SizedBox(height: 14),
              pw.Text(
                'Patient Address: $address',
                style: pw.TextStyle(fontSize: 10.5, color: muted),
              ),
            ],
            pw.SizedBox(height: 22),

            // Unfit & recommended sick leave days.
            pw.RichText(
              text: pw.TextSpan(
                style: pw.TextStyle(fontSize: 12, color: ink, lineSpacing: 4),
                children: [
                  const pw.TextSpan(text: 'is unfit for '),
                  pw.TextSpan(
                    text: unfitFor,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  const pw.TextSpan(text: ' and is recommended '),
                  pw.TextSpan(
                    text: '${certificate.dayCount} day(s)',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  const pw.TextSpan(text: ' sick leave'),
                ],
              ),
            ),
            pw.SizedBox(height: 16),

            // Inclusive date range (HK DD/MM/YYYY).
            pw.RichText(
              text: pw.TextSpan(
                style: pw.TextStyle(fontSize: 12, color: ink, lineSpacing: 4),
                children: [
                  const pw.TextSpan(text: 'from '),
                  pw.TextSpan(
                    text: certificateSlashDate(certificate.validFrom),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  const pw.TextSpan(text: ' to '),
                  pw.TextSpan(
                    text: certificateSlashDate(certificate.validTo),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  const pw.TextSpan(text: ' inclusive.'),
                ],
              ),
            ),

            pw.SizedBox(height: 36),

            // Signature and official clinic stamp block.
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.SizedBox(
                  width: 240,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        signature,
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontStyle: pw.FontStyle.italic,
                          fontWeight: pw.FontWeight.bold,
                          color: ink,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Container(height: 0.9, color: ink),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        doctorLabel,
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                          color: ink,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Licence No.: $licence',
                        style: pw.TextStyle(fontSize: 10, color: muted),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Date of Issue: ${certificateDisplayDate(certificate.issuedOn)}',
                        style: pw.TextStyle(fontSize: 10, color: muted),
                      ),
                    ],
                  ),
                ),
                // Tilted circular clinic verification chop.
                pw.Transform.rotate(
                  angle: -0.12,
                  child: pw.Container(
                    width: 108,
                    height: 108,
                    padding: const pw.EdgeInsets.all(4),
                    decoration: pw.BoxDecoration(
                      shape: pw.BoxShape.circle,
                      border: pw.Border.all(color: stampBlue, width: 1.6),
                    ),
                    child: pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 6),
                      decoration: pw.BoxDecoration(
                        shape: pw.BoxShape.circle,
                        border: pw.Border.all(color: stampBlue, width: 0.7),
                      ),
                      child: pw.Column(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Text(
                            'HKBU TELEMEDICINE',
                            textAlign: pw.TextAlign.center,
                            style: pw.TextStyle(
                              fontSize: 6.5,
                              fontWeight: pw.FontWeight.bold,
                              color: stampBlue,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Container(height: 0.6, width: 64, color: stampBlue),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'CERTIFIED',
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                              color: stampBlue,
                            ),
                          ),
                          pw.Text(
                            'READ-ONLY',
                            style: pw.TextStyle(fontSize: 6.5, color: stampBlue),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Container(height: 0.6, width: 64, color: stampBlue),
                          pw.SizedBox(height: 3),
                          pw.Text(
                            certificate.certificateNumber,
                            textAlign: pw.TextAlign.center,
                            style: pw.TextStyle(
                              fontSize: 6.5,
                              fontWeight: pw.FontWeight.bold,
                              color: stampBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 24),
            pw.Container(height: 0.5, color: PdfColors.grey400),
            pw.SizedBox(height: 6),
            pw.Center(
              child: pw.Text(
                'Electronic Medical Certificate (Read-Only) | Digital Platform for Telemedicine',
                style: pw.TextStyle(fontSize: 8.5, color: muted),
              ),
            ),
          ],
        );
      },
    ),
  );
  return document.save();
}

/// Builds a read-only A4 PDF from a high-resolution PNG snapshot of the
/// bilingual in-app certificate sheet, so the downloaded PDF matches the
/// on-screen Hong Kong bilingual layout (including Chinese text and stamp).
Future<Uint8List> buildCertificatePdfFromImage(Uint8List pngBytes) async {
  final document = pw.Document();
  final image = pw.MemoryImage(pngBytes);
  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(32, 28, 32, 28),
      build: (context) {
        return pw.Align(
          alignment: pw.Alignment.topCenter,
          child: pw.Image(image, fit: pw.BoxFit.contain),
        );
      },
    ),
  );
  return document.save();
}

Future<Uint8List?> _captureCertificatePng(GlobalKey boundaryKey) async {
  final renderObject = boundaryKey.currentContext?.findRenderObject();
  if (renderObject is! RenderRepaintBoundary) {
    return null;
  }
  final image = await renderObject.toImage(pixelRatio: 3.0);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// Saves a read-only copy of the certificate.
///
/// When [captureKey] points to the rendered bilingual certificate sheet, the
/// downloaded A4 PDF embeds a high-resolution snapshot of that exact sheet so
/// Chinese wording, layout, and stamp match the screen. Falls back to vector
/// PDF or UTF-8 text if capture is unavailable.
Future<void> downloadCertificate(
  SickLeaveCertificate certificate, {
  GlobalKey? captureKey,
}) async {
  final name = certificate.certificateNumber;
  Uint8List? bytes;
  var filename = '$name.pdf';
  var mime = 'application/pdf';

  if (captureKey != null) {
    try {
      final png = await _captureCertificatePng(captureKey);
      if (png != null && png.isNotEmpty) {
        bytes = await buildCertificatePdfFromImage(png);
      }
    } catch (_) {
      // Fall back to the vector PDF builder below.
    }
  }

  if (bytes == null) {
    try {
      bytes = await buildCertificatePdf(certificate);
    } catch (_) {
      bytes = Uint8List.fromList(utf8.encode(formatCertificatePlainText(certificate)));
      filename = '$name.txt';
      mime = 'text/plain';
    }
  }

  final location = await getSaveLocation(suggestedName: filename);
  if (location == null) {
    return;
  }
  final file = XFile.fromData(bytes, mimeType: mime, name: filename);
  await file.saveTo(location.path);
}

String formatCertificatePlainText(SickLeaveCertificate certificate) {
  final doctorLabel = certificateDoctorTitle(certificate.doctor.fullName);
  final patientName = certificate.patient.fullName.trim().isEmpty
      ? '-'
      : certificate.patient.fullName.trim();
  final unfitFor = certificate.unfitFor.trim().isEmpty
      ? 'work'
      : certificate.unfitFor.trim();
  final unfitZh = certificateUnfitChinese(unfitFor);
  final summary = certificate.summary.trim().isEmpty
      ? '-'
      : certificate.summary.trim();
  final from = certificateSlashDate(certificate.validFrom);
  final to = certificateSlashDate(certificate.validTo);
  final issued = certificateDisplayDate(certificate.issuedOn);
  final licence = certificate.doctor.licenseNumber.trim().isEmpty
      ? '-'
      : certificate.doctor.licenseNumber.trim();
  final signature = certificate.signature.trim().isEmpty
      ? doctorLabel
      : certificate.signature.trim();

  return [
    'Digital Platform for Telemedicine / 遠距醫療數碼平台',
    doctorLabel,
    'Hong Kong Baptist University, Kowloon Tong, Hong Kong',
    '====================================================',
    'Certificate of Sickness / 病假證明書',
    'Ref No.: ${certificate.certificateNumber}   Date: $issued',
    '',
    'To Whom It May Concern / 敬啟者：',
    '',
    'This is to certify that $patientName is suffering from',
    '茲證明 $patientName 因患上',
    '    $summary',
    if (certificate.patientAddress.trim().isNotEmpty)
      'Address / 地址: ${certificate.patientAddress.trim()}',
    '',
    'is unfit for $unfitFor and is recommended ${certificate.dayCount} day(s) sick leave',
    '故不宜$unfitZh及需要病假休息 ${certificate.dayCount} 天',
    '',
    'from $from to $to inclusive.',
    '由 $from 至 $to 止（包括首尾兩天）。',
    '',
    'Signature: $signature',
    '--------------------------------',
    doctorLabel,
    'Licence No. / 註冊編號: $licence',
    'Date of Issue / 簽發日期: $issued',
  ].join('\n');
}
