// home_page.dart — Kerangka navigasi (shell) dengan bottom navigation.
// Anak layar: Today, Upcoming, Smart Capture, Courses.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/course_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import 'courses_page.dart';
import 'smart_capture_page.dart';
import 'task_form_page.dart';
import 'today_page.dart';
import 'upcoming_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  final _pages = const [
    TodayPage(),
    UpcomingPage(),
    SmartCapturePage(),
    CoursesPage(),
  ];

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  /// Memuat data awal lewat ViewModel (bukan langsung ke repository).
  Future<void> _bootstrap() async {
    final courseVm = context.read<CourseViewModel>();
    final taskVm = context.read<TaskViewModel>();
    await courseVm.seedIfEmpty();
    await taskVm.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TugasKu Mobile'),
        centerTitle: false,
        actions: [
          // Tombol Quick Add: jalan pintas tambah tugas.
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Tambah tugas cepat',
              icon: const Icon(Icons.add_task),
              onPressed: () =>
                  Navigator.pushNamed(context, TaskFormPage.quickAddRoute),
            ),
          ),
        ],
      ),
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.today_outlined),
              selectedIcon: Icon(Icons.today),
              label: 'Today'),
          NavigationDestination(
              icon: Icon(Icons.upcoming_outlined),
              selectedIcon: Icon(Icons.upcoming),
              label: 'Upcoming'),
          NavigationDestination(
              icon: Icon(Icons.document_scanner_outlined),
              selectedIcon: Icon(Icons.document_scanner),
              label: 'Smart Capture'),
          NavigationDestination(
              icon: Icon(Icons.school_outlined),
              selectedIcon: Icon(Icons.school),
              label: 'Courses'),
        ],
      ),
    );
  }
}
