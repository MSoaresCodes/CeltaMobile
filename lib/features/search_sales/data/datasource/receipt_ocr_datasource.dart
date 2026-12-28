import 'dart:io';
import 'dart:ui' as ui;

import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class ReceiptOcrDatasource implements IReceiptOcrDatasource {
  const ReceiptOcrDatasource();

  @override
  Future<ReceiptReadingEntity> read(String path) async {
    if (!PlatformUtil.isMobile) {
      throw UnsupportedError('Receipt OCR');
    }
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
