import 'package:attendance_flutter/core/common/app_top_bar.dart';

import '../widgets/missing_attendance_request_form.dart';

import 'package:attendance_flutter/core/common/date_time_utils.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/features/missing_attendance/domain/entity/missing_attendance_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditMissingAttendanceView extends ConsumerStatefulWidget {
  const EditMissingAttendanceView({required this.request, super.key});
  final MissingAttendanceEntity request;
  @override
  ConsumerState<EditMissingAttendanceView> createState() =>
      _EditMissingAttendanceViewState();
}

class _EditMissingAttendanceViewState
    extends ConsumerState<EditMissingAttendanceView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _reasonController;
  DateTime? _date;
  TimeOfDay? _checkIn;
  TimeOfDay? _checkOut;
  bool _submitted = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _date = DateTime.tryParse(widget.request.missingDate);
    _checkIn = _parseTime(widget.request.requestedCheckIn);
    _checkOut = _parseTime(widget.request.requestCheckOut);
    _reasonController = TextEditingController(text: widget.request.reason);
  }

  TimeOfDay? _parseTime(String value) {
    final match = RegExp(r'^(\d{2}):(\d{2})(?::\d{2})?$').firstMatch(value);
    if (match == null) return null;
    final hour = int.parse(match[1]!);
    final minute = int.parse(match[2]!);
    return hour < 24 && minute < 60
        ? TimeOfDay(hour: hour, minute: minute)
        : null;
  }

  String? _formatTime(TimeOfDay? value) => value == null
      ? null
      : '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(missingAttendanceViewModelProvider);
    return PopScope(
      canPop: !state.isLoading,
      child: Scaffold(
        appBar: const AppTopBar(
          title: 'Edit attendance report',
          automaticallyImplyLeading: true,
        ),
        body: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: MissingAttendanceRequestForm(
                  editing: true,
                  formKey: _formKey,
                  reasonController: _reasonController,
                  loading: state.isLoading,
                  onSubmit: _save,
                  errorMessage:
                      _validationError ??
                      (_submitted ? state.failureMessage : null),
                  missingDate: _date,
                  checkIn: _checkIn,
                  checkOut: _checkOut,
                  onDateSelected: (date) => setState(() {
                    _date = date;
                    _validationError = null;
                  }),
                  onCheckInSelected: (time) => setState(() {
                    _checkIn = time;
                    _validationError = null;
                  }),
                  onCheckOutSelected: (time) => setState(() {
                    _checkOut = time;
                    _validationError = null;
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (ref.read(missingAttendanceViewModelProvider).isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    String? error;
    if (_date == null) {
      error = 'Select the missing date.';
    } else if (DateUtils.dateOnly(_date!)
        .isAfter(DateUtils.dateOnly(DateTime.now()))) {
      error = 'Missing date cannot be in the future.';
    } else if (_checkIn == null && _checkOut == null) {
      error = 'Provide at least one check-in or check-out time.';
    } else if (_checkIn != null &&
        _checkOut != null &&
        _checkOut!.hour * 60 + _checkOut!.minute <=
            _checkIn!.hour * 60 + _checkIn!.minute) {
      error = 'Check-out must be after check-in.';
    }
    if (error != null) {
      setState(() => _validationError = error);
      return;
    }
    setState(() {
      _submitted = true;
      _validationError = null;
    });
    final saved = await ref
        .read(missingAttendanceViewModelProvider.notifier)
        .editMissingAttendance(
          requestId: widget.request.id.toString(),
          missingDate: DateTimeUtils.dateOnly(_date!),
          requestedCheckIn: _formatTime(_checkIn),
          requestedCheckOut: _formatTime(_checkOut),
          reason: _reasonController.text.trim(),
        );
    if (saved && mounted) Navigator.pop(context);
  }
}
