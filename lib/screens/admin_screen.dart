import 'package:flutter/material.dart';

import '../language/ui_text.dart';
import '../services/admin_api.dart';
import '../services/auth_service.dart';
import '../services/doctor_types.dart';

/// Django-Admin-style management panel for the `admin` role.
///
/// Wide windows show a collection sidebar alongside the change list.
/// Narrow windows open the collection overview first, then drill into a list
/// and an edit form.
class AdminScreen extends StatefulWidget {
  const AdminScreen({
    super.key,
    required this.authService,
    required this.user,
  });

  final AuthService authService;
  final SignedInUser user;

  static const wideBreakpoint = 840.0;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late final AdminApi _api = AdminApi(
    authService: widget.authService,
    token: widget.user.token,
  );
  final _search = TextEditingController();

  List<AdminCollectionSummary> _collections = const [];
  String? _selectedKey;
  AdminCollectionList? _list;
  String _statusFilter = '';
  bool _loadingOverview = true;
  bool _loadingRecords = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOverview();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadOverview({bool keepSelection = false}) async {
    setState(() {
      _loadingOverview = true;
      _error = null;
    });
    try {
      final collections = await _api.overview();
      if (!mounted) {
        return;
      }
      setState(() {
        _collections = collections;
        _loadingOverview = false;
      });
      final wide = MediaQuery.sizeOf(context).width >= AdminScreen.wideBreakpoint;
      if (keepSelection && _selectedKey != null) {
        await _loadRecords(_selectedKey!);
      } else if (wide && _selectedKey == null && collections.isNotEmpty) {
        await _selectCollection(collections.first.key);
      }
    } on AdminException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error.message;
        _loadingOverview = false;
      });
    }
  }

  Future<void> _selectCollection(String key) async {
    setState(() {
      _selectedKey = key;
      _statusFilter = '';
      _search.clear();
    });
    await _loadRecords(key);
  }

  Future<void> _loadRecords(String key) async {
    setState(() {
      _loadingRecords = true;
      _error = null;
    });
    try {
      final result = await _api.list(
        key,
        query: _search.text,
        status: _statusFilter,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _list = result;
        _loadingRecords = false;
      });
    } on AdminException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error.message;
        _loadingRecords = false;
      });
    }
  }

  Future<void> _openEditor(AdminRecord record) async {
    final key = _selectedKey;
    final list = _list;
    if (key == null || list == null) {
      return;
    }
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => _AdminRecordEditPage(
          api: _api,
          collection: key,
          readOnly: list.readOnly,
          record: record,
        ),
      ),
    );
    if (changed == true && mounted) {
      await _loadOverview(keepSelection: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = MediaQuery.sizeOf(context).width >= AdminScreen.wideBreakpoint;
    final selected = _selectedKey;

    return Scaffold(
      appBar: AppBar(
        leading: !wide && selected != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() {
                  _selectedKey = null;
                  _list = null;
                }),
              )
            : null,
        title: Text(
          !wide && selected != null
              ? _collectionLabel(l10n, selected)
              : l10n.adminPanel,
        ),
        actions: [
          IconButton(
            tooltip: l10n.retry,
            onPressed: () => _loadOverview(keepSelection: selected != null),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loadingOverview && _collections.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _collections.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(localizeMessage(l10n, _error!), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => _loadOverview(),
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            )
          : wide
          ? Row(
              children: [
                SizedBox(
                  width: 270,
                  child: _CollectionList(
                    collections: _collections,
                    selectedKey: selected,
                    onSelect: _selectCollection,
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _recordsPane(l10n)),
              ],
            )
          : selected == null
          ? _CollectionList(
              collections: _collections,
              selectedKey: null,
              onSelect: _selectCollection,
            )
          : _recordsPane(l10n),
    );
  }

  Widget _recordsPane(AppLocalizations l10n) {
    final key = _selectedKey;
    if (key == null) {
      return Center(child: Text(l10n.adminCollections));
    }
    final list = _list;
    final statuses = list?.statuses ?? const <String>[];
    final records = list?.records ?? const <AdminRecord>[];
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('adminSearchField'),
                  controller: _search,
                  decoration: InputDecoration(
                    hintText: l10n.adminSearchHint,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              setState(() => _search.clear());
                              _loadRecords(key);
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _loadRecords(key),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                key: const Key('adminSearchButton'),
                tooltip: l10n.adminSearchHint,
                onPressed: () => _loadRecords(key),
                icon: const Icon(Icons.search),
              ),
            ],
          ),
        ),
        if (statuses.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l10n.adminAllStatuses),
                  selected: _statusFilter.isEmpty,
                  onSelected: (_) {
                    setState(() => _statusFilter = '');
                    _loadRecords(key);
                  },
                ),
                for (final status in statuses) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(status),
                    selected: _statusFilter == status,
                    onSelected: (_) {
                      setState(() => _statusFilter = status);
                      _loadRecords(key);
                    },
                  ),
                ],
              ],
            ),
          ),
        if (list?.readOnly == true)
          Material(
            color: scheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                l10n.adminReadOnlyNote,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
        const Divider(height: 1),
        Expanded(
          child: _loadingRecords
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(localizeMessage(l10n, _error!)),
                  ),
                )
              : records.isEmpty
              ? Center(child: Text(l10n.adminNoRecords))
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: records.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final record = records[index];
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        title: Text(
                          record.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          record.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (record.status.isNotEmpty)
                              _StatusChip(status: record.status),
                            const SizedBox(width: 4),
                            Icon(
                              list?.readOnly == true
                                  ? Icons.visibility_outlined
                                  : Icons.edit_outlined,
                              size: 18,
                            ),
                          ],
                        ),
                        onTap: () => _openEditor(record),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _CollectionList extends StatelessWidget {
  const _CollectionList({
    required this.collections,
    required this.selectedKey,
    required this.onSelect,
  });

  final List<AdminCollectionSummary> collections;
  final String? selectedKey;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
          child: Text(
            l10n.adminCollections,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final item in collections)
          Card(
            elevation: selectedKey == item.key ? 0 : null,
            color: selectedKey == item.key ? scheme.primaryContainer : null,
            margin: const EdgeInsets.only(bottom: 8),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              key: Key('adminCollection_${item.key}'),
              leading: Icon(_collectionIcon(item.key)),
              title: Text(_collectionLabel(l10n, item.key)),
              subtitle: item.readOnly ? Text(l10n.adminReadOnly) : null,
              trailing: Chip(
                visualDensity: VisualDensity.compact,
                label: Text('${item.count}'),
              ),
              onTap: () => onSelect(item.key),
            ),
          ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}

