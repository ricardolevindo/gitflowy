import 'package:flutter_test/flutter_test.dart';
import 'package:gitflowy/domain/entities/file_node.dart';
import 'package:gitflowy/domain/repositories/file_system_repository.dart';
import 'package:gitflowy/application/get_file_tree.dart';
import 'package:gitflowy/application/open_file.dart';
import 'package:gitflowy/shared/result.dart';

/// Mock FileSystemRepository for testing.
class MockFileSystemRepository implements FileSystemRepository {
  final Map<String, List<FileNode>> directories;
  final Map<String, String> files;

  const MockFileSystemRepository({
    this.directories = const {},
    this.files = const {},
  });

  @override
  Future<Result<List<FileNode>>> listDirectory(String directoryPath) async {
    final nodes = directories[directoryPath];
    if (nodes == null) {
      return Failure(GitFailure('Directory not found: $directoryPath'));
    }
    return Success(nodes);
  }

  @override
  Future<Result<String>> readFile(String filePath) async {
    final content = files[filePath];
    if (content == null) {
      return Failure(GitFailure('File not found: $filePath'));
    }
    return Success(content);
  }
}

void main() {
  group('GetFileTree', () {
    test('returns file nodes for a valid directory', () async {
      const mockFs = MockFileSystemRepository(
        directories: {
          '/repo': [
            FileNode(name: 'lib', path: '/repo/lib', type: FileNodeType.folder),
            FileNode(
                name: 'pubspec.yaml',
                path: '/repo/pubspec.yaml',
                type: FileNodeType.file),
          ],
        },
      );

      const useCase = GetFileTree(fileSystem: mockFs);
      final result = await useCase('/repo');

      expect(result.isSuccess, isTrue);
      final nodes = result.dataOrNull!;
      expect(nodes.length, 2);
      expect(nodes[0].name, 'lib');
      expect(nodes[1].name, 'pubspec.yaml');
    });

    test('returns failure for non-existent directory', () async {
      const mockFs = MockFileSystemRepository();
      const useCase = GetFileTree(fileSystem: mockFs);
      final result = await useCase('/nonexistent');

      expect(result.isFailure, isTrue);
    });
  });

  group('OpenFile', () {
    test('reads file content', () async {
      const mockFs = MockFileSystemRepository(
        files: {'/repo/main.dart': 'void main() {}'},
      );

      const useCase = OpenFile(fileSystem: mockFs);
      final result = await useCase('/repo/main.dart');

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, 'void main() {}');
    });

    test('returns failure for missing file', () async {
      const mockFs = MockFileSystemRepository();
      const useCase = OpenFile(fileSystem: mockFs);
      final result = await useCase('/missing.txt');

      expect(result.isFailure, isTrue);
    });
  });
}
