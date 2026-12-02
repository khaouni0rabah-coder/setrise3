/// جدولة بث مستقبلي (بطاقة LiveScheduleCard).
class ScheduleModel {
  final String id;
  final String title;
  final DateTime scheduledTime;

  ScheduleModel({required this.id, required this.title, required this.scheduledTime});
}

/// بيانات تجريبية لجداول البث.
final List<ScheduleModel> mockSchedules = [
  ScheduleModel(id: 's1', title: 'سهرة موسيقية', scheduledTime: DateTime(2026, 12, 5, 20, 0)),
  ScheduleModel(id: 's2', title: 'تحدي ألعاب مع الجمهور', scheduledTime: DateTime(2026, 12, 7, 21, 30)),
  ScheduleModel(id: 's3', title: 'بث طبخ مباشر', scheduledTime: DateTime(2026, 12, 10, 18, 0)),
];
