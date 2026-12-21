import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../language/ui_text.dart';
import '../services/app_return.dart';
import '../services/auth_service.dart';
import '../services/payment_api.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({
    super.key,
    required this.authService,
    required this.user,
  });

  final AuthService authService;
  final SignedInUser user;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> with WidgetsBindingObserver {
  List<PaymentRecord> _rows = const [];
  String? _error;
  bool _loading = true;
  String? _payingId;

  PaymentApi get _api => PaymentApi(authService: widget.authService, token: widget.user.token);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _load();
    }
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
        _loading = false;
      });
    } on PaymentException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = 'The payment request failed.';
        _loading = false;
      });
    }
  }

  Future<void> _pay(PaymentRecord row) async {
    setState(() => _payingId = row.id);
    try {
      final url = await _api.checkout(row.id, returnUrl: appReturnUrl());
      final opened = await launchUrl(
        Uri.parse(url),
        mode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
        webOnlyWindowName: kIsWeb ? '_self' : null,
      );
      if (!opened && mounted) {
        setState(() => _error = 'The payment request failed.');
      }
    } on PaymentException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _payingId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.payment),
        actions: [
          IconButton(
            tooltip: l10n.refreshPayments,
            onPressed: _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l10n.paypalSandboxHint),
                const SizedBox(height: 12),
                if (_error != null)
                  Text(
                    localizeMessage(l10n, _error!),
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                if (_rows.isEmpty) Text(l10n.noPayments),
                for (final row in _rows)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '${row.currency} ${row.amount.toStringAsFixed(0)}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(_statusLabel(l10n, row.status)),
                          if (row.status != 'paid' && widget.user.role == 'patient') ...[
                            const SizedBox(height: 12),
                            FilledButton(
                              key: Key('pay-${row.id}'),
                              onPressed: _payingId == null ? () => _pay(row) : null,
                              child: Text(l10n.payWithPaypal),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  String _statusLabel(AppLocalizations l10n, String status) {
    switch (status) {
      case 'paid':
        return l10n.paymentPaid;
      case 'failed':
        return l10n.paymentFailed;
      default:
        return l10n.paymentPending;
    }
  }
}
