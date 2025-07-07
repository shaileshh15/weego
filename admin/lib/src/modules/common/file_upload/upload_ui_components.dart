// file_upload/widgets/drag_drop_area.dart
import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:shared/shared.dart';

import 'file_upload_bloc.dart';

class UploadArea extends StatelessWidget {
  final String title;
  final String dragDropText;
  final String orText;
  final String browseButtonText;
  final String downloadSampleText;
  final List<String> allowedExtensions;
  final String helpText;

  const UploadArea({
    super.key,
    this.title = 'Upload File',
    this.dragDropText = 'Drag and Drop your Files here',
    this.orText = '(or)',
    this.browseButtonText = 'Browse Files',
    this.downloadSampleText = 'Download sample file',
    this.allowedExtensions = const ['csv', 'xlsx', 'xls', 'vcf'],
    this.helpText =
        'You can import up to 5000 records through an .xls, .xlsx, .vcf or .csv file. To import more than 5000 records at a time, use a .csv file.',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          DragDropArea(
            onFileSelected: (file) => _handleFileSelection(context, file),
            dragDropText: dragDropText,
            orText: orText,
            browseButtonText: browseButtonText,
            allowedExtensions: allowedExtensions,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(downloadSampleText),
              const SizedBox(width: 4),
              // InkWell(
              //   onTap: () => _downloadSampleFile(context, 'csv'),
              //   child: const Text(
              //     'CSV',
              //     style: TextStyle(color: Colors.blue),
              //   ),
              // ),
              // const Text(' or '),
              InkWell(
                onTap: () => _downloadSampleFile(context, 'xlsx'),
                child: const Text(
                  'XLSX',
                  style: TextStyle(color: Colors.blue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            helpText,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
          ),
        ],
      ),
    );
  }

  void _handleFileSelection(BuildContext context, XFile file) {
    context.read<FileUploadBloc>().add(FileUploadEvent.addFile(file));
  }

  void _downloadSampleFile(BuildContext context, String fileType) {
    // Implementation for downloading sample file would go here
    context.read<FileUploadBloc>().add(FileUploadEvent.downloadFile());
  }
}

class DragDropArea extends StatelessWidget {
  final Function(XFile) onFileSelected;
  final String dragDropText;
  final String orText;
  final String browseButtonText;
  final List<String> allowedExtensions;
  DropzoneViewController? controller;

  DragDropArea({
    super.key,
    required this.onFileSelected,
    required this.dragDropText,
    required this.orText,
    required this.browseButtonText,
    required this.allowedExtensions,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          // Dropzone for drag and drop functionality
          if (kIsWeb) ...[
            DropzoneView(
              operation: DragOperation.copy,
              cursor: CursorType.grab,
              onCreated: (DropzoneViewController ctrl) => controller = ctrl,
              // onLoaded: () => print('Zone loaded'),
              onError: (String? ev) => errorToast(context,
                  errorTitle: "Upload failed",
                  errorDescription: 'Error picking file: $ev'),
              onDropFile: (DropzoneFileInterface file) async {
                final String filePath =
                    await controller?.createFileUrl(file) ?? "";
                final XFile xFile =
                    XFile(filePath, name: file.name, length: file.size);
                onFileSelected(xFile);
              },
            ),
          ],
          DottedBorder(
            borderType: BorderType.RRect,
            radius: const Radius.circular(8),
            color: Colors.grey.shade400,
            dashPattern: const [6, 3],
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(16),
                    child: const Icon(
                      Icons.cloud_upload_outlined,
                      size: 40,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    dragDropText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(orText),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => _pickFile(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      side: const BorderSide(color: Colors.blue),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    child: Text(browseButtonText),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFile(BuildContext context) async {
    try {
      // Create file type filter
      final typeGroup = XTypeGroup(
        label: 'Acceptable files',
        extensions: allowedExtensions,
      );

      // Open file picker
      final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);

      if (file != null) {
        onFileSelected(file);
      }
    } catch (e) {
      if (context.mounted) {
        errorToast(context,
            errorTitle: "Upload failed",
            errorDescription: 'Error picking file: ${e.toString()}');
      }
    }
  }
}
