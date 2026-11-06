class Activity {
  const Activity({
    required this.id,
    required this.enrollmentNumber,
    required this.title,
    required this.subjectId,
    required this.dueDate,
    this.completedAt,
  });

  final String id;
  final String enrollmentNumber;
  final String title;
  final String subjectId;
  final DateTime dueDate;
  final DateTime? completedAt;

  bool get isCompleted => completedAt != null;

  bool isOverdue(DateTime now) =>
      !isCompleted && dateOnly(dueDate).isBefore(dateOnly(now));

  Activity complete(DateTime now) => isCompleted
      ? this
      : Activity(
          id: id,
          enrollmentNumber: enrollmentNumber,
          title: title,
          subjectId: subjectId,
          dueDate: dueDate,
          completedAt: now,
        );

  Map<String, dynamic> toJson() => {
    'id': id,
    'enrollmentNumber': enrollmentNumber,
    'title': title,
    'subjectId': subjectId,
    'dueDate': dateOnly(dueDate).toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  factory Activity.fromJson(Map<String, dynamic> json) => Activity(
    id: json['id'] as String,
    enrollmentNumber: json['enrollmentNumber'] as String,
    title: json['title'] as String,
    subjectId: json['subjectId'] as String,
    dueDate: dateOnly(DateTime.parse(json['dueDate'] as String)),
    completedAt: json['completedAt'] == null
        ? null
        : DateTime.parse(json['completedAt'] as String),
  );

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
