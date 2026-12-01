import 'package:attendance_flutter/features/holiday/data/model/holiday_model.dart';

abstract interface class IHolidayDataSource {
  Future<List<HolidayModel>> getHolidays({required String organizationId});
}
