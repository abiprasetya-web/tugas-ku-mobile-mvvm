// task_form_page.dart — Form tambah/edit tugas.
//
// Semua validasi di TaskViewModel.validate() — View hanya menampilkan
// pesan error hasil validasi, tidak menulis aturan sendiri.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../viewmodels/course_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';

class TaskFormPage extends StatefulWidget {
  static const quickAddRoute = '/task-quick-add';
  static const detailRoute = '/task-edit';

  /// null = mode tambah; non-null = mode edit tugas tersebut.
  final String? taskId;

  const TaskFormPage({super.key, this.taskId});

  /// Mode Quick Add dari tombol AppBar.
  const TaskFormPage.quickAdd({super.key}) : taskId = null;

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _effortCtrl = TextEditingController();

  String? _courseId;
  DateTime? _deadline;
  bool _submitting = false;
  TaskModel? _editing;

  @override
  void initState() {
    super.initState();
    final courseVm = context.read<CourseViewModel>();
    if (courseVm.courses.isNotEmpty) {
      _courseId = courseVm.courses.first.id;
    }
    if (widget.taskId != null) {
      final task = context.read<TaskViewModel>().findById(widget.taskId!);
      if (task != null) {
        _editing = task;
        _titleCtrl.text = task.title;
        _notesCtrl.text = task.notes;
        _effortCtrl.text = task.estimatedHours.toStringAsFixed(1);
        _courseId = task.courseId;
        _deadline = task.deadline;
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    _effortCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final taskVm = context.read<TaskViewModel>();

    // Validasi aturan bisnis ada di ViewModel.
    final errors = taskVm.validate(
      title: _titleCtrl.text,
      deadline: _deadline,
      estimatedHours: _effortCtrl.text,
    );
    if (errors.isNotEmpty || _formKey.currentState!.validate()) {
      if (errors.isNotEmpty) {
        // Tampilkan pesan error pertama lewat SnackBar agar terlihat jelas.
        final msg = errors.values.join('\n');
        _showError(msg);
        return;
      }
    }
    if (_courseId == null) {
      _showError('Pilih mata kuliah terlebih dahulu.');
      return;
    }

    setState(() => _submitting = true);
    final ok = _editing == null
        ? await taskVm.addTask(
            title: _titleCtrl.text,
            courseId: _courseId!,
            deadline: _deadline!,
            notes: _notesCtrl.text,
            estimatedHours: double.parse(_effortCtrl.text),
          )
        : await taskVm.updateTask(_editing!.copyWith(
            title: _titleCtrl.text.trim(),
            courseId: _courseId!,
            deadline: _deadline!,
            notes: _notesCtrl.text,
            estimatedHours: double.parse(_effortCtrl.text),
          ));
    setState(() => _submitting = false);

    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      _showError(taskVm.error ?? 'Gagal menyimpan tugas.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3),
      helpText: 'Pilih tenggat',
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _deadline != null
          ? TimeOfDay.fromDateTime(_deadline!)
          : const TimeOfDay(hour: 23, minute: 59),
    );
    if (time == null) return;
    setState(() {
      _deadline = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    final courseVm = context.watch<CourseViewModel>();
    final isEditing = _editing != null;
    final deadlineLabel = _deadline == null
        ? 'Pilih tanggal & jam'
        : '${_deadline!.day}/${_deadline!.month}/${_deadline!.year} '
            '${_deadline!.hour.toString().padLeft(2, '0')}:'
            '${_deadline!.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Tugas' : 'Tambah Tugas'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul tugas *',
                hintText: 'Contoh: Tugas 2 — Rancang UI',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey('course-$_courseId'),
              initialValue: _courseId,
              decoration: const InputDecoration(
                labelText: 'Mata kuliah *',
                border: OutlineInputBorder(),
              ),
              items: courseVm.courses
                  .map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Row(
                          children: [
                            CircleAvatar(backgroundColor: c.color, radius: 7),
                            const SizedBox(width: 8),
                            Flexible(child: Text(c.name, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _courseId = v),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDeadline,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Tenggat *',
                  border: const OutlineInputBorder(),
                  errorText: _deadline == null ? 'Tenggat wajib dipilih' : null,
                  suffixIcon: const Icon(Icons.calendar_month),
                ),
                child: Text(deadlineLabel),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _effortCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Estimasi jam kerja *',
                hintText: 'Contoh: 3.5',
                border: OutlineInputBorder(),
                suffixText: 'jam',
              ),
              validator: (v) {
                final val = double.tryParse(v ?? '');
                if (val == null || val <= 0) {
                  return 'Masukkan angka > 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submitting ? null : _submit,
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_submitting ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
