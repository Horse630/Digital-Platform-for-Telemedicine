import 'package:flutter/material.dart';

import '../language/ui_text.dart';
import '../theme/theme_settings.dart';
import '../services/action_notices.dart';
import '../services/appointment_api.dart';
import '../widgets/account_avatar.dart';
import 'chat_thread_screen.dart';
import 'payment_screen.dart';
import '../services/appointment_filter.dart';
import '../services/auth_service.dart';
import '../services/doctor_types.dart';

/// Appointment tab.
///
/// A doctor publishes open times. A patient sees only their own bookings
/// here, and opens a separate page to choose an open time.
/// An admin can read every row and cannot change them.
class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({
    super.key,
    required this.user,
    required this.authService,
  });

  final SignedInUser user;
  final AuthService authService;

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  // Replaced when settings issues a new token after a username change.
  late AppointmentApi _api;

  List<AppointmentRecord> _appointments = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _api = _apiFor(widget.user.token);
    _load();
  }

  @override
  void didUpdateWidget(covariant AppointmentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.token != widget.user.token) {
      _api = _apiFor(widget.user.token);
    }
  }

  AppointmentApi _apiFor(String token) {
    return AppointmentApi(authService: widget.authService, token: token);
  }

  Future<void> _load({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final appointments = await _api.list();
      if (!mounted) {
        return;
      }
      setState(() => _appointments = appointments);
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

  Future<void> _run(Future<void> action) async {
    try {
      await action;
      await _load(showSpinner: false);
    } on AppointmentException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizeMessage(context.l10n, error.message))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _Message(
        icon: Icons.cloud_off_outlined,
        title: context.l10n.appointmentsUnavailable,
        message: localizeMessage(context.l10n, _error!),
      );
    }

    final role = widget.user.role;
    if (role == 'doctor') {
      return _DoctorSchedule(
        appointments: _appointments,
        onAdd: _addSlot,
        onCancel: _cancel,
        onComplete: _complete,
        onRemove: _remove,
        onMessage: (appointment) => _openChat(
          userId: appointment.patientId,
          fullName: appointment.patientName ?? '',
          avatarBase64: appointment.patientAvatarBase64,
        ),
      );
    }
    if (role == 'patient') {
      final mine = filterAppointments(
        _appointments.where((item) => item.status != 'available').toList(),
        const AppointmentQuery(),
      );
      return _MyAppointments(
        appointments: mine,
        onOpenBooking: _openBooking,
        onCancel: _cancel,
        onRate: _rate,
        onRemove: _remove,
        onMessage: (appointment) => _openChat(
          userId: appointment.doctorId,
          fullName: appointment.doctorName,
          avatarBase64: appointment.doctorAvatarBase64,
        ),
      );
    }
    return _AdminSchedule(appointments: _appointments);
  }

  Future<void> _addSlot() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (time == null || !mounted) {
      return;
    }
    final scheduledAt = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!scheduledAt.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.chooseFutureTime)),
      );
      return;
    }
    await _run(_api.addSlot(scheduledAt));
  }

  Future<void> _openBooking() {
    final open = _appointments
        .where((item) => item.status == 'available')
        .toList();
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => _OpenTimesPage(
          appointments: open,
          onMessage: (appointment) => _openChat(
            userId: appointment.doctorId,
            fullName: appointment.doctorName,
            avatarBase64: appointment.doctorAvatarBase64,
          ),
          onBook: (appointment) async {
            final booked = await _book(appointment);
            if (booked && routeContext.mounted) {
              Navigator.of(routeContext).pop();
            }
          },
        ),
      ),
    );
  }

  Future<bool> _book(AppointmentRecord appointment) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const _ReasonDialog(),
    );
    if (reason == null || !mounted) {
      return false;
    }
    final confirmed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => _ConfirmVisitPage(
          appointment: appointment,
          reason: reason,
        ),
      ),
    );
    if (confirmed != true || !mounted) {
      return false;
    }
    try {
      await _api.book(appointment.id, reason);
      if (!mounted) {
        return false;
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PaymentScreen(
            authService: widget.authService,
            user: widget.user,
          ),
        ),
      );
      if (!mounted) {
        return false;
      }
      if (ThemeScope.of(context).actionNotices) {
        await ActionNotices.add(
          '${appointment.doctorName} · ${appointment.scheduledAt.toLocal()}',
        );
      }
      await _load(showSpinner: false);
      return true;
    } on AppointmentException catch (error) {
      if (!mounted) {
        return false;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizeMessage(context.l10n, error.message))),
      );
      return false;
    }
  }

  void _openChat({
    required String userId,
    required String fullName,
    required String avatarBase64,
  }) {
    if (userId.isEmpty) {
      return;
    }
    openDirectChat(
      context,
      authService: widget.authService,
      token: widget.user.token,
      userId: userId,
      fullName: fullName,
      avatarBase64: avatarBase64,
    );
  }

  Future<void> _cancel(AppointmentRecord appointment) async {
    final l10n = context.l10n;
    final confirmed = await _confirm(
      title: l10n.confirmCancelTitle,
      message: _cancelWarning(l10n, appointment),
      confirmLabel: widget.user.role == 'patient'
          ? l10n.cancelBooking
          : l10n.cancelSlot,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _run(_api.cancel(appointment.id));
  }

  Future<void> _complete(AppointmentRecord appointment) async {
    final note = await showDialog<String>(
      context: context,
      builder: (context) => const _NoteDialog(),
    );
    if (note == null || !mounted) {
      return;
    }
    await _run(_api.complete(appointment.id, note));
  }

  Future<void> _rate(AppointmentRecord appointment, int stars) async {
    await _run(_api.rate(appointment.id, stars));
  }

  String _cancelWarning(AppLocalizations l10n, AppointmentRecord appointment) {
    if (widget.user.role == 'patient') {
      final free =
          appointment.scheduledAt.difference(DateTime.now()) >=
          const Duration(days: 1);
      if (free) {
        return '${l10n.confirmCancelBookingMessage}\n\n${l10n.freeCancelNote}';
      }
      return l10n.confirmCancelBookingMessage;
    }
    if (appointment.status == 'available') {
      return l10n.confirmCancelSlotMessage;
    }
    return l10n.confirmCancelVisitMessage;
  }

  Future<void> _remove(AppointmentRecord appointment) async {
    final l10n = context.l10n;
    final confirmed = await _confirm(
      title: l10n.confirmRemoveTitle,
      message: l10n.confirmRemoveMessage,
      confirmLabel: l10n.remove,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _run(_api.remove(appointment.id));
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final answer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(message),
              const SizedBox(height: 20),
              Align(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.surfaceContainerHighest,
                    foregroundColor: scheme.onSurfaceVariant,
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(dialogContext.l10n.keep),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(confirmLabel),
              ),
            ],
          ),
        );
      },
    );
    return answer ?? false;
  }
}

