import 'package:flutter_test/flutter_test.dart';
import 'package:gitflowy/infrastructure/parsers/log_parser.dart';

void main() {
  late LogParser parser;

  setUp(() {
    parser = const LogParser();
  });

  group('LogParser', () {
    test('parses single commit', () {
      const output =
          'a1b2c3d4e5f6789012345678901234567890abcd|John Doe|1700000000|Initial commit';

      final commits = parser.parse(output);

      expect(commits.length, 1);
      expect(commits[0].hash.short, 'a1b2c3d');
      expect(commits[0].author, 'John Doe');
      expect(commits[0].message, 'Initial commit');
    });

    test('parses multiple commits', () {
      const output = '''a1b2c3d4e5f6789012345678901234567890abcd|Alice|1700000000|First commit
b2c3d4e5f6789012345678901234567890abcdef|Bob|1700001000|Second commit
c3d4e5f6789012345678901234567890abcdef01|Charlie|1700002000|Third commit''';

      final commits = parser.parse(output);

      expect(commits.length, 3);
      expect(commits[0].author, 'Alice');
      expect(commits[1].author, 'Bob');
      expect(commits[2].author, 'Charlie');
    });

    test('handles empty output', () {
      const output = '';
      final commits = parser.parse(output);
      expect(commits, isEmpty);
    });

    test('handles message containing separator', () {
      const output =
          'a1b2c3d4e5f6789012345678901234567890abcd|Alice|1700000000|fix: handle pipes | in messages';

      final commits = parser.parse(output);

      expect(commits.length, 1);
      expect(commits[0].message, 'fix: handle pipes | in messages');
    });

    test('skips malformed lines', () {
      const output = '''a1b2c3d4e5f6789012345678901234567890abcd|Alice|1700000000|Good commit
bad line without separators
b2c3d4e5f6789012345678901234567890abcdef|Bob|1700001000|Another good commit''';

      final commits = parser.parse(output);

      expect(commits.length, 2);
    });

    test('parses timestamp correctly', () {
      const output =
          'a1b2c3d4e5f6789012345678901234567890abcd|Alice|1700000000|test';

      final commits = parser.parse(output);

      expect(commits[0].date,
          DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000));
    });
  });
}
