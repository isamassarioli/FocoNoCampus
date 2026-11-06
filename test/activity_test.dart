import 'package:flutter_test/flutter_test.dart';
import 'package:foco_no_campus/models/activity.dart';

void main() {
  Activity activity(DateTime due) => Activity(
    id: '1',
    enrollmentNumber: '20260001',
    title: 'Trabalho',
    subjectId: 'mobile',
    dueDate: due,
  );

  test('Atraso considera o dia, sem atrasar atividades para hoje', () {
    final now = DateTime(2026, 12, 15, 23, 59);
    expect(activity(DateTime(2026, 12, 14)).isOverdue(now), isTrue);
    expect(activity(DateTime(2026, 12, 15)).isOverdue(now), isFalse);
    expect(activity(DateTime(2026, 12, 16)).isOverdue(now), isFalse);
    expect(
      activity(DateTime(2026, 12, 15)).isOverdue(DateTime(2026, 12, 16)),
      isTrue,
    );
  });

  test('Conclusão elimina atraso e não altera a primeira conclusão', () {
    final original = activity(DateTime(2026, 12, 14));
    final done = original.complete(DateTime(2026, 12, 15));
    expect(done.isOverdue(DateTime(2026, 12, 16)), isFalse);
    expect(done.complete(DateTime(2026, 12, 17)), same(done));
    expect(original.isCompleted, isFalse);
    expect(Activity.fromJson(done.toJson()).completedAt, done.completedAt);
  });
}
