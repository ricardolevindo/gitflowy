import 'package:gitflowy/domain/repositories/file_system_repository.dart';
import 'package:gitflowy/shared/result.dart';

/// Opens and reads the content of a file.
class OpenFile {
  const OpenFile({required this.fileSystem});

  final FileSystemRepository fileSystem;

  Future<Result<String>> call(String filePath) {
    return fileSystem.readFile(filePath);
  }
}
