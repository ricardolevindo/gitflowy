import 'package:flutter_test/flutter_test.dart';
import 'package:gitflowy/domain/entities/repository.dart';
import 'package:gitflowy/domain/entities/workspace.dart';

void main() {
  group('Workspace', () {
    test('starts empty with no selection', () {
      const ws = Workspace();
      expect(ws.repositories, isEmpty);
      expect(ws.selectedIndex, isNull);
      expect(ws.selectedRepository, isNull);
      expect(ws.hasRepositories, isFalse);
      expect(ws.hasSelection, isFalse);
    });

    test('addRepository adds a repo and auto-selects first', () {
      const ws = Workspace();
      final repo = Repository.fromPath('/tmp/my-repo');

      final updated = ws.addRepository(repo);

      expect(updated.repositories.length, 1);
      expect(updated.selectedIndex, 0);
      expect(updated.selectedRepository?.path, '/tmp/my-repo');
    });

    test('addRepository ignores duplicates by path', () {
      const ws = Workspace();
      final repo = Repository.fromPath('/tmp/my-repo');

      final after1 = ws.addRepository(repo);
      final after2 = after1.addRepository(repo);

      expect(after2.repositories.length, 1);
    });

    test('addRepository keeps existing selection for subsequent adds', () {
      const ws = Workspace();
      final repo1 = Repository.fromPath('/tmp/repo1');
      final repo2 = Repository.fromPath('/tmp/repo2');

      final after1 = ws.addRepository(repo1);
      final after2 = after1.addRepository(repo2);

      expect(after2.repositories.length, 2);
      expect(after2.selectedIndex, 0); // Still first repo
    });

    test('removeRepository removes and adjusts selection', () {
      final ws = Workspace(
        repositories: [
          Repository.fromPath('/tmp/a'),
          Repository.fromPath('/tmp/b'),
          Repository.fromPath('/tmp/c'),
        ],
        selectedIndex: 1,
      );

      final after = ws.removeRepository('/tmp/b');

      expect(after.repositories.length, 2);
      expect(after.selectedIndex, 1); // Adjusted to 'c'
      expect(after.selectedRepository?.name, 'c');
    });

    test('removeRepository sets null when last repo removed', () {
      final ws = Workspace(
        repositories: [Repository.fromPath('/tmp/only')],
        selectedIndex: 0,
      );

      final after = ws.removeRepository('/tmp/only');

      expect(after.repositories, isEmpty);
      expect(after.selectedIndex, isNull);
    });

    test('removeRepository adjusts index when removing before selected', () {
      final ws = Workspace(
        repositories: [
          Repository.fromPath('/tmp/a'),
          Repository.fromPath('/tmp/b'),
          Repository.fromPath('/tmp/c'),
        ],
        selectedIndex: 2,
      );

      final after = ws.removeRepository('/tmp/a');

      expect(after.repositories.length, 2);
      expect(after.selectedIndex, 1); // c is now at index 1
    });

    test('selectRepository switches active repo', () {
      final ws = Workspace(
        repositories: [
          Repository.fromPath('/tmp/a'),
          Repository.fromPath('/tmp/b'),
        ],
        selectedIndex: 0,
      );

      final after = ws.selectRepository(1);

      expect(after.selectedIndex, 1);
      expect(after.selectedRepository?.name, 'b');
    });

    test('selectRepository ignores invalid index', () {
      final ws = Workspace(
        repositories: [Repository.fromPath('/tmp/a')],
        selectedIndex: 0,
      );

      final after = ws.selectRepository(5);
      expect(after.selectedIndex, 0);
    });

    test('updateRepository replaces matching repo', () {
      final repo = Repository.fromPath('/tmp/a');
      final ws = Workspace(repositories: [repo], selectedIndex: 0);

      final updated = repo.copyWith(
        currentBranch: null, // Just to trigger a copy
      );
      final after = ws.updateRepository(updated);

      expect(after.repositories.length, 1);
      expect(after.repositories.first.path, '/tmp/a');
    });
  });
}
