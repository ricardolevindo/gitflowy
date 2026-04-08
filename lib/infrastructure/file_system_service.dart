import 'dart:io';

import 'package:gitflowy/domain/entities/file_node.dart';
import 'package:gitflowy/domain/repositories/file_system_repository.dart';
import 'package:gitflowy/shared/result.dart';

/// Concrete implementation of [FileSystemRepository] using dart:io.
///
/// Reads directories lazily, ignoring hidden and build-related folders
/// for performance and relevance.
class FileSystemService implements FileSystemRepository {
  const FileSystemService();

  /// Directories to ignore in the explorer panel.
  static const _ignoredDirNames = {
    '.git',
    '.dart_tool',
    '.idea',
    '.vscode',
    'node_modules',
    'build',
    '.gradle',
    '__pycache__',
    '.DS_Store',
    'Thumbs.db',
  };

  @override
  Future<Result<List<FileNode>>> listDirectory(String directoryPath) async {
    try {
      final dir = Directory(directoryPath);
      if (!dir.existsSync()) {
        return Failure(GitFailure('Directory not found: $directoryPath'));
      }

      final entities = dir.listSync()
        ..sort((a, b) {
          final aIsDir = a is Directory;
          final bIsDir = b is Directory;
          if (aIsDir != bIsDir) return aIsDir ? -1 : 1;
          return _baseName(a.path)
              .toLowerCase()
              .compareTo(_baseName(b.path).toLowerCase());
        });

      final nodes = <FileNode>[];
      for (final entity in entities) {
        final name = _baseName(entity.path);

        // Skip hidden files/dirs and ignored directories.
        if (name.startsWith('.') && _ignoredDirNames.contains(name)) continue;
        if (_ignoredDirNames.contains(name)) continue;

        if (entity is Directory) {
          nodes.add(FileNode(
            name: name,
            path: entity.path,
            type: FileNodeType.folder,
            children: null, // Lazy: not loaded yet
          ));
        } else if (entity is File) {
          nodes.add(FileNode(
            name: name,
            path: entity.path,
            type: FileNodeType.file,
          ));
        }
      }

      return Success(nodes);
    } catch (e) {
      return Failure(GitFailure('Failed to read directory: $e'));
    }
  }

  @override
  Future<Result<String>> readFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        return Failure(GitFailure('File not found: $filePath'));
      }
      final content = await file.readAsString();
      return Success(content);
    } on FileSystemException catch (e) {
      return Failure(GitFailure('Cannot read file: ${e.message}'));
    }
  }

  String _baseName(String path) {
    return path.split('/').last.split('\\').last;
  }
}
