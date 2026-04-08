import 'package:gitflowy/domain/entities/file_node.dart';
import 'package:gitflowy/shared/result.dart';

/// Abstraction over file system operations for the explorer panel.
///
/// Reads directory structure and builds [FileNode] trees.
/// All file-system interactions MUST go through this interface.
abstract class FileSystemRepository {
  /// Returns the top-level children of [directoryPath].
  ///
  /// Ignores hidden folders (.git), build artifacts, and node_modules.
  /// Returns folders first, sorted alphabetically.
  Future<Result<List<FileNode>>> listDirectory(String directoryPath);

  /// Reads the content of a file at [filePath].
  Future<Result<String>> readFile(String filePath);
}
