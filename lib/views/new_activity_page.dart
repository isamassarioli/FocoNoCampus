import 'package:flutter/material.dart';

import '../controllers/activity_controller.dart';
import '../models/enrollment.dart';

String formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

class NewActivityPage extends StatefulWidget {
  const NewActivityPage({super.key, required this.controller});
  final ActivityController controller;

  @override
  State<NewActivityPage> createState() => _NewActivityPageState();
}

class _NewActivityPageState extends State<NewActivityPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  Subject? _subject;
  DateTime? _dueDate;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.controller.add(
        title: _title.text,
        subjectId: _subject!.id,
        dueDate: _dueDate!,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível salvar. Seus dados não foram alterados. Tente novamente.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(title: const Text('Nova atividade')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Um passo de cada vez.',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text('Organize a próxima entrega da sua disciplina.'),
                const SizedBox(height: 28),
                TextFormField(
                  controller: _title,
                  enabled: !_saving,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Título',
                    hintText: 'Ex.: Lista de exercícios 01',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Informe o título da atividade.'
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Subject>(
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Disciplina',
                    prefixIcon: Icon(Icons.menu_book_outlined),
                  ),
                  items: [
                    for (final subject in widget.controller.enrollment.subjects)
                      DropdownMenuItem(
                        value: subject,
                        child: Text(
                          subject.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _subject = value),
                  validator: (value) =>
                      value == null ? 'Selecione uma disciplina.' : null,
                ),
                const SizedBox(height: 22),
                FormField<DateTime>(
                  validator: (_) => _dueDate == null
                      ? 'Selecione o prazo da atividade.'
                      : null,
                  builder: (field) => InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _saving
                        ? null
                        : () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _dueDate ?? DateTime.now(),
                              firstDate: DateTime(1900),
                              lastDate: DateTime(2100, 12, 31),
                              helpText: 'Prazo da atividade',
                            );
                            if (date != null && mounted) {
                              setState(() => _dueDate = date);
                              field.didChange(date);
                            }
                          },
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Prazo',
                        errorText: field.errorText,
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        suffixIcon: const Icon(Icons.expand_more),
                      ),
                      child: Text(
                        _dueDate == null
                            ? 'Selecione uma data'
                            : formatDate(_dueDate!),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9EEE4),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lock_outline, size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Confira os dados antes de cadastrar. Depois, a única ação disponível será concluir a atividade.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.all(18),
                  ),
                  icon: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add),
                  label: Text(_saving ? 'Salvando…' : 'Cadastrar atividade'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