class _DoctorSchedule extends StatelessWidget {
  const _DoctorSchedule({
    required this.appointments,
    required this.onAdd,
    required this.onCancel,
    required this.onComplete,
    required this.onRemove,
    required this.onMessage,
  });

  final List<AppointmentRecord> appointments;
  final VoidCallback onAdd;
  final Future<void> Function(AppointmentRecord appointment) onCancel;
  final Future<void> Function(AppointmentRecord appointment) onComplete;
  final Future<void> Function(AppointmentRecord appointment) onRemove;
  final void Function(AppointmentRecord appointment) onMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (appointments.isEmpty) {
      return _Message(
        icon: Icons.event_busy_outlined,
        title: l10n.noAppointment,
        message: l10n.noAppointmentYet,
        actionKey: const Key('addTimeSlot'),
        actionLabel: l10n.makeAppointment,
        onAction: onAdd,
      );
    }

    return _AppointmentBrowser(
      appointments: appointments,
      action: FilledButton.icon(
        key: const Key('addTimeSlot'),
        onPressed: onAdd,
        icon: const Icon(Icons.add),
        label: Text(l10n.makeAppointment),
      ),
      cardBuilder: (appointment) {
        final open = appointment.status == 'available';
        final booked = appointment.status == 'scheduled';
        final hasPatient = appointment.patientId.isNotEmpty;
        return _AppointmentCard(
          appointment: appointment,
          detail: hasPatient
              ? appointment.reason
              : open
              ? l10n.openForPatients
              : l10n.patientLine(appointment.patientName ?? l10n.unknown),
          showPatient: hasPatient,
          onMessage: hasPatient ? () => onMessage(appointment) : null,
          actionLabel: open || booked ? l10n.cancelSlot : null,
          onAction: open || booked ? () => onCancel(appointment) : null,
          onComplete: booked ? () => onComplete(appointment) : null,
          onRemove: appointment.status == 'cancelled'
              ? () => onRemove(appointment)
              : null,
        );
      },
    );
  }
}

