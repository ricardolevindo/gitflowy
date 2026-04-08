import 'package:flutter_test/flutter_test.dart';
import 'package:gitflowy/domain/entities/diff_result.dart';
import 'package:gitflowy/infrastructure/parsers/diff_parser.dart';

void main() {
  late DiffParser parser;

  setUp(() {
    parser = const DiffParser();
  });

  group('DiffParser', () {
    test('parses empty diff', () {
      final result = parser.parse('');
      expect(result.isEmpty, isTrue);
    });

    test('parses single file diff with additions and deletions', () {
      const output = '''diff --git a/lib/main.dart b/lib/main.dart
index abc1234..def5678 100644
--- a/lib/main.dart
+++ b/lib/main.dart
@@ -1,5 +1,6 @@
 import 'package:flutter/material.dart';
+import 'package:gitflowy/app.dart';
 
 void main() {
-  runApp(const MyApp());
+  runApp(const GitFlowyApp());
 }''';

      final result = parser.parse(output);

      expect(result.files.length, 1);
      expect(result.files[0].path, 'lib/main.dart');
      expect(result.files[0].additions, 2);
      expect(result.files[0].deletions, 1);
    });

    test('parses multiple file diffs', () {
      const output = '''diff --git a/lib/a.dart b/lib/a.dart
index abc..def 100644
--- a/lib/a.dart
+++ b/lib/a.dart
@@ -1,3 +1,4 @@
 line1
+added
 line2
 line3
diff --git a/lib/b.dart b/lib/b.dart
index abc..def 100644
--- a/lib/b.dart
+++ b/lib/b.dart
@@ -1,3 +1,2 @@
 line1
-removed
 line3''';

      final result = parser.parse(output);

      expect(result.files.length, 2);
      expect(result.files[0].path, 'lib/a.dart');
      expect(result.files[1].path, 'lib/b.dart');
      expect(result.totalAdditions, 1);
      expect(result.totalDeletions, 1);
    });

    test('handles binary files', () {
      const output = '''diff --git a/image.png b/image.png
Binary files a/image.png and b/image.png differ''';

      final result = parser.parse(output);

      expect(result.files.length, 1);
      expect(result.files[0].isBinary, isTrue);
    });

    test('parses diff line types correctly', () {
      const output = '''diff --git a/file.dart b/file.dart
index abc..def 100644
--- a/file.dart
+++ b/file.dart
@@ -1,3 +1,3 @@
 context line
-old line
+new line''';

      final result = parser.parse(output);
      final lines = result.files[0].hunks[0].lines;

      expect(lines.length, 3);
      expect(lines[0].type, DiffLineType.context);
      expect(lines[1].type, DiffLineType.deletion);
      expect(lines[2].type, DiffLineType.addition);
    });

    test('parses line numbers correctly', () {
      const output = '''diff --git a/file.dart b/file.dart
index abc..def 100644
--- a/file.dart
+++ b/file.dart
@@ -10,3 +20,3 @@
 context line
-old line
+new line''';

      final result = parser.parse(output);
      final lines = result.files[0].hunks[0].lines;

      final contextLine = lines[0];
      expect(contextLine.oldLineNumber, 10);
      expect(contextLine.newLineNumber, 20);
    });
  });
}
