import 'package:gitflowy/domain/entities/repository.dart';

/// Represents a collection of Git repositories the user is working with.
///
/// A workspace holds the list of all added repositories and tracks
/// which one is currently selected for operations.
class Workspace {
  const Workspace({
    this.repositories = const [],
    this.selectedIndex,
  });

  final List<Repository> repositories;
  final int? selectedIndex;

  Repository? get selectedRepository {
    if (selectedIndex == null || selectedIndex! >= repositories.length) {
      return null;
    }
    return repositories[selectedIndex!];
  }

  bool get hasRepositories => repositories.isNotEmpty;
  bool get hasSelection => selectedRepository != null;

  Workspace addRepository(Repository repo) {
    if (repositories.any((r) => r.path == repo.path)) return this;
    final updated = [...repositories, repo];
    return Workspace(
      repositories: updated,
      selectedIndex: selectedIndex ?? updated.length - 1,
    );
  }

  Workspace removeRepository(String path) {
    final index = repositories.indexWhere((r) => r.path == path);
    if (index == -1) return this;

    final updated = [...repositories]..removeAt(index);
    int? newIndex = selectedIndex;

    if (updated.isEmpty) {
      newIndex = null;
    } else if (selectedIndex != null) {
      if (index == selectedIndex) {
        newIndex = index < updated.length ? index : updated.length - 1;
      } else if (index < selectedIndex!) {
        newIndex = selectedIndex! - 1;
      }
    }

    return Workspace(repositories: updated, selectedIndex: newIndex);
  }

  Workspace selectRepository(int index) {
    if (index < 0 || index >= repositories.length) return this;
    return Workspace(repositories: repositories, selectedIndex: index);
  }

  Workspace updateRepository(Repository updated) {
    final index = repositories.indexWhere((r) => r.path == updated.path);
    if (index == -1) return this;
    final list = [...repositories]..[index] = updated;
    return Workspace(repositories: list, selectedIndex: selectedIndex);
  }
}
