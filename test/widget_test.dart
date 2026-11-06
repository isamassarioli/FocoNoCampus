import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foco_no_campus/controllers/activity_controller.dart';
import 'package:foco_no_campus/main.dart';
import 'package:foco_no_campus/models/activity.dart';

import 'activity_controller_test.dart' show MemoryStore;

void main() {
  testWidgets(
    'Atividade atrasada muda de lista ao concluir e não oferece reabertura',
    (tester) async {
      final store = MemoryStore();
      store.data = [
        Activity(
          id: '1',
          enrollmentNumber: '20260001',
          title: 'Entrega de teste',
          subjectId: 'mobile',
          dueDate: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ];
      final controller = ActivityController(store: store);
      await tester.pumpWidget(FocoNoCampusApp(controller: controller));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Atrasada'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Atrasada'), findsOneWidget);
      final complete = find.text('Marcar como concluída');
      await tester.scrollUntilVisible(
        complete,
        150,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await Scrollable.ensureVisible(tester.element(complete), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(complete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar conclusão'));
      await tester.pumpAndSettle();
      expect(find.text('Entrega de teste'), findsNothing);
      await tester.ensureVisible(find.byType(SegmentedButton<bool>));
      await tester.tap(
        find.descendant(
          of: find.byType(SegmentedButton<bool>),
          matching: find.text('Concluídas'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Entrega de teste'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Entrega de teste'), findsOneWidget);
      expect(find.text('Concluída'), findsOneWidget);
      expect(find.text('Marcar como concluída'), findsNothing);
      expect(find.byIcon(Icons.edit), findsNothing);
      expect(find.byIcon(Icons.delete), findsNothing);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );

  testWidgets('Formulário exige título, disciplina e prazo', (tester) async {
    final controller = ActivityController(store: MemoryStore());
    await tester.pumpWidget(FocoNoCampusApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nova atividade'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Cadastrar atividade'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Cadastrar atividade'));
    await tester.pumpAndSettle();
    expect(find.text('Informe o título da atividade.'), findsOneWidget);
    expect(find.text('Selecione uma disciplina.'), findsOneWidget);
    expect(find.text('Selecione o prazo da atividade.'), findsOneWidget);
    expect(controller.activities, isEmpty);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
}
