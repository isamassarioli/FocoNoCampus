import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foco_no_campus/controllers/activity_controller.dart';
import 'package:foco_no_campus/main.dart';
import 'package:foco_no_campus/models/activity.dart';

import 'activity_controller_test.dart' show MemoryStore;

void main() {
  testWidgets('Cadastro completo em tela de celular com prazo de hoje', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = ActivityController(store: MemoryStore());
    await tester.pumpWidget(FocoNoCampusApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nova atividade'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Exercícios para hoje');
    await tester.tap(
      find.byWidgetPredicate((widget) => widget is DropdownButtonFormField),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desenvolvimento Mobile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Selecione uma data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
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
    expect(controller.pending.single.title, 'Exercícios para hoje');
    expect(controller.pending.single.isOverdue(DateTime.now()), isFalse);
    await tester.scrollUntilVisible(
      find.text('Para hoje'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Para hoje'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('Página inicial em tamanho de celular', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = MemoryStore();
    store.data = [
      Activity(
        id: 'preview',
        enrollmentNumber: '20260001',
        title: 'Entregar o projeto de aplicativo',
        subjectId: 'mobile',
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
    final controller = ActivityController(store: store);
    final boundaryKey = GlobalKey();
    const fontPath = String.fromEnvironment('PREVIEW_FONT_PATH');
    if (fontPath.isNotEmpty) {
      await tester.runAsync(() async {
        final fontBytes = ByteData.sublistView(
          await File(fontPath).readAsBytes(),
        );
        await (FontLoader('Roboto')..addFont(Future.value(fontBytes))).load();
        await (FontLoader('Ahem')..addFont(Future.value(fontBytes))).load();
        await (FontLoader(
          'MaterialIcons',
        )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      });
    }
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: FocoNoCampusApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    const screenshotPath = String.fromEnvironment('SCREENSHOT_PATH');
    if (screenshotPath.isNotEmpty) {
      final boundary =
          boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(screenshotPath).writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
}
