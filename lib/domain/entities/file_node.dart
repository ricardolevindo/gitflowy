/// Represents a node in the file system tree.
///
/// Used to display the repository's file structure in the explorer panel.
/// Supports lazy loading — children may be `null` for unexpanded folders.
class FileNode {
  const FileNode({
    required this.name,
    required this.path,
    required this.type,
    this.children,
  });

  final String name;
  final String path;
  final FileNodeType type;

  /// `null` means not yet loaded (lazy). Empty list means loaded but empty.
  final List<FileNode>? children;

  bool get isFile => type == FileNodeType.file;
  bool get isFolder => type == FileNodeType.folder;
  bool get isLoaded => type == FileNodeType.file || children != null;

  FileNode withChildren(List<FileNode> children) {
    return FileNode(
      name: name,
      path: path,
      type: type,
      children: children,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FileNode &&
          runtimeType == other.runtimeType &&
          path == other.path;

  @override
  int get hashCode => path.hashCode;

  @override
  String toString() => 'FileNode($name, $type)';
}

enum FileNodeType {
  file,
  folder;
}