class _MyAppointments extends StatelessWidget {
  const _MyAppointments({
    required this.appointments,
    required this.onOpenBooking,
    required this.onCancel,
    required this.onRate,
    required this.onRemove,
    required this.onMessage,
  });

  final List<AppointmentRecord> appointments;
  final VoidCallback onOpenBooking;
  final Future<void> Function(AppointmentRecord appointment) onCancel;
  final Future<void> Function(AppointmentRecord appointment, int stars) onRate;
  final Future<void> Function(AppointmentRecord appointment) onRemove;
  final void Function(AppointmentRecord appointment) onMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (appointments.isEmpty) {
      return _Message(
        icon: Icons.event_busy_outlined,
        title: l10n.noAppointment,
        message: l10n.noAppointmentYet,
        actionKey: const Key('openBookingButton'),
        actionLabel: l10n.bookAppointment,
        onAction: onOpenBooking,
      );
    }

    return _AppointmentBrowser(
      appointments: appointments,
      action: FilledButton(
        key: const Key('openBookingButton'),
        onPressed: onOpenBooking,
        child: Text(l10n.bookAppointment),
      ),
      cardBuilder: (appointment) {
        return _AppointmentCard(
          appointment: appointment,
          detail: appointment.reason.isEmpty
              ? localizedSpecialtyLine(l10n, appointment.doctorSpecialty)
              : appointment.reason,
          showDoctor: true,
          onMessage: appointment.doctorId.isEmpty
              ? null
              : () => onMessage(appointment),
          actionLabel: appointment.status == 'scheduled' ? l10n.cancelBooking : null,
          onAction: appointment.status == 'scheduled'
              ? () => onCancel(appointment)
              : null,
          onRate: appointment.status == 'completed' && appointment.patientRating == null
              ? (stars) => onRate(appointment, stars)
              : null,
          onRemove: appointment.status == 'cancelled'
              ? () => onRemove(appointment)
              : null,
        );
      },
    );
  }
}

class _OpenTimesPage extends StatefulWidget {
  const _OpenTimesPage({
    required this.appointments,
    required this.onBook,
    required this.onMessage,
  });

  final List<AppointmentRecord> appointments;
  final Future<void> Function(AppointmentRecord appointment) onBook;
  final void Function(AppointmentRecord appointment) onMessage;

  @override
  State<_OpenTimesPage> createState() => _OpenTimesPageState();
}

class _OpenTimesPageState extends State<_OpenTimesPage> {
  final _doctorName = TextEditingController();
  String _doctorType = '';
  AppointmentSort _sort = AppointmentSort.soonest;

  @override
  void dispose() {
    _doctorName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final easy = ThemeScope.of(context).easyMode;
    final query = AppointmentQuery(
      doctorName: easy ? '' : _doctorName.text,
      doctorType: easy || _doctorType.isEmpty ? null : _doctorType,
      sort: easy ? AppointmentSort.soonest : _sort,
    );
    final open = filterAppointments(widget.appointments, query);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookAppointment)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!easy) ...[
          TextField(
            key: const Key('doctorNameSearch'),
            controller: _doctorName,
            decoration: InputDecoration(
              hintText: l10n.doctorName,
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          _FilterMenu<String>(
            fieldKey: const Key('doctorTypeFilter'),
            label: l10n.doctorTypeLabel,
            value: _doctorType,
            items: [
              DropdownMenuItem(value: '', child: Text(l10n.allTypes)),
              for (final type in doctorTypes)
                DropdownMenuItem(
                  value: type,
                  child: Text(localizedDoctorType(l10n, type)),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _doctorType = value);
              }
            },
          ),
          const SizedBox(height: 12),
          _FilterMenu<AppointmentSort>(
            fieldKey: const Key('appointmentSort'),
            label: l10n.sort,
            value: _sort,
            items: [
              DropdownMenuItem(
                value: AppointmentSort.soonest,
                child: Text(l10n.soonest),
              ),
              DropdownMenuItem(
                value: AppointmentSort.latest,
                child: Text(l10n.latest),
              ),
              DropdownMenuItem(
                value: AppointmentSort.nameAscending,
                child: Text(l10n.nameAz),
              ),
              DropdownMenuItem(
                value: AppointmentSort.nameDescending,
                child: Text(l10n.nameZa),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _sort = value);
              }
            },
          ),
          ],
          const SizedBox(height: 16),
          Text(l10n.openTimes, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (open.isEmpty)
            _InlineNote(
              query.isFiltering
                  ? l10n.noOpenTimesMatch
                  : l10n.noOpenTimes,
            ),
          for (final appointment in open) ...[
            _AppointmentCard(
              appointment: appointment,
              detail: localizedSpecialtyLine(l10n, appointment.doctorSpecialty),
              showDoctor: true,
              onMessage: appointment.doctorId.isEmpty
                  ? null
                  : () => widget.onMessage(appointment),
              actionLabel: l10n.book,
              onAction: () => widget.onBook(appointment),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

void _showDoctorProfile(
  BuildContext context,
  AppointmentRecord appointment, {
  VoidCallback? onMessage,
}) {
  final types = appointment.doctorTypes;
  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final text = dialogContext.l10n;
      return SelectionArea(
        child: AlertDialog(
          title: Text(text.doctorProfile),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DoctorMark(appointment: appointment, radius: 36),
              const SizedBox(height: 12),
              Text(
                appointment.doctorName,
                textAlign: TextAlign.center,
                style: Theme.of(dialogContext).textTheme.titleLarge,
              ),
              if (types.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in types)
                      Chip(label: Text(localizedDoctorType(text, type))),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Text(
                appointment.doctorDescription.trim().isEmpty
                    ? text.noDescription
                    : appointment.doctorDescription.trim(),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          if (onMessage != null)
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onMessage();
              },
              child: Text(text.messageAction),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(text.close),
          ),
        ],
      ),
      );
    },
  );
}

