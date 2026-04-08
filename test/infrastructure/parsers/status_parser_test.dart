import 'package:flutter_test/flutter_test.dart';
import 'package:gitflowy/infrastructure/parsers/status_parser.dart';

void main() {
  late StatusParser parser;

  setUp(() {
    parser = const StatusParser();
  });

  group('StatusParser', () {
    test('parses branch name', () {
      const output = '# branch.head main\n';
      final status = parser.parse(output);
      expect(status.currentBranch.value, 'main');
    });

    test('parses upstream tracking branch', () {
      const output = '''
# branch.head main
# branch.upstream origin/main
# branch.ab +0 -0
''';
      final status = parser.parse(output);
      expect(status.trackingBranch?.value, 'origin/main');
    });

    test('parses ahead/behind counts', () {
      const output = '''
# branch.head main
# branch.upstream origin/main
# branch.ab +2 -3
''';
      final status = parser.parse(output);
      expect(status.aheadCount, 2);
      expect(status.behindCount, 3);
    });

    test('parses modified file (unstaged)', () {
      const output = '''
# branch.head main
1 .M N... 100644 100644 100644 abc123 def456 lib/main.dart
''';
      final status = parser.parse(output);
      expect(status.changes.length, 1);
      expect(status.changes[0].path, 'lib/main.dart');
      expect(status.changes[0].type.symbol, 'M');
      expect(status.changes[0].stage.name, 'unstaged');
    });

    test('parses modified file (staged)', () {
      const output = '''
# branch.head main
1 M. N... 100644 100644 100644 abc123 def456 lib/main.dart
''';
      final status = parser.parse(output);
      expect(status.changes.length, 1);
      expect(status.changes[0].stage.name, 'staged');
    });

    test('parses both staged and unstaged changes for same file', () {
      const output = '''
# branch.head main
1 MM N... 100644 100644 100644 abc123 def456 lib/main.dart
''';
      final status = parser.parse(output);
      expect(status.changes.length, 2);
      expect(status.stagedChanges.length, 1);
      expect(status.unstagedChanges.length, 1);
    });

    test('parses untracked files', () {
      const output = '''
# branch.head main
? new_file.dart
''';
      final status = parser.parse(output);
      expect(status.untrackedFiles.length, 1);
      expect(status.untrackedFiles[0].path, 'new_file.dart');
    });

    test('parses conflicted files', () {
      const output = '''
# branch.head main
u UU N... 100644 100644 100644 100644 abc def ghi lib/conflict.dart
''';
      final status = parser.parse(output);
      expect(status.conflictedFiles.length, 1);
    });

    test('parses empty output as clean status', () {
      const output = '''
# branch.head main
# branch.upstream origin/main
# branch.ab +0 -0
''';
      final status = parser.parse(output);
      expect(status.isClean, isTrue);
    });

    test('parses complex scenario with multiple file types', () {
      const output = '''
# branch.head feature/login
# branch.upstream origin/feature/login
# branch.ab +1 -5
1 M. N... 100644 100644 100644 abc def lib/staged.dart
1 .M N... 100644 100644 100644 abc def lib/modified.dart
1 A. N... 100644 100644 100644 abc def lib/added.dart
1 D. N... 100644 100644 100644 abc def lib/deleted.dart
? lib/new_file.dart
''';
      final status = parser.parse(output);
      expect(status.currentBranch.value, 'feature/login');
      expect(status.aheadCount, 1);
      expect(status.behindCount, 5);
      expect(status.stagedChanges.length, 3);
      expect(status.unstagedChanges.length, 1);
      expect(status.untrackedFiles.length, 1);
    });
  });
}
