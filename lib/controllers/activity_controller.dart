import 'package:flutter/foundation.dart';

import '../models/activity.dart';
import '../models/enrollment.dart';
import '../services/activity_store.dart';

class ActivityController extends ChangeNotifier {
  ActivityController({required this.store, this.enrollment = Enrollment.demo});

  final ActivityStore store;
  final Enrollment enrollment;
  List<Activity> _activities = [];
  bool _loading = true;
  bool _saving = false;
  String? _loadError;

  bool get loading => _loading;
  bool get saving => _saving;
  String? get loadError => _loadError;
  List<Activity> get activities => List.unmodifiable(_activities);

  List<Activity> get pending {
    final result = _activities.where((a) => !a.isCompleted).toList();
    result.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return List.unmodifiable(result);
  }

  List<Activity> get completed {
    final result = _activities.where((a) => a.isCompleted).toList();
    result.sort((a, b) => b.completedAt!.compareTo(a.completedAt!));
    return List.unmodifiable(result);
  }

  Future<void> initialize() async {
    _loading = true;
    _loadError = null;
    notifyListeners();
    try {
      final loaded = await store.load(enrollment.number);
      if (loaded.any(
        (a) =>
            a.enrollmentNumber != enrollment.number ||
            !enrollment.subjects.any((s) => s.id == a.subjectId),
      )) {
        throw const FormatException('Dados incompatíveis com a matrícula.');
      }
      _activities = loaded;
    } catch (_) {
      _loadError =
          'Não foi possível carregar suas atividades. Tente novamente.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> add({
    required String title,
    required String subjectId,
    required DateTime dueDate,
  }) async {
    if (title.trim().isEmpty || title.trim().length > 120) {
      throw ArgumentError('Informe um título de até 120 caracteres.');
    }
    if (!enrollment.subjects.any((s) => s.id == subjectId)) {
      throw ArgumentError('Disciplina não vinculada à matrícula.');
    }
    final activity = Activity(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      enrollmentNumber: enrollment.number,
      title: title.trim(),
      subjectId: subjectId,
      dueDate: Activity.dateOnly(dueDate),
    );
    await _persist([..._activities, activity]);
  }

  Future<void> complete(String id) async {
    final activity = _activities.firstWhere((a) => a.id == id);
    if (activity.isCompleted) return;
    await _persist([
      for (final item in _activities)
        if (item.id == id) item.complete(DateTime.now()) else item,
    ]);
  }

  Future<void> _persist(List<Activity> next) async {
    if (_loading || _loadError != null || _saving) {
      throw StateError('Aguarde o carregamento ou salvamento das atividades.');
    }
    _saving = true;
    notifyListeners();
    try {
      // Só atualiza a tela depois que o armazenamento confirma a gravação.
      await store.save(enrollment.number, next);
      _activities = next;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