void _showPatientProfile(
  BuildContext context,
  AppointmentRecord appointment, {
  VoidCallback? onMessage,
}) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final text = dialogContext.l10n;
      final description = appointment.patientDescription.trim();
      return SelectionArea(
        child: AlertDialog(
          title: Text(text.patientProfile),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PatientMark(appointment: appointment, radius: 36),
              const SizedBox(height: 12),
              Text(
                appointment.patientName ?? text.unknown,
                textAlign: TextAlign.center,
                style: Theme.of(dialogContext).textTheme.titleLarge,
              ),
              if (appointment.patientAllergies.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(text.allergies, style: Theme.of(dialogContext).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final allergy in appointment.patientAllergies)
                      Chip(label: Text(allergy)),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Text(
                description.isEmpty ? text.noDescription : description,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          if (onMessage != null)
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onMessage();
              },
              child: Text(text.messageAction),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(text.close),
          ),
        ],
      ),
      );
    },
  );
}

class _FilterMenu<T> extends StatelessWidget {
  const _FilterMenu({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final Key fieldKey;
  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          key: fieldKey,
          value: value,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _AdminSchedule extends StatelessWidget {
  const _AdminSchedule({required this.appointments});

  final List<AppointmentRecord> appointments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (appointments.isEmpty) {
      return _Message(
        icon: Icons.event_busy_outlined,
        title: l10n.noAppointmentsYet,
        message: l10n.doctorsHaveNotPublished,
      );
    }
    return _AppointmentBrowser(
      appointments: appointments,
      cardBuilder: (appointment) {
        final person = appointment.patientName ?? l10n.noPatientYet;
        return _AppointmentCard(
          appointment: appointment,
          detail: '${appointment.doctorName} · $person',
        );
      },
    );
  }
}

enum _ScheduleView { calendar, list }

class _AppointmentBrowser extends StatefulWidget {
  const _AppointmentBrowser({
    required this.appointments,
    required this.cardBuilder,
    this.action,
  });

  final List<AppointmentRecord> appointments;
  final Widget Function(AppointmentRecord appointment) cardBuilder;
  final Widget? action;

  @override
  State<_AppointmentBrowser> createState() => _AppointmentBrowserState();
}

class _AppointmentBrowserState extends State<_AppointmentBrowser> {
  _ScheduleView _view = _ScheduleView.calendar;

  @override
  Widget build(BuildContext context) {
    final easy = ThemeScope.of(context).easyMode;
    final view = easy ? _ScheduleView.list : _view;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.action != null) ...[
                widget.action!,
                const SizedBox(height: 12),
              ],
              if (!easy)
              SegmentedButton<_ScheduleView>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _ScheduleView.calendar,
                    label: Text(context.l10n.calendar),
                    icon: const Icon(Icons.calendar_month_outlined),
                  ),
                  ButtonSegment(
                    value: _ScheduleView.list,
                    label: Text(context.l10n.list),
                    icon: const Icon(Icons.view_list_outlined),
                  ),
                ],
                selected: {_view},
                onSelectionChanged: (selected) {
                  setState(() => _view = selected.first);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: view == _ScheduleView.calendar
              ? _CalendarSchedule(
                  appointments: widget.appointments,
                  cardBuilder: widget.cardBuilder,
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: widget.appointments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return widget.cardBuilder(widget.appointments[index]);
                  },
                ),
        ),
      ],
    );
  }
}

