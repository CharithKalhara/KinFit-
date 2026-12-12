import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _passwordValidator(String? value) =>
      (value?.length ?? 0) < 8 ? 'Use at least 8 characters' : null;

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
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
          if (mounted) {
            setState(
              () => _success =
                  'If this address has an account, reset instructions will be sent.',
            );
          }
      }
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    if (isIOS && widget.page == AuthPage.login) return _iosLogin(context);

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
                          if (isIOS)
                            CupertinoButton(
                              padding: const EdgeInsets.all(8),
                              onPressed: () => context.go('/auth/login'),
                              child: const KinfitIcon(
                                Icons.arrow_back_ios_new_rounded,
                                color: KinfitColors.green,
                              ),
                            )
                          else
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
                      if (isIOS)
                        _iosField(
                          controller: _name,
                          label: 'Name',
                          symbol: 'person',
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          validator: (value) => (value?.trim().length ?? 0) < 2
                              ? 'Enter your name'
                              : null,
                        )
                      else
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
                    if (isIOS)
                      _iosField(
                        controller: _email,
                        label: 'Email address',
                        symbol: 'envelope',
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: widget.page == AuthPage.reset
                            ? TextInputAction.done
                            : TextInputAction.next,
                        validator: _emailValidator,
                      )
                    else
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
                      if (isIOS)
                        _iosField(
                          controller: _password,
                          label: 'Password',
                          symbol: 'lock',
                          obscureText: _obscure,
                          showVisibilityButton: true,
                          onToggleVisibility: () =>
                              setState(() => _obscure = !_obscure),
                          textInputAction: widget.page == AuthPage.register
                              ? TextInputAction.next
                              : TextInputAction.done,
                          autofillHints: widget.page == AuthPage.login
                              ? const [AutofillHints.password]
                              : const [AutofillHints.newPassword],
                          validator: _passwordValidator,
                        )
                      else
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
                          validator: _passwordValidator,
                        ),
                    ],
                    if (widget.page == AuthPage.register) ...[
                      const SizedBox(height: 13),
                      if (isIOS)
                        _iosField(
                          controller: _confirm,
                          label: 'Confirm password',
                          symbol: 'lock',
                          obscureText: _obscure,
                          textInputAction: TextInputAction.done,
                          validator: (value) => value != _password.text
                              ? 'Passwords do not match'
                              : null,
                        )
                      else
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

  static const _loginHeaderColor = Color(0xFF123D32);

  Widget _iosLogin(BuildContext context) =>
      AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: CupertinoPageScaffold(
          backgroundColor: KinfitColors.surface,
          child: DefaultTextStyle(
            style: Theme.of(context).textTheme.bodyMedium!,
            child: Column(
              children: [
                ColoredBox(
                  color: _loginHeaderColor,
                  child: SizedBox(
                    width: double.infinity,
                    height: MediaQuery.paddingOf(context).top,
                  ),
                ),
                Expanded(
                  child: SafeArea(
                    top: false,
                    child: AutofillGroup(
                      child: Form(
                        key: _formKey,
                        child: ListView(
                          padding: EdgeInsets.zero,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          children: [
                            _iosLoginHeader(context),
                            _iosLoginPanel(context),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _iosLoginHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ColoredBox(
      color: _loginHeaderColor,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: _loading ? null : () => context.go('/'),
                    child: const KinfitIcon(
                      Icons.arrow_back_ios_new_rounded,
                      color: CupertinoColors.white,
                      size: 20,
                      semanticLabel: 'Back to account options',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(child: KinfitLogoMark(size: 48, cornerRadius: 14)),
                const SizedBox(height: 12),
                Text(
                  'KinFit',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium?.copyWith(
                    color: CupertinoColors.white,
                    fontSize: 36,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your in-room movement coach',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFD1E8DD),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _iosLoginPanel(BuildContext context) {
    final linkColor = KinfitColors.isDark
        ? const Color(0xFF82D3AF)
        : KinfitColors.green;
    return ColoredBox(
      color: _loginHeaderColor,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: KinfitColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Sign in',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _iosField(
                    controller: _email,
                    label: 'Email address',
                    symbol: 'envelope',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [
                      AutofillHints.username,
                      AutofillHints.email,
                    ],
                    validator: _emailValidator,
                  ),
                  const SizedBox(height: 12),
                  _iosField(
                    controller: _password,
                    label: 'Password',
                    symbol: 'lock',
                    obscureText: _obscure,
                    showVisibilityButton: true,
                    onToggleVisibility: () =>
                        setState(() => _obscure = !_obscure),
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    validator: _passwordValidator,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      foregroundColor: linkColor,
                      onPressed: _loading
                          ? null
                          : () => context.push('/auth/reset'),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                  if (_error != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: _messageBox(_error!, isError: true),
                    ),
                    const SizedBox(height: 12),
                  ],
                  CupertinoButton.filled(
                    minimumSize: const Size(44, 52),
                    borderRadius: BorderRadius.circular(14),
                    foregroundColor: CupertinoColors.white,
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? Semantics(
                            label: 'Signing in',
                            liveRegion: true,
                            child: const CupertinoActivityIndicator(),
                          )
                        : const Text('Sign in'),
                  ),
                  const SizedBox(height: 22),
                  Divider(height: 1, color: KinfitColors.line),
                  const SizedBox(height: 12),
                  CupertinoButton(
                    foregroundColor: linkColor,
                    onPressed: _loading ? null : () => context.go('/'),
                    child: const Text('Create an account'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _iosField({
    required TextEditingController controller,
    required String label,
    required String symbol,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Iterable<String>? autofillHints,
    bool obscureText = false,
    bool showVisibilityButton = false,
    VoidCallback? onToggleVisibility,
    ValueChanged<String>? onFieldSubmitted,
  }) => Container(
    decoration: BoxDecoration(
      color: KinfitColors.surface,
      border: Border.all(color: KinfitColors.line),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Expanded(
          child: CupertinoTextFormFieldRow(
            controller: controller,
            placeholder: label,
            prefix: Padding(
              padding: const EdgeInsets.only(right: 9),
              child: KinfitIcon(switch (symbol) {
                'person' => Icons.person_outline,
                'envelope' => Icons.mail_outline,
                _ => Icons.lock_outline,
              }),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: const BoxDecoration(),
            style: TextStyle(color: KinfitColors.ink, fontSize: 16),
            placeholderStyle: TextStyle(color: KinfitColors.muted),
            cursorColor: KinfitColors.green,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            autofillHints: autofillHints,
            obscureText: obscureText,
            autocorrect: symbol == 'person',
            enableSuggestions: symbol == 'person',
            onFieldSubmitted: onFieldSubmitted,
            validator: validator,
          ),
        ),
        if (showVisibilityButton)
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: const Size(44, 44),
            onPressed: onToggleVisibility,
            child: KinfitIcon(
              obscureText
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: KinfitColors.muted,
              size: 20,
              semanticLabel: obscureText ? 'Show password' : 'Hide password',
            ),
          ),
      ],
    ),
  );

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
        color: isError
            ? (KinfitColors.isDark
                  ? const Color(0xFFFFAB9E)
                  : const Color(0xFF9C352D))
            : KinfitColors.green,
        height: 1.35,
      ),
    ),
  );
}
