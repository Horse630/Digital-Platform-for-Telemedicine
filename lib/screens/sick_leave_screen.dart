import 'package:flutter/material.dart';

import '../language/ui_text.dart';
import '../services/appointment_api.dart';
import '../services/auth_service.dart';
import '../services/sick_leave_api.dart';
import '../services/sick_leave_pdf.dart';

/// Sick leave certificates.
///
/// A doctor fills one in for a patient who already has an appointment.
/// A patient can only read it and download a copy.
class SickLeaveScreen extends StatefulWidget {
  const SickLeaveScreen({
    super.key,
    required this.authService,
    required this.user,
  });

  final AuthService authService;
  final SignedInUser user;

  @override
  State<SickLeaveScreen> createState() => _SickLeaveScreenState();
}

class _SickLeaveScreenState extends State<SickLeaveScreen> {
  late final SickLeaveApi _api = SickLeaveApi(
    authService: widget.authService,
    token: widget.user.token,
  );
  late final AppointmentApi _appointments = AppointmentApi(
    authService: widget.authService,
    token: widget.user.token,
  );
  List<SickLeaveCertificate> _rows = const [];
  bool _loading = true;
  String? _error;

  bool get _canIssue => widget.user.role == 'doctor';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await _api.list();
      if (!mounted) {
        return;
      }
      setState(() {
        _rows = rows;
        _error = null;
      });
    } on SickLeaveException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _issue() async {
    final issued = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => _IssuePage(api: _api, appointments: _appointments),
      ),
    );
    if (issued == true) {
      await _load();
    }
  }

  void _open(SickLeaveCertificate certificate) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _CertificatePage(certificate: certificate),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sickLeave)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _rows.isEmpty
          ? Center(child: Text(localizeMessage(l10n, _error!)))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Text(
                  _canIssue ? l10n.sickLeaveDoctorHint : l10n.sickLeavePatientHint,
                ),
                if (_canIssue) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _issue,
                    icon: const Icon(Icons.add),
                    label: Text(l10n.issueCertificate),
                  ),
                ],
                const SizedBox(height: 16),
                if (_rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: Center(child: Text(l10n.noSickLeave)),
                  )
                else
                  for (final row in _rows) ...[
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: Text(row.patient.fullName),
                        subtitle: Text(
                          '${row.certificateNumber} · ${certificateSlashDate(row.validFrom)} – ${certificateSlashDate(row.validTo)} (${row.dayCount}d)',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(row),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
              ],
            ),
    );
  }
}

class _IssuePage extends StatefulWidget {
  const _IssuePage({required this.api, required this.appointments});

  final SickLeaveApi api;
  final AppointmentApi appointments;

  @override
  State<_IssuePage> createState() => _IssuePageState();
}

