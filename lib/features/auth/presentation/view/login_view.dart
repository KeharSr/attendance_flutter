import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:attendance_flutter/core/common/app_logo.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/common/app_loading_indicator.dart';
import 'package:attendance_flutter/core/common/app_snackbar.dart';
import 'package:attendance_flutter/core/common/request_form_ui.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({this.message, super.key});
  final String? message;

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authViewModelProvider.notifier).loadBiometricStatus();
      }
    });
    if (widget.message != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppSnackBar.success(context, widget.message!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authViewModelProvider, (previous, next) {
      if (!mounted) return;
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        AppSnackBar.error(context, next.errorMessage!);
      }
    });
    final state = ref.watch(authViewModelProvider);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 56).clamp(
                  0.0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Form(
                    key: _formKey,
                    child: AutofillGroup(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: AppLogo(size: 48),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Sign in to GBN Store',
                            style: AppText.title.copyWith(fontSize: 24),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Use your employee phone number and password.',
                            style: AppText.caption,
                          ),
                          const SizedBox(height: 28),
                          const RequestFieldLabel('Phone number'),
                          TextFormField(
                            controller: _phoneController,
                            enabled: !state.isLoading,
                            style: AppText.body,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Enter your phone number'
                                : null,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                          ),
                          const SizedBox(height: 16),
                          const RequestFieldLabel('Password'),
                          TextFormField(
                            controller: _passwordController,
                            enabled: !state.isLoading,
                            style: AppText.body,
                            validator: (value) => value == null || value.isEmpty
                                ? 'Enter your password'
                                : null,
                            obscureText: !state.willPasswordShow,
                            enableSuggestions: false,
                            autocorrect: false,
                            autofillHints: const [AutofillHints.password],
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) {
                              if (!state.isLoading) _signIn();
                            },
                            decoration: InputDecoration(
                              suffixIcon: IconButton(
                                tooltip: state.willPasswordShow
                                    ? 'Hide password'
                                    : 'Show password',
                                onPressed: state.isLoading
                                    ? null
                                    : () => ref
                                          .read(authViewModelProvider.notifier)
                                          .togglePasswordVisibility(),
                                icon: Icon(
                                  state.willPasswordShow
                                      ? LucideIcons.eyeOff
                                      : LucideIcons.eye,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: state.isLoading
                                  ? null
                                  : _forgotPassword,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                textStyle: AppText.label.copyWith(fontSize: 13),
                              ),
                              child: const Text('Forgot password?'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed: state.isLoading ? null : _signIn,
                            child: state.isLoading
                                ? const AppLoadingIndicator(
                                    size: 20,
                                    strokeWidth: 2,
                                    label: 'Signing in',
                                  )
                                : const Text('Sign in'),
                          ),
                          if (state.biometricEnabled &&
                              state.biometricAvailable) ...[
                            const SizedBox(height: 12),
                            Tooltip(
                              message: 'Sign in with biometrics',
                              child: OutlinedButton.icon(
                                onPressed: state.isLoading
                                    ? null
                                    : () => ref
                                          .read(authViewModelProvider.notifier)
                                          .loginWithBiometrics(),
                                icon: const Icon(
                                  LucideIcons.fingerprint,
                                  size: 20,
                                ),
                                label: const Text('Use fingerprint or face'),
                              ),
                            ),
                          ],
                          const SizedBox(height: 28),
                          const Text(
                            'No account? Contact your workspace administrator.',
                            textAlign: TextAlign.center,
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _forgotPassword() {
    FocusScope.of(context).unfocus();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Forgot password?'),
        content: const Text(
          'Contact your workspace administrator to reset your password and regain access to your employee account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _signIn() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    ref
        .read(authViewModelProvider.notifier)
         .loginUser(
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
