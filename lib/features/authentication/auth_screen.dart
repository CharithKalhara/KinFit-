import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/widgets/kinfit_widgets.dart';
import 'auth_repository.dart';

enum AuthPage { login, register, reset }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.page, this.ncdTrack = false});
  final AuthPage page;
  final bool ncdTrack;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _password = TextEditingController(),
      _confirm = TextEditingController();
  bool _loading = false, _obscure = true;
  String? _error, _success;
  final _auth = AuthRepository();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _emailValidator(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email))
      return 'Enter a valid email address';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      switch (widget.page) {
        case AuthPage.login:
          await _auth.signIn(
            email: _email.text.trim(),
            password: _password.text,
          );
        case AuthPage.register:
          await _auth.register(
            name: _name.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
            ncdTrack: widget.ncdTrack,
          );
        case AuthPage.reset:
          await _auth.requestPasswordReset(_email.text.trim());
          if (mounted)
            setState(
              () => _success =
                  'If this address has an account, reset instructions will be sent.',
            );
      }
    } on Object catch (error) {
      if (mounted)
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final heading = switch (widget.page) {
      AuthPage.login => 'Welcome back',
      AuthPage.register => 'Create your account',
      AuthPage.reset => 'Reset your password',
    };
    final subtitle = switch (widget.page) {
      AuthPage.login => 'Sign in to your Kinfit account.',
      AuthPage.register =>
        widget.ncdTrack
            ? 'Create an account to apply for NCD movement support.'
            : 'Create your account for everyday movement coaching.',
      AuthPage.reset => 'We’ll send a reset link if an account exists.',
    };
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    return KinfitScaffold(
      body: SafeArea(
        child: AutofillGroup(
          child: Form(
            key: _formKey,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 30),
                  children: [
                    Row(
                      children: [
                        const KinfitLogoMark(size: 46, cornerRadius: 13),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'KinFit',
                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge?.copyWith(fontSize: 20),
                            ),
                            Text(
                              'MOVEMENT COACH',
                              style: TextStyle(
                                color: KinfitColors.muted,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.3,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        if (widget.page != AuthPage.login)
                          IconButton(
                            tooltip: 'Back to sign in',
                            onPressed: () => context.go('/auth/login'),
                            icon: const KinfitIcon(
                              Icons.arrow_back_ios_new_rounded,
                              color: KinfitColors.green,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 34),
                    Text(
                      heading,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 9),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: KinfitColors.softSurface,
                        borderRadius: BorderRadius.circular(isIOS ? 16 : 18),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: KinfitColors.green.withValues(alpha: .1),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: KinfitIcon(
                              widget.page == AuthPage.register &&
                                      widget.ncdTrack
                                  ? Icons.accessibility_new_rounded
                                  : Icons.directions_run_rounded,
                              color: KinfitColors.green,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.page == AuthPage.register &&
                                      widget.ncdTrack
                                  ? 'After signup, submit your approval letter and current prescription for review.'
                                  : widget.page == AuthPage.register
                                  ? 'General fitness selected. You can start setting up your routine after signup.'
                                  : 'Your in-room movement coach, ready when you are.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: KinfitColors.ink,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    if (widget.page == AuthPage.register) ...[
                      TextFormField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Name',
                          prefixIcon: KinfitIcon(Icons.person_outline),
                        ),
                        validator: (value) => (value?.trim().length ?? 0) < 2
                            ? 'Enter your name'
                            : null,
                      ),
                      const SizedBox(height: 13),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: widget.page == AuthPage.reset
                          ? TextInputAction.done
                          : TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        prefixIcon: KinfitIcon(Icons.mail_outline),
                      ),
                      validator: _emailValidator,
                    ),
                    if (widget.page != AuthPage.reset) ...[
                      const SizedBox(height: 13),
                      TextFormField(
                        controller: _password,
                        obscureText: _obscure,
                        textInputAction: widget.page == AuthPage.register
                            ? TextInputAction.next
                            : TextInputAction.done,
                        autofillHints: widget.page == AuthPage.login
                            ? const [AutofillHints.password]
                            : const [AutofillHints.newPassword],
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const KinfitIcon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: KinfitIcon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) => (value?.length ?? 0) < 8
                            ? 'Use at least 8 characters'
                            : null,
                      ),
                    ],
                    if (widget.page == AuthPage.register) ...[
                      const SizedBox(height: 13),
                      TextFormField(
                        controller: _confirm,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Confirm password',
                          prefixIcon: KinfitIcon(Icons.lock_outline),
                        ),
                        validator: (value) => value != _password.text
                            ? 'Passwords do not match'
                            : null,
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 15),
                      _messageBox(_error!, isError: true),
                    ],
                    if (_success != null) ...[
                      const SizedBox(height: 15),
                      _messageBox(_success!, isError: false),
                    ],
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: _loading
                          ? 'Please wait…'
                          : widget.page == AuthPage.login
                          ? 'Sign in'
                          : widget.page == AuthPage.register
                          ? 'Create account'
                          : 'Send reset link',
                      onPressed: _loading ? null : _submit,
                      icon: Icons.arrow_forward_rounded,
                    ),
                    if (widget.page == AuthPage.login)
                      Center(
                        child: KinfitTextButton(
                          onPressed: () => context.push('/auth/reset'),
                          label: 'Forgot password?',
                        ),
                      ),
                    if (widget.page != AuthPage.reset)
                      Center(
                        child: KinfitTextButton(
                          onPressed: () => context.push(
                            widget.page == AuthPage.login
                                ? '/auth/register'
                                : '/auth/login',
                          ),
                          label: widget.page == AuthPage.login
                              ? 'New to Kinfit? Create an account'
                              : 'Already have an account? Sign in',
                        ),
                      ),
                    const SizedBox(height: 18),
                    Text(
                      widget.page == AuthPage.register && widget.ncdTrack
                          ? 'Your documents are stored privately and reviewed before NCD exercises are enabled.'
                          : 'Your account is protected by Firebase. Workout history stays on this device.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: KinfitColors.muted,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _messageBox(String message, {required bool isError}) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: isError
          ? (KinfitColors.isDark
                ? const Color(0xFF2B1712)
                : const Color(0xFFFFEFEA))
          : KinfitColors.softSurface,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      message,
      style: TextStyle(
        color: isError ? const Color(0xFF9C352D) : KinfitColors.green,
        height: 1.35,
      ),
    ),
  );
}
