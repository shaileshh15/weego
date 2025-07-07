import 'dart:io';
import 'package:file_selector/file_selector.dart';

class UploadItem {
  final String id;
  final XFile file;
  final Map<String, dynamic>? metadata;

  UploadItem({
    required this.id,
    required this.file,
    this.metadata,
  });
}