class _AdminRecordEditPage extends StatefulWidget {
  const _AdminRecordEditPage({
    required this.api,
    required this.collection,
    required this.readOnly,
    required this.record,
  });

  final AdminApi api;
  final String collection;
  final bool readOnly;
  final AdminRecord record;

  @override
  State<_AdminRecordEditPage> createState() => _AdminRecordEditPageState();
}

class _AdminRecordEditPageState extends State<_AdminRecordEditPage> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, bool> _booleans = {};
  final Map<String, String> _dropdowns = {};
  List<String> _specialties = [];
  DateTime? _scheduledAt;
  bool _saving = false;
  String? _error;

  Map<String, dynamic> get _f => widget.record.fields;

  @override
  void initState() {
    super.initState();
    _initFields();
  }

  void _initFields() {
    switch (widget.collection) {
      case 'appointments':
        _dropdowns['status'] = _str('status', 'available');
        _scheduledAt = DateTime.tryParse(_str('scheduledAt'));
        _ctrl('reason', _str('reason'));
        _ctrl('visitNote', _str('visitNote'));
      case 'users':
        _ctrl('fullName', _str('fullName'));
        _ctrl('email', _str('email'));
        _dropdowns['role'] = _str('role', 'patient');
        _ctrl('description', _str('description'));
        _ctrl('licenseNumber', _str('licenseNumber'));
        _ctrl('meetingRoomCode', _str('meetingRoomCode'));
        _ctrl('deliveryAddress', _str('deliveryAddress'));
        _ctrl('newPassword', '');
        final raw = _f['specialties'];
        if (raw is List) {
          _specialties = raw.whereType<String>().toList();
        }
      case 'consultations':
        _dropdowns['status'] = _str('status', 'scheduled');
        _ctrl('channelName', _str('channelName'));
        _booleans['waiting'] = _f['waiting'] == true;
        _booleans['admitted'] = _f['admitted'] == true;
      case 'deliveries':
        _dropdowns['status'] = _str('status', 'preparing');
        _ctrl('medicationName', _str('medicationName'));
        _ctrl('quantity', '${_f['quantity'] ?? 1}');
        _ctrl('destination', _str('destination'));
      case 'payments':
        _dropdowns['status'] = _str('status', 'pending');
        _dropdowns['purpose'] = _str('purpose', 'consultation');
        _ctrl('amount', '${_f['amount'] ?? 0}');
        _ctrl('provider', _str('provider'));
      case 'discussions':
        _dropdowns['status'] = _str('status', 'open');
        _ctrl('title', _str('title'));
        _ctrl('body', _str('body'));
      case 'discussion_comments':
        _ctrl('body', _str('body'));
        _booleans['seenByPatient'] = _f['seenByPatient'] == true;
      case 'health_readings':
        _dropdowns['metric'] = _str('metric', 'heart_rate');
        _ctrl('value', '${_f['value'] ?? 0}');
      case 'chatbot_messages':
        _ctrl('text', _str('text'));
    }
  }

  String _str(String key, [String fallback = '']) {
    final value = _f[key];
    if (value is String && value.isNotEmpty) {
      return value;
    }
    return fallback;
  }

  TextEditingController _ctrl(String key, String initial) {
    return _controllers.putIfAbsent(key, () => TextEditingController(text: initial));
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Map<String, Object?> _buildPayload() {
    switch (widget.collection) {
      case 'appointments':
        return {
          'status': _dropdowns['status'],
          if (_scheduledAt != null) 'scheduledAt': _scheduledAt!.toUtc().toIso8601String(),
          'reason': _controllers['reason']!.text,
          'visitNote': _controllers['visitNote']!.text,
        };
      case 'users':
        return {
          'fullName': _controllers['fullName']!.text,
          'email': _controllers['email']!.text,
          'role': _dropdowns['role'],
          'description': _controllers['description']!.text,
          'specialties': _specialties,
          'licenseNumber': _controllers['licenseNumber']!.text,
          'meetingRoomCode': _controllers['meetingRoomCode']!.text,
          'deliveryAddress': _controllers['deliveryAddress']!.text,
          if (_controllers['newPassword']!.text.isNotEmpty)
            'newPassword': _controllers['newPassword']!.text,
        };
      case 'consultations':
        return {
          'status': _dropdowns['status'],
          'channelName': _controllers['channelName']!.text,
          'waiting': _booleans['waiting'] ?? false,
          'admitted': _booleans['admitted'] ?? false,
        };
      case 'deliveries':
        return {
          'status': _dropdowns['status'],
          'medicationName': _controllers['medicationName']!.text,
          'quantity': int.tryParse(_controllers['quantity']!.text.trim()) ?? 0,
          'destination': _controllers['destination']!.text,
        };
      case 'payments':
        return {
          'status': _dropdowns['status'],
          'purpose': _dropdowns['purpose'],
          'amount': num.tryParse(_controllers['amount']!.text.trim()) ?? -1,
          'provider': _controllers['provider']!.text,
        };
      case 'discussions':
        return {
          'status': _dropdowns['status'],
          'title': _controllers['title']!.text,
          'body': _controllers['body']!.text,
        };
      case 'discussion_comments':
        return {
          'body': _controllers['body']!.text,
          'seenByPatient': _booleans['seenByPatient'] ?? false,
        };
      case 'health_readings':
        return {
          'metric': _dropdowns['metric'],
          'value': num.tryParse(_controllers['value']!.text.trim()) ?? -1,
        };
      case 'chatbot_messages':
        return {
          'text': _controllers['text']!.text,
        };
      default:
        return {};
    }
  }

  Future<void> _save() async {
    if (_saving || widget.readOnly) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.update(widget.collection, widget.record.id, _buildPayload());
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.adminSaved)),
      );
      Navigator.of(context).pop(true);
    } on AdminException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _delete() async {
    if (_saving || widget.readOnly) {
      return;
    }
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminDeleteRecord),
        content: Text(l10n.adminConfirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.keep),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(88, 44),
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.delete(widget.collection, widget.record.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminDeleted)),
      );
      Navigator.of(context).pop(true);
    } on AdminException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _pickScheduledAt() async {
    final current = (_scheduledAt ?? DateTime.now()).toLocal();
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) {
      return;
    }
    setState(() {
      _scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(_collectionLabel(l10n, widget.collection))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${l10n.adminRecordId}: ${widget.record.id}'),
                      if (widget.record.createdAt.isNotEmpty)
                        Text(
                          '${l10n.adminCreatedAt}: ${widget.record.createdAt}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ),
              if (widget.readOnly) ...[
                const SizedBox(height: 12),
                Material(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      l10n.adminReadOnlyNote,
                      style: TextStyle(color: scheme.onSecondaryContainer),
                    ),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  localizeMessage(l10n, _error!),
                  style: TextStyle(color: scheme.error),
                ),
              ],
              const SizedBox(height: 16),
              ..._formFields(l10n),
              if (!widget.readOnly) ...[
                const SizedBox(height: 24),
                FilledButton(
                  key: const Key('adminSaveButton'),
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? l10n.saving : l10n.adminSaveChanges),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  key: const Key('adminDeleteButton'),
                  style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
                  onPressed: _saving ? null : _delete,
                  child: Text(l10n.adminDeleteRecord),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _formFields(AppLocalizations l10n) {
    if (widget.readOnly) {
      return [
        for (final entry in _f.entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(entry.key),
            subtitle: Text('${entry.value ?? '-'}'),
          ),
      ];
    }

    switch (widget.collection) {
      case 'appointments':
        final scheduled = _scheduledAt?.toLocal().toString().substring(0, 16) ?? '-';
        return [
          _infoRow(l10n.doctor, _str('doctorName', '-')),
          _infoRow(l10n.patient, _str('patientName', '-')),
          const SizedBox(height: 8),
          _dropdown('status', 'Status', ['available', 'scheduled', 'completed', 'cancelled']),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickScheduledAt,
            icon: const Icon(Icons.schedule),
            label: Text('Scheduled at: $scheduled'),
          ),
          const SizedBox(height: 12),
          _textField('reason', 'Reason', maxLines: 2),
          const SizedBox(height: 12),
          _textField('visitNote', 'Visit note', maxLines: 3),
        ];
      case 'users':
        return [
          _infoRow(l10n.username, _str('username')),
          const SizedBox(height: 8),
          _textField('fullName', 'Full name'),
          const SizedBox(height: 12),
          _textField('email', l10n.email),
          const SizedBox(height: 12),
          _dropdown('role', 'Role', ['admin', 'doctor', 'patient']),
          const SizedBox(height: 12),
          _textField('description', l10n.description, maxLines: 2),
          const SizedBox(height: 12),
          if (_dropdowns['role'] == 'doctor') ...[
            Text('Specialties', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in doctorTypes)
                  FilterChip(
                    label: Text(localizedDoctorType(l10n, type)),
                    selected: _specialties.contains(type),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _specialties.add(type);
                        } else {
                          _specialties.remove(type);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _textField('licenseNumber', l10n.licenceNumber),
            const SizedBox(height: 12),
            _textField('meetingRoomCode', l10n.roomNumber),
            const SizedBox(height: 12),
          ],
          if (_dropdowns['role'] == 'patient') ...[
            _textField('deliveryAddress', l10n.deliveryAddress),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _controllers['newPassword'],
            obscureText: true,
            decoration: InputDecoration(
              labelText: l10n.newPassword,
              helperText: l10n.adminResetPasswordHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ];
      case 'consultations':
        return [
          _infoRow(l10n.doctor, _str('doctorName', '-')),
          _infoRow(l10n.patient, _str('patientName', '-')),
          const SizedBox(height: 8),
          _dropdown('status', 'Status', ['scheduled', 'live', 'ended']),
          const SizedBox(height: 12),
          _textField('channelName', l10n.roomNumber),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Waiting'),
            value: _booleans['waiting'] ?? false,
            onChanged: (value) => setState(() => _booleans['waiting'] = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Admitted'),
            value: _booleans['admitted'] ?? false,
            onChanged: (value) => setState(() => _booleans['admitted'] = value),
          ),
        ];
      case 'deliveries':
        return [
          _infoRow(l10n.patient, _str('patientName', '-')),
          const SizedBox(height: 8),
          _dropdown('status', 'Status', ['preparing', 'in_transit', 'delivered']),
          const SizedBox(height: 12),
          _textField('medicationName', l10n.medicineName),
          const SizedBox(height: 12),
          _textField('quantity', l10n.quantity, keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          _textField('destination', l10n.deliveryAddress),
        ];
      case 'payments':
        return [
          _infoRow(l10n.patient, _str('patientName', '-')),
          const SizedBox(height: 8),
          _dropdown('status', 'Status', ['pending', 'paid', 'failed']),
          const SizedBox(height: 12),
          _dropdown('purpose', 'Purpose', ['consultation', 'delivery']),
          const SizedBox(height: 12),
          _textField('amount', 'Amount (${_str('currency', 'HKD')})', keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          _textField('provider', 'Provider'),
        ];
      case 'discussions':
        return [
          _infoRow(l10n.patient, _str('patientName', '-')),
          const SizedBox(height: 8),
          _dropdown('status', 'Status', ['open', 'answered']),
          const SizedBox(height: 12),
          _textField('title', 'Title'),
          const SizedBox(height: 12),
          _textField('body', 'Question', maxLines: 4),
        ];
      case 'discussion_comments':
        return [
          _infoRow(l10n.doctor, _str('authorName', '-')),
          _infoRow(l10n.discussion, _str('discussionTitle', '-')),
          const SizedBox(height: 8),
          _textField('body', 'Reply', maxLines: 4),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Seen by patient'),
            value: _booleans['seenByPatient'] ?? false,
            onChanged: (value) => setState(() => _booleans['seenByPatient'] = value),
          ),
        ];
      case 'health_readings':
        return [
          _infoRow(l10n.patient, _str('patientName', '-')),
          const SizedBox(height: 8),
          _dropdown('metric', 'Metric', ['heart_rate', 'steps', 'blood_oxygen']),
          const SizedBox(height: 12),
          _textField('value', 'Value', keyboardType: TextInputType.number),
        ];
      case 'chatbot_messages':
        return [
          _infoRow('User', _str('userName', '-')),
          _infoRow('Speaker', _str('speaker', '-')),
          const SizedBox(height: 8),
          _textField('text', 'Message', maxLines: 5),
        ];
      default:
        return const [];
    }
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text('$label: $value', style: Theme.of(context).textTheme.bodyMedium),
    );
  }

  Widget _dropdown(String key, String label, List<String> options) {
    final current = _dropdowns[key];
    return DropdownButtonFormField<String>(
      key: Key('adminField_$key'),
      initialValue: options.contains(current) ? current : options.first,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final item in options)
          DropdownMenuItem(value: item, child: Text(item)),
      ],
      onChanged: (value) {
        if (value != null) {
          setState(() => _dropdowns[key] = value);
        }
      },
    );
  }

  Widget _textField(
    String key,
    String label, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextField(
      key: Key('adminField_$key'),
      controller: _controllers[key],
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

String _collectionLabel(AppLocalizations l10n, String key) {
  switch (key) {
    case 'appointments':
      return l10n.adminCollectionAppointments;
    case 'users':
      return l10n.adminCollectionUsers;
    case 'consultations':
      return l10n.adminCollectionConsultations;
    case 'deliveries':
      return l10n.adminCollectionDeliveries;
    case 'payments':
      return l10n.adminCollectionPayments;
    case 'discussions':
      return l10n.adminCollectionDiscussions;
    case 'discussion_comments':
      return l10n.adminCollectionComments;
    case 'sick_leave_certificates':
      return l10n.adminCollectionSickLeave;
    case 'health_readings':
      return l10n.adminCollectionHealth;
    case 'chatbot_messages':
      return l10n.adminCollectionChatbot;
    default:
      return key;
  }
}

IconData _collectionIcon(String key) {
  switch (key) {
    case 'appointments':
      return Icons.calendar_month_outlined;
    case 'users':
      return Icons.people_outline;
    case 'consultations':
      return Icons.video_camera_front_outlined;
    case 'deliveries':
      return Icons.local_shipping_outlined;
    case 'payments':
      return Icons.payments_outlined;
    case 'discussions':
      return Icons.forum_outlined;
    case 'discussion_comments':
      return Icons.comment_outlined;
    case 'sick_leave_certificates':
      return Icons.description_outlined;
    case 'health_readings':
      return Icons.monitor_heart_outlined;
    case 'chatbot_messages':
      return Icons.smart_toy_outlined;
    default:
      return Icons.storage_outlined;
  }
}
