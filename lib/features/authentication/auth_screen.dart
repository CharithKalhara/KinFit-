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
    if (isIOS && widget.page != AuthPage.reset) return _iosAuth(context);

    if (widget.page == AuthPage.register) return _signUp(context);
    final isLogin = widget.page == AuthPage.login;
    final text = Theme.of(context).textTheme;
    return KinfitScaffold(
      appBar: KinfitAppBar(
        title: Text(isLogin ? 'Sign in' : 'Reset password'),
        useCupertino: isIOS,
      ),
      body: SafeArea(
        child: AutofillGroup(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: KinfitLogoMark(size: 46),
                ),
                const SizedBox(height: 20),
                Text(
                  isLogin ? 'Welcome back' : 'Reset your password',
                  style: text.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  isLogin
                      ? 'Sign in to your KinFit account.'
                      : 'We’ll send a reset link if an account exists.',
                  style: text.bodyLarge,
                ),
                const SizedBox(height: 24),
                _formField(
                  context,
                  controller: _email,
                  label: 'Email address',
                  symbol: 'envelope',
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: _emailValidator,
                  last: !isLogin,
                ),
                if (isLogin) ...[
                  const SizedBox(height: 14),
                  _passwordField(context, last: true),
                ],
                ..._formMessages(),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: _loading
                      ? 'Please wait…'
                      : isLogin
                      ? 'Sign in'
                      : 'Send reset link',
                  onPressed: _loading ? null : _submit,
                ),
                if (isLogin)
                  KinfitTextButton(
                    onPressed: () => context.push('/auth/reset'),
                    label: 'Forgot password?',
                  ),
                KinfitTextButton(
                  onPressed: _loading
                      ? null
                      : () => context.go(isLogin ? '/' : '/auth/login'),
                  label: isLogin ? 'Create an account' : 'Back to sign in',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _signUp(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: KinfitScaffold(
        backgroundColor: _authHeaderColor,
        body: SafeArea(
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.zero,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          tooltip: 'Back to experience selection',
                          onPressed: _loading ? null : () => context.go('/'),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const KinfitLogoMark(size: 42),
                        const SizedBox(height: 10),
                        Text(
                          'KinFit',
                          style: text.titleLarge?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 10),
                        Semantics(
                          header: true,
                          child: Text(
                            'Create your account',
                            style: text.headlineMedium?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.ncdTrack
                              ? 'NCD / arthritis support'
                              : 'General fitness',
                          style: text.bodyLarge?.copyWith(
                            color: const Color(0xFFD1E8DD),
                          ),
                        ),
                      ],
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: KinfitColors.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (widget.ncdTrack) ...[
                                _messageBox(
                                  'After creating your account, submit your approval letter and current prescription for review.',
                                  isError: false,
                                ),
                                const SizedBox(height: 18),
                              ],
                              _formField(
                                context,
                                controller: _name,
                                label: 'Full name',
                                symbol: 'person',
                                autofillHints: const [AutofillHints.name],
                                validator: (value) =>
                                    (value?.trim().length ?? 0) < 2
                                    ? 'Enter your name'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              _formField(
                                context,
                                controller: _email,
                                label: 'Email address',
                                symbol: 'envelope',
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                validator: _emailValidator,
                              ),
                              const SizedBox(height: 14),
                              _passwordField(context),
                              const SizedBox(height: 14),
                              _formField(
                                context,
                                controller: _confirm,
                                label: 'Confirm password',
                                symbol: 'lock',
                                obscureText: _obscure,
                                last: true,
                                validator: (value) => value != _password.text
                                    ? 'Passwords do not match'
                                    : null,
                              ),
                              ..._formMessages(),
                              const SizedBox(height: 20),
                              PrimaryButton(
                                label: _loading
                                    ? 'Creating account…'
                                    : 'Create account',
                                onPressed: _loading ? null : _submit,
                              ),
                              const SizedBox(height: 10),
                              Center(
                                child: KinfitTextButton(
                                  onPressed: _loading
                                      ? null
                                      : () => context.go('/auth/login'),
                                  label: 'Already have an account? Sign in',
                                ),
                              ),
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
        ),
      ),
    );
  }

  List<Widget> _formMessages() => [
    for (final (message, isError) in [(_error, true), (_success, false)])
      if (message != null)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Semantics(
            liveRegion: true,
            child: _messageBox(message, isError: isError),
          ),
        ),
  ];

  Widget _passwordField(BuildContext context, {bool last = false}) =>
      _formField(
        context,
        controller: _password,
        label: 'Password',
        symbol: 'lock',
        obscureText: _obscure,
        toggleVisibility: true,
        last: last,
        autofillHints: [
          widget.page == AuthPage.register
              ? AutofillHints.newPassword
              : AutofillHints.password,
        ],
        validator: _passwordValidator,
      );

  Widget _formField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required String symbol,
    required FormFieldValidator<String> validator,
    TextInputType? keyboardType,
    Iterable<String>? autofillHints,
    bool obscureText = false,
    bool toggleVisibility = false,
    bool last = false,
  }) {
    final capitalization = symbol == 'person'
        ? TextCapitalization.words
        : TextCapitalization.none;
    final action = last ? TextInputAction.done : TextInputAction.next;
    void toggle() => setState(() => _obscure = !_obscure);
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
          _iosField(
            controller: controller,
            label: label,
            symbol: symbol,
            validator: validator,
            keyboardType: keyboardType,
            textCapitalization: capitalization,
            textInputAction: action,
            autofillHints: autofillHints,
            obscureText: obscureText,
            showVisibilityButton: toggleVisibility,
            onToggleVisibility: toggle,
            onFieldSubmitted: last ? (_) => _submit() : null,
          ),
        ],
      );
    }
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      textInputAction: action,
      autofillHints: autofillHints,
      obscureText: obscureText,
      autocorrect: symbol == 'person',
      enableSuggestions: symbol == 'person',
      onFieldSubmitted: last ? (_) => _submit() : null,
      decoration: InputDecoration(
        labelText: label,
        errorMaxLines: 3,
        prefixIcon: KinfitIcon(_fieldIcon(symbol)),
        suffixIcon: toggleVisibility
            ? IconButton(
                tooltip: _obscure ? 'Show password' : 'Hide password',
                onPressed: toggle,
                icon: KinfitIcon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null,
      ),
    );
  }

  IconData _fieldIcon(String symbol) => switch (symbol) {
    'person' => Icons.person_outline,
    'envelope' => Icons.mail_outline,
    _ => Icons.lock_outline,
  };

  static const _authHeaderColor = Color(0xFF123D32);

  Widget _iosAuth(BuildContext context) =>
      AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: CupertinoPageScaffold(
          backgroundColor: KinfitColors.surface,
          child: DefaultTextStyle(
            style: Theme.of(context).textTheme.bodyMedium!,
            child: Column(
              children: [
                ColoredBox(
                  color: _authHeaderColor,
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
                          physics: widget.page == AuthPage.register
                              ? const ClampingScrollPhysics()
                              : null,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          children: [
                            _iosAuthHeader(context),
                            _iosAuthPanel(context),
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

  Widget _iosAuthHeader(BuildContext context) {
    final registering = widget.page == AuthPage.register;
    final textTheme = Theme.of(context).textTheme;
    return ColoredBox(
      color: _authHeaderColor,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 4, 24, registering ? 18 : 30),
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
                Center(
                  child: KinfitLogoMark(
                    size: registering ? 40 : 48,
                    cornerRadius: 14,
                  ),
                ),
                SizedBox(height: registering ? 7 : 12),
                Text(
                  'KinFit',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium?.copyWith(
                    color: CupertinoColors.white,
                    fontSize: registering ? 30 : 36,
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

  Widget _iosAuthPanel(BuildContext context) {
    final registering = widget.page == AuthPage.register;
    final linkColor = KinfitColors.isDark
        ? const Color(0xFF82D3AF)
        : KinfitColors.green;
    return ColoredBox(
      color: _authHeaderColor,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: KinfitColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                registering ? 20 : 26,
                24,
                registering ? 10 : 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      registering ? 'Create your account' : 'Sign in',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  if (registering) ...[
                    const SizedBox(height: 4),
                    Text(
                      widget.ncdTrack
                          ? 'NCD / arthritis support'
                          : 'General fitness',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (widget.ncdTrack) ...[
                      const SizedBox(height: 3),
                      Text(
                        'After sign-up, submit your approval letter and prescription for review.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: KinfitColors.muted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _iosField(
                      controller: _name,
                      label: 'Full name',
                      symbol: 'person',
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      validator: (value) => (value?.trim().length ?? 0) < 2
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 8),
                  ] else
                    const SizedBox(height: 16),
                  _iosField(
                    controller: _email,
                    label: 'Email address',
                    symbol: 'envelope',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: registering
                        ? const [AutofillHints.email]
                        : const [AutofillHints.username, AutofillHints.email],
                    validator: _emailValidator,
                  ),
                  SizedBox(height: registering ? 8 : 12),
                  _iosField(
                    controller: _password,
                    label: 'Password',
                    symbol: 'lock',
                    obscureText: _obscure,
                    showVisibilityButton: true,
                    onToggleVisibility: () =>
                        setState(() => _obscure = !_obscure),
                    textInputAction: registering
                        ? TextInputAction.next
                        : TextInputAction.done,
                    autofillHints: [
                      registering
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    validator: _passwordValidator,
                    onFieldSubmitted: registering ? null : (_) => _submit(),
                  ),
                  if (registering) ...[
                    const SizedBox(height: 8),
                    _iosField(
                      controller: _confirm,
                      label: 'Confirm password',
                      symbol: 'lock',
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      validator: (value) => value != _password.text
                          ? 'Passwords do not match'
                          : null,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 14),
                  ] else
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
                            label: registering
                                ? 'Creating account'
                                : 'Signing in',
                            liveRegion: true,
                            child: const CupertinoActivityIndicator(),
                          )
                        : Text(registering ? 'Create account' : 'Sign in'),
                  ),
                  SizedBox(height: registering ? 12 : 22),
                  Divider(height: 1, color: KinfitColors.line),
                  const SizedBox(height: 12),
                  CupertinoButton(
                    foregroundColor: linkColor,
                    onPressed: _loading
                        ? null
                        : () => context.go(registering ? '/auth/login' : '/'),
                    child: Text(
                      registering
                          ? 'Already registered? Sign in'
                          : 'Create an account',
                    ),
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
              child: KinfitIcon(_fieldIcon(symbol)),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: widget.page == AuthPage.register ? 11 : 14,
            ),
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
            : KinfitColors.ink,
        height: 1.35,
      ),
    ),
  );
}
