import 'dart:io';
import 'dart:ui' as ui;

import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class ReceiptOcrDatasource implements IReceiptOcrDatasource {
  const ReceiptOcrDatasource();

  @override
  Future<String?> pick() async {
    //TODO add web impl
    if (!PlatformUtil.isMobile) throw UnsupportedError('Receipt capture');
    final image = await FilePicker.pickFile(type: FileType.image);
    final path = image?.path;
    if (path == null) return null;
    try {
      await _validate(path);
      return path;
    } catch (_) {
      await release(path);
      rethrow;
    }
  }

  @override
  Future<void> release(String path) async {
    if (!PlatformUtil.isMobile) return;
    try {
      final file = File(path);
      final resolved = await file.resolveSymbolicLinks();
      // Never remove a gallery original outside the app's temporary storage.
      for (final directory in [
        Directory.systemTemp,
        await getTemporaryDirectory(),
      ]) {
        final root = await directory.resolveSymbolicLinks();
        if (resolved.startsWith('$root/')) {
          await file.delete();
          return;
        }
      }
    } catch (_) {
      // The OS can evict a cached file while the picker is open.
    }
  }

  Future<void> _validate(String path) async {
    final file = File(path);
    final size = await file.length();
    if (size < 8 || size > 10 * 1024 * 1024) throw const FormatException();
    final header = await file.openRead(0, 8).first;
    if (!listEquals(header.take(3).toList(), [255, 216, 255]) &&
        !listEquals(header, [137, 80, 78, 71, 13, 10, 26, 10])) {
      throw const FormatException();
    }
    final buffer = await ui.ImmutableBuffer.fromFilePath(path);
    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      try {
        if (descriptor.width * descriptor.height > 16000000) {
          throw const FormatException();
        }
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
  }

  @override
  Future<ReceiptReadingEntity> read(String path) async {
    if (!PlatformUtil.isMobile) {
      throw UnsupportedError('Receipt OCR');
    }
    await _validate(path);
    final recognizer = TextRecognizer();
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(path),
      );
      return const ReceiptParser().parse(result.text);
    } finally {
      await recognizer.close();
    }
  }
}
