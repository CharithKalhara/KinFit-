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

    if (widget.page == AuthPage.register) {
      return isIOS ? _iosSignUp(context) : _signUp(context);
    }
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
        backgroundColor: _loginHeaderColor,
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
                            children: _signUpFields(context),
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

  Widget _iosSignUp(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: CupertinoPageScaffold(
        backgroundColor: KinfitColors.surface,
        child: DefaultTextStyle(
          style: text.bodyMedium!,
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
                      child: SingleChildScrollView(
                        // This has zero scroll extent when the form fits.
                        // Keep the fields reachable when the keyboard or large
                        // accessibility text reduces the available space.
                        physics: const ClampingScrollPhysics(),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ColoredBox(
                              color: _loginHeaderColor,
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 480,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      18,
                                      0,
                                      22,
                                      18,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            CupertinoButton(
                                              padding: EdgeInsets.zero,
                                              onPressed: _loading
                                                  ? null
                                                  : () => context.go('/'),
                                              child: const KinfitIcon(
                                                Icons
                                                    .arrow_back_ios_new_rounded,
                                                color: Colors.white,
                                                size: 19,
                                                semanticLabel:
                                                    'Back to experience selection',
                                              ),
                                            ),
                                            const KinfitLogoMark(size: 28),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'KinFit',
                                                style: text.titleLarge
                                                    ?.copyWith(
                                                      color: Colors.white,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Semantics(
                                          header: true,
                                          child: Text(
                                            'Create your account',
                                            style: text.headlineSmall?.copyWith(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          widget.ncdTrack
                                              ? 'NCD / arthritis support'
                                              : 'General fitness',
                                          style: text.bodyMedium?.copyWith(
                                            color: const Color(0xFFD1E8DD),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            ColoredBox(
                              color: _loginHeaderColor,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: KinfitColors.surface,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(26),
                                  ),
                                ),
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 480,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        22,
                                        17,
                                        22,
                                        8,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: _signUpFields(
                                          context,
                                          compact: true,
                                        ),
                                      ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _signUpFields(BuildContext context, {bool compact = false}) {
    final gap = SizedBox(height: compact ? 8 : 14);
    return [
      if (widget.ncdTrack) ...[
        if (compact)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              'After sign-up, submit your approval letter and prescription for review.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          _messageBox(
            'After creating your account, submit your approval letter and current prescription for review.',
            isError: false,
          ),
        SizedBox(height: compact ? 10 : 18),
      ],
      _formField(
        context,
        controller: _name,
        label: 'Full name',
        symbol: 'person',
        autofillHints: const [AutofillHints.name],
        validator: (value) =>
            (value?.trim().length ?? 0) < 2 ? 'Enter your name' : null,
      ),
      gap,
      _formField(
        context,
        controller: _email,
        label: 'Email address',
        symbol: 'envelope',
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        validator: _emailValidator,
      ),
      gap,
      _passwordField(context),
      gap,
      _formField(
        context,
        controller: _confirm,
        label: 'Confirm password',
        symbol: 'lock',
        obscureText: _obscure,
        last: true,
        validator: (value) =>
            value != _password.text ? 'Passwords do not match' : null,
      ),
      ..._formMessages(),
      SizedBox(height: compact ? 14 : 20),
      PrimaryButton(
        label: _loading ? 'Creating account…' : 'Create account',
        onPressed: _loading ? null : _submit,
      ),
      if (!compact) const SizedBox(height: 10),
      Center(
        child: KinfitTextButton(
          onPressed: _loading ? null : () => context.go('/auth/login'),
          label: compact
              ? 'Already registered? Sign in'
              : 'Already have an account? Sign in',
        ),
      ),
    ];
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
      final compact = widget.page == AuthPage.register;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: compact ? 3 : 6),
            child: Text(
              label,
              style: compact
                  ? Theme.of(context).textTheme.labelLarge
                  : Theme.of(context).textTheme.titleMedium,
            ),
          ),
          _iosField(
            controller: controller,
            label: label,
            symbol: symbol,
            compact: compact,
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
    bool compact = false,
    VoidCallback? onToggleVisibility,
    ValueChanged<String>? onFieldSubmitted,
  }) => Container(
    constraints: compact ? const BoxConstraints(minHeight: 44) : null,
    decoration: BoxDecoration(
      color: compact ? KinfitColors.softSurface : KinfitColors.surface,
      border: compact ? null : Border.all(color: KinfitColors.line),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Expanded(
          child: CupertinoTextFormFieldRow(
            controller: controller,
            placeholder: compact
                ? switch (symbol) {
                    'person' => 'First and last name',
                    'envelope' => 'name@example.com',
                    _ =>
                      controller == _confirm
                          ? 'Re-enter password'
                          : 'At least 8 characters',
                  }
                : label,
            prefix: Padding(
              padding: const EdgeInsets.only(right: 9),
              child: KinfitIcon(_fieldIcon(symbol)),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: compact ? 10 : 14,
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
