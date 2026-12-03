// main.dart — Titik masuk TugasKu Mobile.
//
// Menyusun provider global: CourseViewModel di atas TaskViewModel
// (TaskView memerlukan data warna mata kuliah).
// View memakai Consumer/ChangeNotifierProvider untuk membaca state.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/course_viewmodel.dart';
import 'viewmodels/task_viewmodel.dart';
import 'views/home_page.dart';
import 'views/task_detail_page.dart';
import 'views/task_form_page.dart';

void main() {
  runApp(const TugasKuApp());
}

class TugasKuApp extends StatelessWidget {
  const TugasKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CourseViewModel()),
        ChangeNotifierProvider(create: (_) => TaskViewModel()),
      ],
      child: MaterialApp(
        title: 'TugasKu Mobile',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF3949AB), // indigo akademik
          ),
          cardTheme: const CardThemeData(margin: EdgeInsets.zero),
        ),
        home: const HomePage(),
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case TaskFormPage.quickAddRoute:
              return MaterialPageRoute(
                builder: (_) => const TaskFormPage.quickAdd(),
                settings: settings,
              );
            case TaskDetailPage.route:
              final taskId = settings.arguments as String;
              return MaterialPageRoute(
                builder: (_) => TaskDetailPage(taskId: taskId),
                settings: settings,
              );
            case TaskFormPage.detailRoute:
              final taskId = settings.arguments as String;
              return MaterialPageRoute(
                builder: (_) => TaskFormPage(taskId: taskId),
                settings: settings,
              );
          }
          return null;
        },
      ),
    );
  }
}
