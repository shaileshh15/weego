import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_selector/file_selector.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:get_it/get_it.dart';
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import '../file_upload/file_upload_bloc.dart';

/// Enhanced file upload module with parallel uploads, progress indicators, and thumbnails
class EnhancedFileUploadModule extends StatefulWidget {
  final Function(List<String>) onFilesUploaded;
  final List<String>? currentFileUrls;
  final String title;
  final List<String> allowedExtensions;
  final int maxFileSizeInMB;
  final String uploadEndpoint;
  final String method;
  final int? schoolId;
  final bool allowMultiple;
  final int maxFiles;

  const EnhancedFileUploadModule({
    super.key,
    required this.onFilesUploaded,
    this.currentFileUrls,
    required this.title,
    this.allowedExtensions = const ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
    this.maxFileSizeInMB = 5,
    required this.uploadEndpoint,
    this.method = 'POST',
    this.schoolId,
    this.allowMultiple = true,
    this.maxFiles = 10,
  });

  @override
  State<EnhancedFileUploadModule> createState() => _EnhancedFileUploadModuleState();
}

class _EnhancedFileUploadModuleState extends State<EnhancedFileUploadModule> {
  late FileUploadBloc _fileUploadBloc;
  List<String> _completedUrls = [];

  @override
  void initState() {
    super.initState();
    _fileUploadBloc = GetIt.instance<FileUploadBloc>()
      ..add(FileUploadEvent.initial(widget.uploadEndpoint, widget.method, widget.schoolId));
    
    if (widget.currentFileUrls != null) {
      _completedUrls = List.from(widget.currentFileUrls!);
    }
  }

  @override
  void dispose() {
    _fileUploadBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _fileUploadBloc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 16),
          
          // Upload Area
          _buildUploadArea(),
          
          const SizedBox(height: 16),
          
          // File List with Progress
          BlocListener<FileUploadBloc, FileUploadState>(
            listener: (context, state) {
              // Handle completed uploads
              for (final file in state.files) {
                if (file.status == UploadStatus.completed && 
                    !_completedUrls.contains(file.fileName)) {
                  _completedUrls.add(file.fileName);
                  widget.onFilesUploaded(_completedUrls);
                }
              }
            },
            child: BlocBuilder<FileUploadBloc, FileUploadState>(
              builder: (context, state) {
                final allFiles = [..._getCompletedFiles(), ...state.files];
                
                if (allFiles.isEmpty) {
                  return const SizedBox.shrink();
                }
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Files',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...allFiles.map((file) => _buildFileItem(file)).toList(),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadArea() {
    return BlocBuilder<FileUploadBloc, FileUploadState>(
      builder: (context, state) {
        final isUploading = state.isUploading;
        final canAddMore = _completedUrls.length + state.files.length < widget.maxFiles;
        
        return _DragDropUploadArea(
          onFilesSelected: canAddMore ? _handleFilesSelected : null,
          allowedExtensions: widget.allowedExtensions,
          maxFileSizeInMB: widget.maxFileSizeInMB,
          allowMultiple: widget.allowMultiple,
          isUploading: isUploading,
          remainingSlots: widget.maxFiles - (_completedUrls.length + state.files.length),
        );
      },
    );
  }

  Widget _buildFileItem(UploadFile file) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // File thumbnail/icon
            _buildFileThumbnail(file.fileName),
            const SizedBox(width: 16),
            
            // File info and progress
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          file.fileName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _buildStatusIcon(file.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    file.fileSize,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Progress bar
                  if (file.status == UploadStatus.uploading || file.status == UploadStatus.idle)
                    _buildProgressBar(file),
                  
                  // Error message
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
            
            // Remove button
            if (file.status != UploadStatus.uploading)
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => _removeFile(file.fileName),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileThumbnail(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    
    if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension)) {
      return _buildImageThumbnail(fileName);
    } else {
      return _buildFileIcon(extension);
    }
  }

  Widget _buildImageThumbnail(String fileName) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: _completedUrls.contains(fileName)
            ? Image.network(
                fileName, // Assuming fileName is URL for completed files
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildFileIcon('img'),
              )
            : const Icon(Icons.image, color: Colors.grey),
      ),
    );
  }

  Widget _buildFileIcon(String extension) {
    Color bgColor;
    IconData icon;
    String label;

    switch (extension) {
      case 'pdf':
        bgColor = Colors.red.shade100;
        icon = Icons.picture_as_pdf;
        label = 'PDF';
        break;
      case 'doc':
      case 'docx':
        bgColor = Colors.blue.shade100;
        icon = Icons.description;
        label = 'DOC';
        break;
      case 'xls':
      case 'xlsx':
        bgColor = Colors.green.shade100;
        icon = Icons.table_chart;
        label = 'XLS';
        break;
      case 'ppt':
      case 'pptx':
        bgColor = Colors.orange.shade100;
        icon = Icons.slideshow;
        label = 'PPT';
        break;
      case 'zip':
      case 'rar':
        bgColor = Colors.purple.shade100;
        icon = Icons.archive;
        label = 'ZIP';
        break;
      default:
        bgColor = Colors.grey.shade100;
        icon = Icons.insert_drive_file;
        label = extension.toUpperCase();
    }

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: bgColor.withOpacity(0.7)),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: bgColor.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIcon(UploadStatus status) {
    switch (status) {
      case UploadStatus.completed:
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 12),
        );
      case UploadStatus.error:
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.close, color: Colors.white, size: 12),
        );
      case UploadStatus.uploading:
        return const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case UploadStatus.idle:
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.hourglass_empty, color: Colors.grey, size: 12),
        );
    }
  }

  Widget _buildProgressBar(UploadFile file) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 6,
              width: MediaQuery.of(context).size.width * (file.progress / 100),
              decoration: BoxDecoration(
                color: file.status == UploadStatus.error ? Colors.red : Colors.green,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              file.status == UploadStatus.uploading ? 'Uploading...' : 'Pending',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              '${file.progress}%',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<UploadFile> _getCompletedFiles() {
    return _completedUrls.map((url) => UploadFile(
      fileName: url,
      fileSize: '',
      progress: 100,
      status: UploadStatus.completed,
    )).toList();
  }

  void _handleFilesSelected(List<XFile> files) {
    for (final file in files) {
      if (_validateFile(file)) {
        _fileUploadBloc.add(FileUploadEvent.addFile(file));
      }
    }
  }

  bool _validateFile(XFile file) {
    final extension = file.path.split('.').last.toLowerCase();
    if (!widget.allowedExtensions.contains(extension)) {
      _showError('File type not allowed: .$extension');
      return false;
    }
    return true;
  }

  void _removeFile(String fileName) {
    if (_completedUrls.contains(fileName)) {
      setState(() {
        _completedUrls.remove(fileName);
      });
      widget.onFilesUploaded(_completedUrls);
    } else {
      _fileUploadBloc.add(FileUploadEvent.removeFile(fileName));
    }
  }

  void _showError(String message) {
    if (mounted) {
      errorToast(context, errorTitle: 'Upload Error', errorDescription: message);
    }
  }
}

