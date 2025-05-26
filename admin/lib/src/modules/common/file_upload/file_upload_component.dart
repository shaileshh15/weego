// file_upload/file_upload_component.dart
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'file_upload_bloc.dart';
import 'upload_ui_components.dart';

/// A widget that provides a drag-and-drop area for file uploads and displays the upload status.
class FileUploadComponent extends StatelessWidget {
  final String uploadUrl;
  final String method;
  final int? schoolId;
  final String title;
  final String statusTitle;
  final String dragDropText;
  final String orText;
  final String browseButtonText;
  final String downloadSampleText;
  final List<String> allowedExtensions;
  final String helpText;

  const FileUploadComponent({
    super.key,
    required this.uploadUrl,
    required this.method,
    this.schoolId,
    this.title = 'Upload File',
    this.statusTitle = 'Uploading Status',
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
    return BlocProvider(
      create: (context) => GetIt.instance<FileUploadBloc>()
        ..add(FileUploadEvent.initial(uploadUrl, method, schoolId)),
      //uploadUrl: uploadUrl
      child: Builder(
        builder: (context) {
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 768) {
                // Desktop layout
                return Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: UploadArea(
                            title: title,
                            dragDropText: dragDropText,
                            orText: orText,
                            browseButtonText: browseButtonText,
                            downloadSampleText: downloadSampleText,
                            allowedExtensions: allowedExtensions,
                            helpText: helpText,
                          ),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: UploadStatusWidget(
                            title: statusTitle,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                // Mobile layout
                return Column(
                  children: [
                    UploadArea(
                      title: title,
                      dragDropText: dragDropText,
                      orText: orText,
                      browseButtonText: browseButtonText,
                      downloadSampleText: downloadSampleText,
                      allowedExtensions: allowedExtensions,
                      helpText: helpText,
                    ),
                    const SizedBox(height: 24),
                    UploadStatusWidget(
                      title: statusTitle,
                    ),
                  ],
                );
              }
            },
          );
        },
      ),
    );
  }
}

class UploadStatusWidget extends StatelessWidget {
  final String title;

  const UploadStatusWidget({
    super.key,
    this.title = 'Uploading Status',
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
          const SizedBox(height: 16),
          BlocBuilder<FileUploadBloc, FileUploadState>(
            builder: (context, state) {
              if (state.files.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text('No files selected for upload'),
                  ),
                );
              }

              return Column(
                children: state.files
                    .map((file) => UploadStatusItem(file: file))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class UploadStatusItem extends StatelessWidget {
  final UploadFile file;

  const UploadStatusItem({
    super.key,
    required this.file,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildFileTypeIcon(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      file.fileName,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    if (file.status != UploadStatus.completed)
                      IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () => _removeFile(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  file.fileSize,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 8,
                      width: MediaQuery.of(context).size.width *
                          0.5 *
                          file.progress,
                      decoration: BoxDecoration(
                        color: _getProgressColor(),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${file.progress}%',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                if (file.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      file.errorMessage!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileTypeIcon() {
    final extension = file.fileName.split('.').last.toLowerCase();

    Color bgColor;
    String label;

    switch (extension) {
      case 'csv':
        bgColor = Colors.green.shade100;
        label = 'CSV';
        break;
      case 'xlsx':
      case 'xls':
        bgColor = Colors.blue.shade100;
        label = 'XLS';
        break;
      case 'vcf':
        bgColor = Colors.orange.shade100;
        label = 'VCF';
        break;
      default:
        bgColor = Colors.grey.shade100;
        label = extension.toUpperCase();
    }

    return Container(
      width: 40,
      height: 50,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
          color: bgColor
              .withBlue(bgColor.blue - 50)
              .withRed(bgColor.red - 50)
              .withGreen(bgColor.green - 50),
        ),
      ),
    );
  }

  Color _getProgressColor() {
    switch (file.status) {
      case UploadStatus.completed:
        return Colors.green;
      case UploadStatus.error:
        return Colors.red;
      case UploadStatus.uploading:
      case UploadStatus.idle:
        return Colors.green.shade300;
    }
  }

  void _removeFile(BuildContext context) {
    context.read<FileUploadBloc>().add(
          FileUploadEvent.removeFile(file.fileName),
        );
  }
}