class _CalendarSchedule extends StatefulWidget {
  const _CalendarSchedule({
    required this.appointments,
    required this.cardBuilder,
  });

  final List<AppointmentRecord> appointments;
  final Widget Function(AppointmentRecord appointment) cardBuilder;

  @override
  State<_CalendarSchedule> createState() => _CalendarScheduleState();
}

class _CalendarScheduleState extends State<_CalendarSchedule> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = preferredCalendarDay(widget.appointments);
    _month = DateTime(_selected.year, _selected.month);
  }

  @override
  void didUpdateWidget(covariant _CalendarSchedule oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previousIds = {for (final item in oldWidget.appointments) item.id};
    final added = [
      for (final item in widget.appointments)
        if (!previousIds.contains(item.id)) item,
    ]..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    if (added.isEmpty) {
      return;
    }
    final day = calendarDay(added.first.scheduledAt);
    _selected = day;
    _month = DateTime(day.year, day.month);
  }

  void _showMonth(DateTime month) {
    setState(() {
      _month = DateTime(month.year, month.month);
      _selected = preferredCalendarDayInMonth(widget.appointments, _month);
    });
  }

  @override
  Widget build(BuildContext context) {
    final marked = {
      for (final item in widget.appointments) calendarDay(item.scheduledAt),
    };
    final onDay = [
      for (final item in widget.appointments)
        if (calendarDay(item.scheduledAt) == _selected) item,
    ]..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    final scheme = Theme.of(context).colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final l10n = context.l10n;
    final weekdays = localizations.narrowWeekdays;
    final mondayFirst = [...weekdays.sublist(1), weekdays.first];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l10n.previousMonth,
              onPressed: () => _showMonth(DateTime(_month.year, _month.month - 1)),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                localizations.formatMonthYear(_month),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: l10n.nextMonth,
              onPressed: () => _showMonth(DateTime(_month.year, _month.month + 1)),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final label in mondayFirst)
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        _MonthDays(
          month: _month,
          selected: _selected,
          marked: marked,
          onSelect: (day) => setState(() => _selected = day),
        ),
        const SizedBox(height: 16),
        Text(
          localizations.formatMediumDate(_selected),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (onDay.isEmpty)
          Text(
            l10n.noAppointmentOnDay,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          )
        else
          for (final appointment in onDay) ...[
            widget.cardBuilder(appointment),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _MonthDays extends StatelessWidget {
  const _MonthDays({
    required this.month,
    required this.selected,
    required this.marked,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selected;
  final Set<DateTime> marked;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final first = DateTime(month.year, month.month);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1;
    final total = leading + days;
    final cells = total + (7 - total % 7) % 7;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisExtent: 44,
      ),
      itemBuilder: (context, index) {
        final dayNumber = index - leading + 1;
        if (dayNumber < 1 || dayNumber > days) {
          return const SizedBox.shrink();
        }
        final day = DateTime(month.year, month.month, dayNumber);
        final isSelected = day == selected;
        final hasAppointment = marked.contains(day);
        return InkWell(
          onTap: () => onSelect(day),
          borderRadius: BorderRadius.circular(22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: isSelected ? scheme.primary : null,
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: Center(
                    child: Text(
                      '$dayNumber',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isSelected ? scheme.onPrimary : null,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                width: 4,
                height: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: hasAppointment ? scheme.primary : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.mark,
    required this.name,
    required this.onProfile,
  });

  final Widget mark;
  final String name;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onProfile,
        child: Row(
          children: [
            mark,
            const SizedBox(width: 12),
            Expanded(
              child: Text(name, style: Theme.of(context).textTheme.titleSmall),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatientMark extends StatelessWidget {
  const _PatientMark({required this.appointment, this.radius = 22});

  final AppointmentRecord appointment;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (appointment.patientAvatarBase64.isNotEmpty) {
      return AccountAvatar(
        avatarBase64: appointment.patientAvatarBase64,
        radius: radius,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: Icon(Icons.person, size: radius, color: scheme.onPrimaryContainer),
    );
  }
}

class _DoctorMark extends StatelessWidget {
  const _DoctorMark({required this.appointment, this.radius = 22});

  final AppointmentRecord appointment;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (appointment.doctorAvatarBase64.isNotEmpty) {
      return AccountAvatar(
        avatarBase64: appointment.doctorAvatarBase64,
        radius: radius,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: Icon(
        Icons.medical_services_outlined,
        size: radius,
        color: scheme.onPrimaryContainer,
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appointment,
    required this.detail,
    this.actionLabel,
    this.onAction,
    this.onRemove,
    this.onMessage,
    this.onComplete,
    this.onRate,
    this.showDoctor = false,
    this.showPatient = false,
  });

  final AppointmentRecord appointment;
  final String detail;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onComplete;
  final ValueChanged<int>? onRate;
  final VoidCallback? onRemove;
  final VoidCallback? onMessage;
  final bool showDoctor;
  final bool showPatient;

  @override
  Widget build(BuildContext context) {
    final local = appointment.scheduledAt.toLocal();
    final date = MaterialLocalizations.of(context).formatMediumDate(local);
    final time = TimeOfDay.fromDateTime(local).format(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showDoctor)
              _ContactRow(
                mark: _DoctorMark(appointment: appointment),
                name: appointment.doctorRatingAverage == null
                    ? appointment.doctorName
                    : '${appointment.doctorName} · ${context.l10n.doctorRating(appointment.doctorRatingAverage!.toStringAsFixed(1))}',
                onProfile: () => _showDoctorProfile(
                  context,
                  appointment,
                  onMessage: onMessage,
                ),
              ),
            if (showPatient)
              _ContactRow(
                mark: _PatientMark(appointment: appointment),
                name: appointment.patientName ?? context.l10n.unknown,
                onProfile: () => _showPatientProfile(
                  context,
                  appointment,
                  onMessage: onMessage,
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '$date, $time',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    tooltip: context.l10n.remove,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    onPressed: onRemove,
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            if (detail.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(detail),
            ],
            const SizedBox(height: 4),
            Text(
              localizedStatus(context.l10n, appointment.status),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (appointment.visitNote.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('${context.l10n.visitNote}: ${appointment.visitNote}'),
            ],
            if (appointment.medicineWarning) ...[
              const SizedBox(height: 4),
              Text(
                context.l10n.medicineWarning,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (onComplete != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onComplete,
                  child: Text(context.l10n.markCompleted),
                ),
              ),
            ],
            if (onRate != null) ...[
              const SizedBox(height: 8),
              Text(context.l10n.rateVisit),
              Row(
                children: [
                  for (var stars = 1; stars <= 5; stars++)
                    IconButton(
                      tooltip: '$stars',
                      onPressed: () => onRate!(stars),
                      icon: const Icon(Icons.star_outline),
                    ),
                ],
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog();

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.bookThisTime),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 200,
        decoration: InputDecoration(
          labelText: l10n.reasonForVisit,
          errorText: _error == null ? null : localizeMessage(l10n, _error!),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
        FilledButton(
          onPressed: () {
            final reason = _controller.text.trim();
            if (reason.isEmpty) {
              setState(() => _error = 'Enter a short reason for the visit.');
              return;
            }
            Navigator.pop(context, reason);
          },
          child: Text(l10n.book),
        ),
      ],
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog();

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.visitNote),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 500,
        decoration: InputDecoration(labelText: l10n.visitNoteHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(l10n.saveAndComplete),
        ),
      ],
    );
  }
}

class _ConfirmVisitPage extends StatelessWidget {
  const _ConfirmVisitPage({required this.appointment, required this.reason});

  final AppointmentRecord appointment;
  final String reason;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final local = appointment.scheduledAt.toLocal();
    final date = MaterialLocalizations.of(context).formatMediumDate(local);
    final time = TimeOfDay.fromDateTime(local).format(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.confirmVisitTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(appointment.doctorName, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('$date, $time'),
          const SizedBox(height: 8),
          Text(reason),
          const SizedBox(height: 16),
          Text(l10n.confirmVisitBody),
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('confirmBookingButton'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.confirmAndBook),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionKey,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                key: actionKey,
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InlineNote extends StatelessWidget {
  const _InlineNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}
