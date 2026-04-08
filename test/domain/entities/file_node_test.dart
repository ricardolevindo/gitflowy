import 'package:flutter_test/flutter_test.dart';
import 'package:gitflowy/domain/entities/file_node.dart';

void main() {
  group('FileNode', () {
    test('file node reports correct type', () {
      const node = FileNode(
        name: 'main.dart',
        path: '/repo/lib/main.dart',
        type: FileNodeType.file,
      );

      expect(node.isFile, isTrue);
      expect(node.isFolder, isFalse);
      expect(node.isLoaded, isTrue);
    });

    test('folder node with null children is not loaded', () {
      const node = FileNode(
        name: 'lib',
        path: '/repo/lib',
        type: FileNodeType.folder,
        children: null,
      );

      expect(node.isFolder, isTrue);
      expect(node.isLoaded, isFalse);
    });

    test('folder with empty children is loaded', () {
      const node = FileNode(
        name: 'empty',
        path: '/repo/empty',
        type: FileNodeType.folder,
        children: [],
      );

      expect(node.isLoaded, isTrue);
    });

    test('withChildren creates new node with children', () {
      const node = FileNode(
        name: 'src',
        path: '/repo/src',
        type: FileNodeType.folder,
      );

      const child = FileNode(
        name: 'file.dart',
        path: '/repo/src/file.dart',
        type: FileNodeType.file,
      );

      final updated = node.withChildren([child]);

      expect(updated.children, hasLength(1));
      expect(updated.children!.first.name, 'file.dart');
      expect(updated.name, 'src');
    });

    test('equality is based on path', () {
      const a = FileNode(
        name: 'file.dart',
        path: '/repo/file.dart',
        type: FileNodeType.file,
      );
      const b = FileNode(
        name: 'file.dart',
        path: '/repo/file.dart',
        type: FileNodeType.file,
      );
      const c = FileNode(
        name: 'file.dart',
        path: '/other/file.dart',
        type: FileNodeType.file,
      );

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });
  });
}
