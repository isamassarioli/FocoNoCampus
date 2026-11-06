import 'package:flutter_test/flutter_test.dart';
import 'package:foco_no_campus/controllers/activity_controller.dart';
import 'package:foco_no_campus/models/activity.dart';
import 'package:foco_no_campus/services/activity_store.dart';

class MemoryStore implements ActivityStore {
  List<Activity> data = [];
  bool fail = false;
  @override
  Future<List<Activity>> load(String enrollmentNumber) async {
    if (fail) throw Exception('Falha de leitura');
    return List.of(data);
  }

  @override
  Future<void> save(String enrollmentNumber, List<Activity> activities) async {
    if (fail) throw Exception('Falha de gravação');
    data = List.of(activities);
  }
}

void main() {
  late MemoryStore store;
  late ActivityController controller;
  setUp(() async {
    store = MemoryStore();
    controller = ActivityController(store: store);
    await controller.initialize();
  });
  tearDown(() => controller.dispose());

  test('Cadastrar, concluir e recuperar atividades ao reiniciar', () async {
    await controller.add(
      title: '  Trabalho  ',
      subjectId: 'mobile',
      dueDate: DateTime(2026, 1, 1),
    );
    expect(controller.pending.single.title, 'Trabalho');
    expect(
      controller.pending.single.enrollmentNumber,
      controller.enrollment.number,
    );
    await controller.complete(controller.pending.single.id);
    expect(controller.pending, isEmpty);
    expect(controller.completed, hasLength(1));
    final reopened = ActivityController(store: store);
    await reopened.initialize();
    expect(reopened.completed.single.title, 'Trabalho');
    expect(() => controller.activities.clear(), throwsUnsupportedError);
    reopened.dispose();
  });

  test('Rejeita disciplina fora da matrícula e título vazio', () async {
    await expectLater(
      controller.add(
        title: 'Trabalho',
        subjectId: 'inexistente',
        dueDate: DateTime.now(),
      ),
      throwsArgumentError,
    );
    await expectLater(
      controller.add(title: '  ', subjectId: 'mobile', dueDate: DateTime.now()),
      throwsArgumentError,
    );
    expect(store.data, isEmpty);
  });

  test(
    'Falha de gravação preserva estado anterior e permite tentar novamente',
    () async {
      await controller.add(
        title: 'Trabalho',
        subjectId: 'mobile',
        dueDate: DateTime.now(),
      );
      store.fail = true;
      await expectLater(
        controller.complete(controller.pending.single.id),
        throwsException,
      );
      expect(controller.pending, hasLength(1));
      expect(controller.saving, isFalse);
      store.fail = false;
      await controller.complete(controller.pending.single.id);
      expect(controller.completed, hasLength(1));
    },
  );

  test('Falha de leitura bloqueia gravação para preservar dados', () async {
    store.fail = true;
    await controller.initialize();
    expect(controller.loadError, isNotNull);
    store.fail = false;
    await expectLater(
      controller.add(
        title: 'Trabalho',
        subjectId: 'mobile',
        dueDate: DateTime.now(),
      ),
      throwsStateError,
    );
    await controller.initialize();
    expect(controller.loadError, isNull);
  });
}