class _IssuePageState extends State<_IssuePage> {
  final _address = TextEditingController();
  final _unfit = TextEditingController();
  final _sickness = TextEditingController();
  final _signature = TextEditingController();
  List<AppointmentRecord> _visits = const [];
  String? _appointmentId;
  DateTime? _from;
  DateTime? _until;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _address.dispose();
    _unfit.dispose();
    _sickness.dispose();
    _signature.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final rows = await widget.appointments.list();
      final visits = [
        for (final row in rows)
          if (row.patientId.isNotEmpty &&
              (row.status == 'scheduled' || row.status == 'completed'))
            row,
      ];
      if (!mounted) {
        return;
      }
      setState(() {
        _visits = visits;
        _error = null;
      });
    } on AppointmentException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  int get _days {
    final from = _from;
    final until = _until;
    if (from == null || until == null || until.isBefore(from)) {
      return 0;
    }
    return until.difference(from).inDays + 1;
  }

  Future<void> _pickDate({required bool start}) async {
    final now = DateTime.now();
    final initial = start ? (_from ?? now) : (_until ?? _from ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      if (start) {
        _from = DateTime(picked.year, picked.month, picked.day);
      } else {
        _until = DateTime(picked.year, picked.month, picked.day);
      }
    });
  }

  String _iso(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }
    final appointmentId = _appointmentId;
    final from = _from;
    final until = _until;
    if (appointmentId == null || appointmentId.isEmpty) {
      _snack('Choose an appointed patient.');
      return;
    }
    if (from == null) {
      _snack('Enter the start date.');
      return;
    }
    if (until == null) {
      _snack('Enter the end date.');
      return;
    }
    if (until.isBefore(from)) {
      _snack('The end date must be on or after the start date.');
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.api.issue(
        appointmentId: appointmentId,
        patientAddress: _address.text,
        unfitFor: _unfit.text,
        validFrom: _iso(from),
        validTo: _iso(until),
        summary: _sickness.text,
        signature: _signature.text,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on SickLeaveException catch (error) {
      if (!mounted) {
        return;
      }
      _snack(error.message);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(localizeMessage(context.l10n, message))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = _appointmentId;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.issueCertificate)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(localizeMessage(l10n, _error!)))
          : _visits.isEmpty
          ? Center(child: Text(l10n.noAppointedPatients))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selected,
                  decoration: InputDecoration(
                    labelText: l10n.selectAppointment,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final visit in _visits)
                      DropdownMenuItem(
                        value: visit.id,
                        child: Text(
                          '${visit.patientName ?? l10n.unknown} · ${certificateDate(visit.scheduledAt)}',
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _appointmentId = value),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _address,
                  decoration: InputDecoration(
                    labelText: l10n.patientAddress,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _unfit,
                  decoration: InputDecoration(
                    labelText: l10n.unfitFor,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pickDate(start: true),
                        child: Text(
                          _from == null
                              ? l10n.sickFrom
                              : '${l10n.sickFrom} ${_iso(_from!)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pickDate(start: false),
                        child: Text(
                          _until == null
                              ? l10n.sickUntil
                              : '${l10n.sickUntil} ${_iso(_until!)}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('${l10n.numberOfDays} ${_days == 0 ? '-' : '$_days'}'),
                const SizedBox(height: 12),
                TextField(
                  controller: _sickness,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l10n.sickness,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _signature,
                  decoration: InputDecoration(
                    labelText: l10n.doctorSignature,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(l10n.issueCertificate),
                ),
              ],
            ),
    );
  }
}

class _CertificatePage extends StatefulWidget {
  const _CertificatePage({required this.certificate});

  final SickLeaveCertificate certificate;

  @override
  State<_CertificatePage> createState() => _CertificatePageState();
}

class _CertificatePageState extends State<_CertificatePage> {
  final _captureKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.certificate.certificateNumber),
        actions: [
          IconButton(
            tooltip: l10n.downloadCertificate,
            onPressed: () => downloadCertificate(
              widget.certificate,
              captureKey: _captureKey,
            ),
            icon: const Icon(Icons.download_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SickLeaveCertificateSheet(
                certificate: widget.certificate,
                captureKey: _captureKey,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => downloadCertificate(
                  widget.certificate,
                  captureKey: _captureKey,
                ),
                icon: const Icon(Icons.download_outlined),
                label: Text(l10n.downloadCertificate),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paper-styled Hong Kong bilingual Certificate of Sickness preview.
class SickLeaveCertificateSheet extends StatelessWidget {
  const SickLeaveCertificateSheet({
    super.key,
    required this.certificate,
    this.captureKey,
  });

  final SickLeaveCertificate certificate;
  final GlobalKey? captureKey;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF14181F);
    const muted = Color(0xFF4B5563);
    const stampBlue = Color(0xFF1D4ED8);

    final doctorTitle = certificateDoctorTitle(certificate.doctor.fullName);
    final patientName = certificate.patient.fullName.trim().isEmpty
        ? '-'
        : certificate.patient.fullName.trim();
    final summary = certificate.summary.trim().isEmpty
        ? '-'
        : certificate.summary.trim();
    final unfitFor = certificate.unfitFor.trim().isEmpty
        ? 'work'
        : certificate.unfitFor.trim();
    final unfitZh = certificateUnfitChinese(unfitFor);
    final address = certificate.patientAddress.trim();
    final fromSlash = certificateSlashDate(certificate.validFrom);
    final toSlash = certificateSlashDate(certificate.validTo);
    final issuedDisplay = certificateDisplayDate(certificate.issuedOn);
    final signature = certificate.signature.trim().isEmpty
        ? doctorTitle
        : certificate.signature.trim();
    final licence = certificate.doctor.licenseNumber.trim().isEmpty
        ? '-'
        : certificate.doctor.licenseNumber.trim();

    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black26,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      child: RepaintBoundary(
        key: captureKey,
        child: ColoredBox(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
            child: DefaultTextStyle(
          style: const TextStyle(
            color: ink,
            fontSize: 14,
            height: 1.5,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Centered Hong Kong clinic letterhead.
              const Text(
                'Digital Platform for Telemedicine',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const Text(
                '遠距醫療數碼平台',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                doctorTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Hong Kong Baptist University, Kowloon Tong, Hong Kong\n香港九龍塘香港浸會大學',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: muted, height: 1.35),
              ),
              const SizedBox(height: 14),

              // Double letterhead divider rule.
              Container(height: 1.8, color: ink),
              const SizedBox(height: 2.5),
              Container(height: 0.7, color: muted),
              const SizedBox(height: 18),

              // Title.
              const Text(
                'Certificate of Sickness',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                  color: ink,
                ),
              ),
              const Text(
                '病假證明書',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
              const SizedBox(height: 12),

              // Reference number & HK issue date.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Ref No.: ${certificate.certificateNumber}',
                      style: const TextStyle(fontSize: 12, color: muted),
                    ),
                  ),
                  Text(
                    issuedDisplay,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Salutation.
              const Text(
                'To Whom It May Concern',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                  color: ink,
                ),
              ),
              const Text(
                '敬啟者：',
                style: TextStyle(fontSize: 13, color: muted),
              ),
              const SizedBox(height: 16),

              // Bilingual patient & diagnosis block.
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'This is to certify that  '),
                    TextSpan(
                      text: patientName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: '  is suffering from'),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: '茲證明  '),
                    TextSpan(
                      text: patientName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: '  因患上'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 28),
                child: Text(
                  summary,
                  key: const Key('certificateDiagnosis'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                    color: ink,
                  ),
                ),
              ),
              if (address.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Patient Address / 病人地址：$address',
                  style: const TextStyle(fontSize: 12.5, color: muted),
                ),
              ],
              const SizedBox(height: 18),

              // Bilingual unfit-for and recommended days.
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'is unfit for '),
                    TextSpan(
                      text: unfitFor,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' and is recommended '),
                    TextSpan(
                      text: '${certificate.dayCount} day(s)',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' sick leave'),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '故不宜$unfitZh及需要病假休息 '),
                    TextSpan(
                      text: '${certificate.dayCount}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' 天'),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Bilingual inclusive dates (HK DD/MM/YYYY).
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'from '),
                    TextSpan(
                      text: fromSlash,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' to '),
                    TextSpan(
                      text: toSlash,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' inclusive.'),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: '由 '),
                    TextSpan(
                      text: fromSlash,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' 至 '),
                    TextSpan(
                      text: toSlash,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' 止（包括首尾兩天）。'),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Signature & circular blue clinic stamp block.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 16,
                runSpacing: 16,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 240, maxWidth: 320),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          signature,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.italic,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(height: 1, width: 240, color: ink),
                        const SizedBox(height: 6),
                        Text(
                          doctorTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        Text(
                          'Licence No. / 註冊編號：$licence',
                          style: const TextStyle(fontSize: 12, color: muted),
                        ),
                        Text(
                          'Date of Issue / 簽發日期：$issuedDisplay',
                          style: const TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                  ),
                  Transform.rotate(
                    angle: -0.12,
                    child: _ClinicStamp(
                      color: stampBlue,
                      certificateNumber: certificate.certificateNumber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(color: Color(0xFFE5E7EB), height: 1),
              const SizedBox(height: 8),
              const Text(
                'Electronic Medical Certificate (Read-Only) · 電子病假證明書（唯讀）',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: muted),
              ),
            ],
          ),
        ),
          ),
        ),
      ),
    );
  }
}

class _ClinicStamp extends StatelessWidget {
  const _ClinicStamp({
    required this.color,
    required this.certificateNumber,
  });

  final Color color;
  final String certificateNumber;

  @override
  Widget build(BuildContext context) {
    final stampInk = color.withValues(alpha: 0.85);
    return Container(
      key: const Key('certificateStamp'),
      width: 112,
      height: 112,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: stampInk, width: 2),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: stampInk, width: 0.9),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'HKBU TELEMEDICINE',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 7,
                fontWeight: FontWeight.w700,
                color: stampInk,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Container(height: 0.8, width: 66, color: stampInk),
            const SizedBox(height: 3),
            Text(
              '遠距醫療驗證',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: stampInk,
                height: 1.2,
              ),
            ),
            Text(
              'READ-ONLY',
              style: TextStyle(
                fontSize: 7,
                fontWeight: FontWeight.w600,
                color: stampInk,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 3),
            Container(height: 0.8, width: 66, color: stampInk),
            const SizedBox(height: 3),
            Text(
              certificateNumber,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 7,
                fontWeight: FontWeight.w700,
                color: stampInk,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