class _DragDropUploadArea extends StatelessWidget {
  final Function(List<XFile>)? onFilesSelected;
  final List<String> allowedExtensions;
  final int maxFileSizeInMB;
  final bool allowMultiple;
  final bool isUploading;
  final int remainingSlots;

  DropzoneViewController? controller;

  _DragDropUploadArea({
    required this.onFilesSelected,
    required this.allowedExtensions,
    required this.maxFileSizeInMB,
    required this.allowMultiple,
    required this.isUploading,
    required this.remainingSlots,
  });

  @override
  Widget build(BuildContext context) {
    final canUpload = onFilesSelected != null && remainingSlots > 0;

    return SizedBox(
      height: 200,
      child: Stack(
        children: [
          // Web drag & drop
          if (kIsWeb && canUpload) ...[
            DropzoneView(
              operation: DragOperation.copy,
              cursor: CursorType.grab,
              onCreated: (DropzoneViewController ctrl) => controller = ctrl,
              onError: (String? ev) => errorToast(context,
                  errorTitle: "Upload failed", errorDescription: 'Error: $ev'),
              onDropFile: (DropzoneFileInterface file) async {
                final String filePath = await controller?.createFileUrl(file) ?? "";
                final XFile xFile = XFile(filePath, name: file.name, length: file.size);
                onFilesSelected?.call([xFile]);
              },
            ),
          ],
          
          // Upload area UI
          DottedBorder(
            borderType: BorderType.RRect,
            radius: const Radius.circular(12),
            color: canUpload ? Colors.blue.shade300 : Colors.grey.shade300,
            dashPattern: const [8, 4],
            strokeWidth: 2,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: canUpload 
                    ? Colors.blue.withOpacity(0.05) 
                    : Colors.grey.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isUploading)
                    const CircularProgressIndicator()
                  else
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: canUpload 
                            ? Colors.blue.withOpacity(0.1) 
                            : Colors.grey.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Icon(
                        Icons.cloud_upload_outlined,
                        size: 40,
                        color: canUpload ? Colors.blue : Colors.grey,
                      ),
                    ),
                  const SizedBox(height: 16),
                  
                  Text(
                    canUpload 
                        ? 'Drag and drop files here' 
                        : remainingSlots == 0 
                            ? 'Maximum files reached' 
                            : 'Upload disabled',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: canUpload ? Colors.grey.shade700 : Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  if (canUpload) ...[
                    const Text('or'),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => _pickFiles(context),
                      icon: const Icon(Icons.folder_open),
                      label: Text(allowMultiple ? 'Choose Files' : 'Choose File'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        side: const BorderSide(color: Colors.blue),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  Text(
                    'Allowed: ${allowedExtensions.join(', ')} • Max: ${maxFileSizeInMB}MB',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                  
                  if (remainingSlots > 0 && remainingSlots < 10)
                    Text(
                      '$remainingSlots more files allowed',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFiles(BuildContext context) async {
    try {
      final typeGroup = XTypeGroup(
        label: 'Allowed files',
        extensions: allowedExtensions,
      );

      if (allowMultiple) {
        final List<XFile> files = await openFiles(acceptedTypeGroups: [typeGroup]);
        if (files.isNotEmpty) {
          onFilesSelected?.call(files.take(remainingSlots).toList());
        }
      } else {
        final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);
        if (file != null) {
          onFilesSelected?.call([file]);
        }
      }
    } catch (e) {
      if (context.mounted) {
        errorToast(context,
            errorTitle: "Upload failed",
            errorDescription: 'Error picking files: ${e.toString()}');
      }
    }
  }
}