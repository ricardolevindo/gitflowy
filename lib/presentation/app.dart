import 'package:flutter/material.dart';
import 'package:gitflowy/presentation/screens/repository_selector_screen.dart';
import 'package:gitflowy/presentation/theme/app_theme.dart';

class GitFlowyApp extends StatelessWidget {
  const GitFlowyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GitFlowy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const RepositorySelectorScreen(),
    );
  }
}
