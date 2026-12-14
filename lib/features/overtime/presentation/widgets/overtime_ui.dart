import 'package:attendance_flutter/core/common/styled_request_ui.dart';

String overtimeDate(String value) => styledRequestDate(value);
String overtimeRange(String? start, String? end) =>
    styledRequestRange(start, end);
String overtimeHours(String? start, String? end, {double? hours}) =>
    styledRequestHours(start, end, hours: hours);
