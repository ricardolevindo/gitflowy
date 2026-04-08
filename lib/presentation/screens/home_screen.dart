import 'package:flutter/material.dart';
import 'package:gitflowy/presentation/providers/repository_providers.dart';
import 'package:gitflowy/presentation/screens/dashboard_screen.dart';
import 'package:gitflowy/presentation/screens/diff_viewer_panel.dart';
import 'package:gitflowy/presentation/screens/incoming_commits_panel.dart';
import 'package:gitflowy/presentation/screens/main_shell.dart';
import 'package:gitflowy/presentation/widgets/file_viewer_panel.dart';

/// The root screen of the application.
///
/// Uses [MainShell] for layout and switches the main content area
/// based on the [activePanelProvider].
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MainShell(
      contentBuilder: (context, ref) {
        final activePanel = ref.watch(activePanelProvider);

        return switch (activePanel) {
          ContentPanel.dashboard => const DashboardPanel(),
          ContentPanel.fileViewer => const FileViewerPanel(),
          ContentPanel.diffViewer => const DiffViewerPanel(),
          ContentPanel.incomingCommits => const IncomingCommitsPanel(),
        };
      },
    );
  }
}
