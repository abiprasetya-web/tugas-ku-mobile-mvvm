// smart_capture_page.dart — Smart Capture versi sederhana.
//
// Proposal asli memakai AI (Gemini via Firebase AI Logic) untuk mengubah
// teks soal menjadi draf tugas. Untuk tugas MVVM ini, parser LOKAL sederhana
// yang menggantikan AI: mencari tanggal & kata kunci dari teks yang ditempel.
// Pengguna tetap dapat mengedit draf sebelum menyimpan — tidak ada data
// tersimpan tanpa konfirmasi.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../viewmodels/course_viewmodel.dart';
import 'task_form_page.dart';

class SmartCapturePage extends StatefulWidget {
  const SmartCapturePage({super.key});

  @override
  State<SmartCapturePage> createState() => _SmartCapturePageState();
}

class _SmartCapturePageState extends State<SmartCapturePage> {
  final _inputCtrl = TextEditingController();
  TaskModel? _draft;

  final _months = {
    'januari': 1, 'februari': 2, 'maret': 3, 'april': 4, 'mei': 5,
    'juni': 6, 'juli': 7, 'agustus': 8, 'september': 9,
    'oktober': 10, 'november': 11, 'desember': 12,
  };

  final _courseKeywords = {
    'mobile': 'Pemrograman Mobile',
    'android': 'Pemrograman Mobile',
    'flutter': 'Pemrograman Mobile',
    'basis data': 'Basis Data',
    'sql': 'Basis Data',
    'database': 'Basis Data',
    'rpl': 'Rekayasa Perangkat Lunak',
    'uml': 'Rekayasa Perangkat Lunak',
  };

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  /// Parser lokal: cari pola "20/07/2026", "20-07-2026", atau "20 juli 2026",
  /// lalu susun draf tugas. Kembalikan null bila teks kosong.
  TaskModel? _parse(String text) {
    if (text.trim().isEmpty) return null;

    final lower = text.toLowerCase();
    DateTime? deadline;
    int estimatedHours = 3; // bawaan bila tidak ketemu

    final dateSlash =
        RegExp(r'\b(\d{1,2})[/-](\d{1,2})[/-](\d{4})\b').firstMatch(lower);
    final dateText = RegExp(r'\b(\d{1,2})\s+([a-z]+)(?:\s+(\d{4}))?\b')
        .allMatches(lower)
        .where((m) => _months.containsKey(m.group(2)))
        .toList();

    final now = DateTime.now();
    if (dateSlash != null) {
      deadline = DateTime(
        int.parse(dateSlash.group(3)!),
        int.parse(dateSlash.group(2)!),
        int.parse(dateSlash.group(1)!),
        23,
        59,
      );
    } else if (dateText.isNotEmpty) {
      final m = dateText.first;
      final year = m.group(3) != null ? int.parse(m.group(3)!) : now.year;
      deadline = DateTime(
        year,
        _months[m.group(2)]!,
        int.parse(m.group(1)!),
        23,
        59,
      );
    }

    final hoursMatch =
        RegExp(r'\b(\d{1,2})(?:\s*[-–]\s*\d{1,2})?\s*jam\b').firstMatch(lower);
    if (hoursMatch != null) {
      estimatedHours = int.parse(hoursMatch.group(1)!);
    }

    // Judul draf: baris pertama tidak kosong, dibersihkan dari penomoran.
    final firstLine = text
        .split('\n')
        .map((l) => l.trim())
        .firstWhere((l) => l.isNotEmpty, orElse: () => 'Tugas baru');
    final title = firstLine
        .replaceFirst(RegExp(r'^[#*\s\d.()[\]-]+'), '')
        .trim();
    final cleanTitle = title.isEmpty ? 'Tugas baru' : title;

    // Cocokkan mata kuliah lewat kata kunci (kalau ada).
    final courseVm = context.read<CourseViewModel>();
    String? courseId;
    for (final entry in _courseKeywords.entries) {
      if (lower.contains(entry.key)) {
        final match = courseVm.courses
            .where((c) => c.name.toLowerCase().contains(entry.key))
            .toList();
        if (match.isNotEmpty) {
          courseId = match.first.id;
          break;
        }
      }
    }
    courseId ??= courseVm.courses.isNotEmpty ? courseVm.courses.first.id : '';

    return TaskModel(
      id: 'draft-${DateTime.now().millisecondsSinceEpoch}',
      title: cleanTitle,
      courseId: courseId,
      deadline: deadline ?? DateTime(now.year, now.month, now.day + 7, 23, 59),
      notes: text.trim(),
      estimatedHours: estimatedHours.toDouble(),
    );
  }

  void _generateDraft() {
    final draft = _parse(_inputCtrl.text);
    if (draft == null) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
            const SnackBar(content: Text('Tempel teks tugas terlebih dahulu.')));
      return;
    }
    setState(() => _draft = draft);
  }

  @override
  Widget build(BuildContext context) {
    final courseVm = context.watch<CourseViewModel>();
    final deadlineText = _draft == null
        ? '-'
        : '${_draft!.deadline.day}/${_draft!.deadline.month}/${_draft!.deadline.year}';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Tempel teks soal tugas di bawah — TugasKu akan mengekstrak judul, '
          'mata kuliah, tenggat, dan estimasi jam menjadi draf tugas.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _inputCtrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Contoh:\nTugas 2 Pemrograman Mobile — membuat UI '
                'dengan Flutter.\nDikumpulkan 20/07/2026. Estimasi 5 jam.',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _generateDraft,
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Buat draf'),
        ),
        if (_draft != null) ...[
          const SizedBox(height: 20),
          Text('Draf tugas (periksa sebelum menyimpan)',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DraftRow(label: 'Judul', value: _draft!.title),
                  _DraftRow(
                    label: 'Mata kuliah',
                    value: _draft!.courseId.isEmpty
                        ? 'Pilih di layar berikutnya'
                        : (courseVm.findById(_draft!.courseId)?.name ??
                            'Tidak dikenal'),
                  ),
                  _DraftRow(label: 'Tenggat', value: deadlineText),
                  _DraftRow(
                      label: 'Estimasi jam',
                      value: _draft!.estimatedHours.toStringAsFixed(1)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Edit teks'),
                  onPressed: () => setState(() => _draft = null),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('Lanjut edit & simpan'),
                  onPressed: () async {
                    // Buka form tambah untuk melengkapi/mengoreksi draf.
                    await Navigator.pushNamed(
                      context,
                      TaskFormPage.quickAddRoute,
                    );
                    if (mounted) setState(() => _draft = null);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Catatan: Smart Capture versi tugas ini memakai parser teks lokal. '
            'Integrasi AI (Gemini via Firebase AI Logic) seperti pada proposal '
            'memerlukan konfigurasi Firebase dan kredensial tersendiri.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
        ],
      ],
    );
  }
}

class _DraftRow extends StatelessWidget {
  final String label;
  final String value;

  const _DraftRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
