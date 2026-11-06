import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/activity_controller.dart';
import '../models/activity.dart';
import 'new_activity_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.controller});
  final ActivityController controller;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  bool _showCompleted = false;
  String? _subjectId;
  Timer? _dayTimer;
  ActivityController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(controller.initialize());
    _scheduleDayRefresh();
  }

  void _scheduleDayRefresh() {
    _dayTimer?.cancel();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _dayTimer = Timer(tomorrow.difference(now), () {
      if (mounted) {
        setState(() {});
        _scheduleDayRefresh();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      _scheduleDayRefresh();
    }
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _newActivity() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NewActivityPage(controller: controller),
      ),
    );
    if (saved == true && mounted) {
      setState(() {
        _showCompleted = false;
        _subjectId = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Atividade cadastrada. Bom estudo!')),
      );
    }
  }

  Future<void> _complete(Activity activity) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Concluir atividade?'),
        content: Text(
          '“${activity.title}” será movida para Concluídas. Não será possível reabrir, editar ou excluir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar conclusão'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await controller.complete(activity.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Atividade concluída! Confira na aba Concluídas.'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível salvar a conclusão. Tente novamente.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.school_outlined, color: Color(0xFF24634B)),
            SizedBox(width: 10),
            Text(
              'Foco no Campus',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
            ),
          ],
        ),
      ),
      bottomNavigationBar: controller.loading || controller.loadError != null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 860),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: controller.saving ? null : _newActivity,
                        icon: const Icon(Icons.add),
                        label: const Text('Nova atividade'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
      body: controller.loading
          ? const Center(child: CircularProgressIndicator())
          : controller.loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 48),
                    const SizedBox(height: 16),
                    Text(controller.loadError!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: controller.initialize,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            )
          : _content(context),
    ),
  );

  Widget _content(BuildContext context) {
    final now = DateTime.now();
    final pending = controller.pending;
    final completed = controller.completed;
    final overdue = pending.where((a) => a.isOverdue(now)).length;
    final visible = (_showCompleted ? completed : pending)
        .where((a) => _subjectId == null || a.subjectId == _subjectId)
        .toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF204E3D),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SEU SEMESTRE, EM DIA',
                    style: TextStyle(
                      color: Color(0xFFC5DFB9),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Mais foco.\nUma entrega por vez.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Matrícula ${controller.enrollment.number} • demonstração',
                    style: const TextStyle(
                      color: Color(0xFFD8E6D8),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${controller.enrollment.subjects.length} disciplinas vinculadas',
                    style: const TextStyle(
                      color: Color(0xFFD8E6D8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _stat(
                    'Pendentes',
                    pending.length,
                    const Color(0xFF24634B),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _stat('Atrasadas', overdue, const Color(0xFFAD4232)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _stat(
                    'Concluídas',
                    completed.length,
                    const Color(0xFF24634B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Text(
              'Suas atividades',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text('Cada atividade concluída é mais um passo.'),
            const SizedBox(height: 20),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Pendentes'),
                  icon: Icon(Icons.schedule, size: 18),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Concluídas'),
                  icon: Icon(Icons.task_alt, size: 18),
                ),
              ],
              selected: {_showCompleted},
              showSelectedIcon: false,
              onSelectionChanged: (values) =>
                  setState(() => _showCompleted = values.first),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey(_subjectId),
              initialValue: _subjectId ?? '',
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Filtrar por disciplina',
                prefixIcon: Icon(Icons.filter_list),
              ),
              items: [
                const DropdownMenuItem(
                  value: '',
                  child: Text('Todas as disciplinas'),
                ),
                for (final subject in controller.enrollment.subjects)
                  DropdownMenuItem(
                    value: subject.id,
                    child: Text(subject.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _subjectId = value == '' ? null : value),
            ),
            const SizedBox(height: 20),
            if (visible.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 32,
                  horizontal: 16,
                ),
                child: Column(
                  children: [
                    Icon(
                      _showCompleted
                          ? Icons.task_alt
                          : Icons.auto_stories_outlined,
                      size: 44,
                      color: const Color(0xFF789079),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _subjectId != null
                          ? 'Nenhuma atividade nesta disciplina.'
                          : _showCompleted
                          ? 'Suas conquistas aparecerão aqui.'
                          : 'Tudo pronto para começar.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _showCompleted
                          ? 'Conclua uma atividade pendente para vê-la nesta lista.'
                          : 'Toque em Nova atividade para organizar sua próxima entrega.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              for (final activity in visible) _activityCard(activity, now),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, int count, Color color) => Container(
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE0E5DB)),
    ),
    child: Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );

  Widget _activityCard(Activity activity, DateTime now) {
    final subject = controller.enrollment.subjects.firstWhere(
      (s) => s.id == activity.subjectId,
    );
    final overdue = activity.isOverdue(now);
    final color = overdue ? const Color(0xFFAD4232) : const Color(0xFF24634B);
    final status = activity.isCompleted
        ? 'Concluída'
        : overdue
        ? 'Atrasada'
        : Activity.dateOnly(activity.dueDate) == Activity.dateOnly(now)
        ? 'Para hoje'
        : 'No prazo';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: overdue ? const Color(0xFFEBCDC7) : const Color(0xFFE0E5DB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  subject.name,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF596C5D),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                status,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            activity.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(
            'Prazo: ${formatDate(activity.dueDate)}',
            style: TextStyle(color: color, fontSize: 13),
          ),
          if (activity.isCompleted) ...[
            const SizedBox(height: 6),
            Text(
              'Concluída em ${formatDate(activity.completedAt!)}',
              style: const TextStyle(fontSize: 13, color: Color(0xFF596C5D)),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: controller.saving ? null : () => _complete(activity),
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Marcar como concluída'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
