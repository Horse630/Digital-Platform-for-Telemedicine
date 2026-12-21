import 'package:flutter/material.dart';

import '../language/language_settings.dart';
import '../language/ui_text.dart';
import '../services/auth_service.dart';
import '../services/session_store.dart';
import 'sign_up_screen.dart';
import 'welcome_screen.dart';

/// Sign-in screen.
///
/// [AuthService] sends the username and password to the Node API, which
/// checks them in MongoDB. A match opens a short welcome, then the shell.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authService = const AuthService()});

  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  String? _errorMessage;
  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_errorMessage == null) {
      return;
    }
    setState(() => _errorMessage = null);
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
        _errorMessage = null;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final user = await widget.authService.signIn(
        _username.text,
        _password.text,
      );
      SessionStore.save(user);
      if (!mounted) {
        return;
      }
      // Replace the login route so the system back button leaves the app.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => WelcomeScreen(
            user: user,
            authService: widget.authService,
          ),
        ),
      );
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _signInAs(String username, String password) async {
    _username.text = username;
    _password.text = password;
    await _submit();
  }

  void _openForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const _ForgotPasswordPage(),
      ),
    );
  }

  void _openSignUp() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SignUpScreen(authService: widget.authService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final errorMessage = _errorMessage;
    final l10n = context.l10n;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.primaryContainer.withValues(alpha: 0.7),
              const Color(0xFFF4F7F7),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final minHeight = (constraints.maxHeight - 48).clamp(
                0.0,
                double.infinity,
              );

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Material(
                        color: scheme.surface,
                        elevation: 1,
                        shadowColor: Colors.black26,
                        borderRadius: BorderRadius.circular(24),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Form(
                            key: _formKey,
                            autovalidateMode: _autovalidateMode,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const _LoginMark(),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.appTitle,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.appTagline,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: 24),
                                const _LoginLanguagePicker(),
                                const SizedBox(height: 24),
                                TextFormField(
                                  key: const Key('usernameField'),
                                  controller: _username,
                                  textInputAction: TextInputAction.next,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  autofillHints: const [AutofillHints.username],
                                  decoration: InputDecoration(
                                    labelText: l10n.username,
                                    prefixIcon: const Icon(Icons.person_outline),
                                  ),
                                  onChanged: (_) => _clearError(),
                                  onFieldSubmitted: (_) {
                                    _passwordFocus.requestFocus();
                                  },
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return l10n.enterUsername;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  key: const Key('passwordField'),
                                  controller: _password,
                                  focusNode: _passwordFocus,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  autofillHints: const [AutofillHints.password],
                                  decoration: InputDecoration(
                                    labelText: l10n.password,
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      tooltip: _obscurePassword
                                          ? l10n.showPassword
                                          : l10n.hidePassword,
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  onChanged: (_) => _clearError(),
                                  onFieldSubmitted: (_) => _submit(),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return l10n.enterPassword;
                                    }
                                    return null;
                                  },
                                ),
                                if (errorMessage != null) ...[
                                  const SizedBox(height: 12),
                                  Material(
                                    color: scheme.errorContainer,
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.error_outline,
                                            color: scheme.onErrorContainer,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              localizeMessage(l10n, errorMessage),
                                              key: const Key('loginError'),
                                              style: TextStyle(
                                                color: scheme.onErrorContainer,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 20),
                                FilledButton(
                                  key: const Key('loginButton'),
                                  onPressed: _submitting ? null : _submit,
                                  child: _submitting
                                      ? const SizedBox(
                                          height: 22,
                                          width: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(l10n.signIn),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.continueAs,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: scheme.onSurfaceVariant),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton(
                                      key: const Key('demoAdminButton'),
                                      onPressed: _submitting
                                          ? null
                                          : () => _signInAs('admin', 'Admin123!'),
                                      child: Text(l10n.admin),
                                    ),
                                    OutlinedButton(
                                      key: const Key('demoDoctorButton'),
                                      onPressed: _submitting
                                          ? null
                                          : () => _signInAs('doctor', 'Doctor123!'),
                                      child: Text(l10n.doctor),
                                    ),
                                    OutlinedButton(
                                      key: const Key('demoPatientButton'),
                                      onPressed: _submitting
                                          ? null
                                          : () => _signInAs(
                                              'patient',
                                              'Patient123!',
                                            ),
                                      child: Text(l10n.patient),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  key: const Key('forgotPasswordButton'),
                                  onPressed: _submitting ? null : _openForgotPassword,
                                  child: Text(l10n.forgotPassword),
                                ),
                                TextButton(
                                  key: const Key('createAccountButton'),
                                  onPressed: _submitting ? null : _openSignUp,
                                  child: Text(l10n.createAccount),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LoginLanguagePicker extends StatelessWidget {
  const _LoginLanguagePicker();

  @override
  Widget build(BuildContext context) {
    final language = LanguageScope.of(context);
    final code = LanguageSettings.codeFor(language.locale);
    return Wrap(
      key: const Key('loginLanguagePicker'),
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('English'),
          selected: code == 'en',
          onSelected: (_) => language.setLocale(
            LanguageSettings.localeFromCode('en'),
          ),
        ),
        ChoiceChip(
          label: const Text('繁體中文'),
          selected: code == 'zh_Hant',
          onSelected: (_) => language.setLocale(
            LanguageSettings.localeFromCode('zh_Hant'),
          ),
        ),
        ChoiceChip(
          label: const Text('简体中文'),
          selected: code == 'zh_Hans',
          onSelected: (_) => language.setLocale(
            LanguageSettings.localeFromCode('zh_Hans'),
          ),
        ),
      ],
    );
  }
}

class _LoginMark extends StatelessWidget {
  const _LoginMark();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Icon(
            Icons.medical_services_outlined,
            size: 36,
            color: scheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

class _ForgotPasswordPage extends StatefulWidget {
  const _ForgotPasswordPage();

  @override
  State<_ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<_ForgotPasswordPage> {
  static final _emailPattern = RegExp(r'^\S+@\S+\.\S+$');
  final _email = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _email.text.trim();
    if (!_emailPattern.hasMatch(value)) {
      setState(() => _error = context.l10n.enterValidEmail);
      return;
    }
    setState(() => _error = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.resetEmailNotSent)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.resetPasswordTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l10n.resetPasswordHint),
          const SizedBox(height: 16),
          TextField(
            key: const Key('forgotEmailField'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: l10n.email,
              border: const OutlineInputBorder(),
              errorText: _error,
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('sendResetLinkButton'),
            onPressed: _submit,
            child: Text(l10n.sendResetLink),
          ),
        ],
      ),
    );
  }
}
