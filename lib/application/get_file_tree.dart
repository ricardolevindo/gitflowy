import 'package:gitflowy/domain/entities/file_node.dart';
import 'package:gitflowy/domain/repositories/file_system_repository.dart';
import 'package:gitflowy/shared/result.dart';

/// Retrieves the file tree for a given directory path.
///
/// Used by the explorer panel to lazily load folder contents.
class GetFileTree {
  const GetFileTree({required this.fileSystem});

  final FileSystemRepository fileSystem;

  Future<Result<List<FileNode>>> call(String directoryPath) {
    return fileSystem.listDirectory(directoryPath);
  }
}
