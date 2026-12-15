import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PickedFile {
  const PickedFile({
    required this.name,
    required this.bytes,
    required this.sizeBytes,
  });

  final String name;
  final Uint8List bytes;
  final int sizeBytes;
}

/// Picks a file from the device. Screens use this interface, so tests can
/// fake it and the plugin is used in one place only.
abstract interface class FilePickerService {
  Future<PickedFile?> pick({bool imagesOnly = false});
}

class PluginFilePickerService implements FilePickerService {
  @override
  Future<PickedFile?> pick({bool imagesOnly = false}) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions:
          imagesOnly ? ['jpg', 'jpeg', 'png'] : ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (files.isEmpty) return null;
    final file = files.first;

    // This version returns a file path, not the bytes, so read the file.
    final path = file.path;
    if (path == null) return null;
    final Uint8List bytes = await File(path).readAsBytes();
    return PickedFile(name: file.name, bytes: bytes, sizeBytes: bytes.length);
  }
}

final filePickerServiceProvider =
    Provider<FilePickerService>((ref) => PluginFilePickerService());
