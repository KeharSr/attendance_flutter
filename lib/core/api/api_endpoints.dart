class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.hrms.gadgetbyte.com.np/api/v1';
  // static const String baseUrl = 'http://10.0.2.2:5001/api/v1';

  static const String createUser = "$baseUrl/users/createUser";
  static const String resetPassword = "$baseUrl/users/resetPassword";

  // =======================user routes========================
  static const String loginUser = "$baseUrl/users/loginUser";
  static const String refreshToken = "$baseUrl/users/refreshToken";
  static const String logout = "$baseUrl/users/logout";

  static const String registerDevice = '$baseUrl/notifications/register';
  static const String unregisterDevice = '$baseUrl/notifications/unregister';
  static const String profilePicture = "$baseUrl/users/profilePicture";
  static const String citizenship = "$baseUrl/users/citizenship";

  // =======================attendance routes========================
  static const String clockIn = "$baseUrl/attendance/clockin";
  static const String clockOut = "$baseUrl/attendance/clockout";
  static const String todayAttendance = "$baseUrl/attendance/today";
  static const String attendanceHistory = "$baseUrl/attendance/history";
  static const String lateReason = "$baseUrl/attendance/late-reason";

  // ===============================holidays routes=====================
  static String holidays(String organizationId) =>
      '$baseUrl/user/holidays/${Uri.encodeComponent(organizationId)}';

  // =======================leave routes========================
  static const String leaveRequest = "$baseUrl/leave/request";
  static String allLeaveRequest({num? year, num? month}) =>
      "$baseUrl/leave/all?year=$year&month=$month";
  static String editLeave(String requestId) =>
      "$baseUrl/leave/request/$requestId";
  static String deleteLeave(String requestId) =>
      "$baseUrl/leave/request/$requestId";

  // =======================overtime routes========================
  static const String overtimeRequest = "$baseUrl/overtime/request";
  static String fetchAllOvertime({required int year, required int month}) =>
      "$baseUrl/overtime/getAllOvertime?year=$year&month=$month";
  static String editOvertime(String requestId) =>
      "$baseUrl/overtime/request/$requestId";
  static String deleteOvertime(String requestId) =>
      "$baseUrl/overtime/request/$requestId";

  // =======================missing attendance routes========================
  static const String createMissingAttendance =
      "$baseUrl/missing-attendance/request";
  static String fetchMissingAttendance({
    required int year,
    required int month,
  }) => "$baseUrl/missing-attendance/get-all-request?year=$year&month=$month";
  static String editMissingAttendance(String requestId) =>
      "$baseUrl/missing-attendance/request/$requestId";
  static String deleteMissingAttendance(String requestId) =>
      "$baseUrl/missing-attendance/request/$requestId";

  // =======================Shifts routes========================
  static const String getMyShifts = "$baseUrl/shifts/me";
}
