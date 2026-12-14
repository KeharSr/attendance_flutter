import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:attendance_flutter/core/common/app_card.dart';
import 'package:attendance_flutter/core/common/app_snackbar.dart';
import 'package:attendance_flutter/core/common/clean_request_detail.dart';
import 'package:attendance_flutter/core/common/request_form_ui.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/common/app_top_bar.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// UI only. Backend hooks are marked with `TODO(backend)`:
///  - saving / uploading the profile photo
///  - changing the password
/// Needs `image_picker` in pubspec.yaml (for camera / gallery).

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    appBar: AppTopBar(title: 'Profile', automaticallyImplyLeading: true),
    body: SafeArea(top: false, child: ProfileView()),
  );
}

class ProfileView extends ConsumerStatefulWidget {
  const ProfileView({super.key});

  @override
  ConsumerState<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends ConsumerState<ProfileView> {
  final _picker = ImagePicker();
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authViewModelProvider.notifier).loadBiometricStatus();
      }
    });
  }

  // ---------------------------------------------------------------- photo --
  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      if (file == null) return;
      // TODO(backend): upload / persist the photo here.
      if (mounted) {
        setState(() => _imagePath = file.path);
        AppSnackBar.success(context, 'Profile photo updated.');
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(
          context,
          'Could not access the photo. Check permissions.',
        );
      }
    }
  }

  Future<void> _removeImage() async {
    // TODO(backend): delete the stored photo here.
    if (mounted) {
      setState(() => _imagePath = null);
      AppSnackBar.success(context, 'Profile photo removed.');
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetOption(
                icon: LucideIcons.camera,
                label: 'Take a photo',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.camera);
                },
              ),
              _SheetOption(
                icon: LucideIcons.image,
                label: 'Choose from gallery',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (_imagePath != null)
                _SheetOption(
                  icon: LucideIcons.trash2,
                  label: 'Remove photo',
                  color: AppColors.danger,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _removeImage();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------- password --
  void _showChangePassword() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ChangePasswordSheet(
        onSubmit: (current, next) async {
          ref
              .read(authViewModelProvider.notifier)
              .resetUserPassword(currentPassword: current, password: next);
        },
        onSuccess: () {
          if (mounted) {
            AppSnackBar.success(context, 'Password changed successfully.');
          }
        },
      ),
    );
  }

  // ---------------------------------------------------------------- build --
  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(appSharedPrefsProvider);
    final auth = ref.watch(authViewModelProvider);
    ref.listen(authViewModelProvider, (previous, next) {
      if (next.errorMessage != null &&
          previous?.errorMessage != next.errorMessage) {
        AppSnackBar.error(context, next.errorMessage!);
      }
      if (next.successMessage == 'Biometric sign-in enabled.' &&
          previous?.successMessage != next.successMessage) {
        AppSnackBar.success(context, next.successMessage!);
      }
    });

    final savedName = prefs.getUserName()?.trim() ?? '';
    final name = savedName.isEmpty ? 'Employee' : savedName;
    final phone = prefs.getUserPhone()?.trim();
    final hasImage = _imagePath != null && File(_imagePath!).existsSync();
    final busy = auth.isLoading || auth.isLoggingOut || auth.isBiometricLoading;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.accentLight,
                    backgroundImage: hasImage
                        ? FileImage(File(_imagePath!))
                        : null,
                    child: hasImage
                        ? null
                        : Text(
                            name.characters.first.toUpperCase(),
                            style: AppText.title.copyWith(
                              color: AppColors.accent,
                              fontSize: 24,
                            ),
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: AppText.title),
                        TextButton(
                          onPressed: _showPhotoOptions,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(48, 36),
                            alignment: Alignment.centerLeft,
                          ),
                          child: Text(hasImage ? 'Change photo' : 'Add photo'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const AppSectionTitle('Personal information'),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RequestDetailRow(
                      label: 'Phone number',
                      value: phone == null || phone.isEmpty
                          ? 'Not provided'
                          : phone,
                    ),
                    const RequestDetailRow(
                      label: 'Workplace',
                      value: 'GBN Store',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'To update your details, contact your HR administrator.',
                style: AppText.caption,
              ),
              const SizedBox(height: 28),
              const AppSectionTitle('Security'),
              AppListGroup(
                children: [
                  AppListRow(
                    icon: LucideIcons.keyRound,
                    title: 'Change password',
                    onTap: busy ? null : _showChangePassword,
                  ),
                  AppListRow(
                    icon: LucideIcons.fingerprint,
                    title: 'Biometric sign-in',
                    subtitle: auth.isBiometricLoading
                        ? 'Verifying your identity...'
                        : auth.biometricAvailable
                        ? 'Turning this off signs you out.'
                        : 'Set up fingerprint or Face ID on your device.',
                    trailing: Switch.adaptive(
                      value: auth.biometricEnabled,
                      onChanged:
                          busy ||
                              (!auth.biometricAvailable &&
                                  !auth.biometricEnabled)
                          ? null
                          : (enabled) => ref
                                .read(authViewModelProvider.notifier)
                                .setBiometricLoginEnabled(enabled),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                ),
                onPressed: busy
                    ? null
                    : () =>
                          ref.read(authViewModelProvider.notifier).logoutUser(),
                child: Text(auth.isLoggingOut ? 'Signing out...' : 'Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// Change password sheet
// ===========================================================================
class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet({required this.onSubmit, required this.onSuccess});

  /// Returns null on success, or an error message.
  final Future<String?> Function(String current, String next) onSubmit;
  final VoidCallback onSuccess;

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await widget.onSubmit(_current.text, _new.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
      widget.onSuccess();
    } else {
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required bool visible,
    required VoidCallback onToggle,
    required FormFieldValidator<String> validator,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RequestFieldLabel(label),
      TextFormField(
        controller: controller,
        obscureText: !visible,
        enabled: !_loading,
        style: AppText.body,
        decoration: InputDecoration(
          suffixIcon: IconButton(
            tooltip: visible ? 'Hide password' : 'Show password',
            icon: Icon(
              visible ? LucideIcons.eyeOff : LucideIcons.eye,
              size: 18,
            ),
            onPressed: onToggle,
          ),
        ),
        validator: validator,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Change password', style: AppText.title),
              const SizedBox(height: 4),
              const Text(
                'Use at least 8 characters with a mix of letters and numbers.',
                style: AppText.caption,
              ),
              const SizedBox(height: 20),
              _field(
                label: 'Current password',
                controller: _current,
                visible: _showCurrent,
                onToggle: () => setState(() => _showCurrent = !_showCurrent),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Enter your current password'
                    : null,
              ),
              const SizedBox(height: 14),
              _field(
                label: 'New password',
                controller: _new,
                visible: _showNew,
                onToggle: () => setState(() => _showNew = !_showNew),
                validator: (v) {
                  if (v == null || v.length < 8) {
                    return 'Must be at least 8 characters';
                  }
                  if (!RegExp(r'[A-Za-z]').hasMatch(v) ||
                      !RegExp(r'\d').hasMatch(v)) {
                    return 'Include both letters and numbers';
                  }
                  if (v == _current.text) {
                    return 'Must differ from current password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _field(
                label: 'Confirm new password',
                controller: _confirm,
                visible: _showConfirm,
                onToggle: () => setState(() => _showConfirm = !_showConfirm),
                validator: (v) =>
                    v != _new.text ? 'Passwords do not match' : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: AppText.caption.copyWith(color: AppColors.danger),
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Update password'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, size: 20, color: color ?? AppColors.muted),
    title: Text(label, style: AppText.label.copyWith(color: color)),
    onTap: onTap,
  );
}
