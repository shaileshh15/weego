// Enhanced File upload module with two modes: Bulk Upload and Document Upload
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_selector/file_selector.dart';
import 'package:get_it/get_it.dart';
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:dotted_border/dotted_border.dart';
import '../file_upload/file_upload_bloc.dart';
import 'file_upload_mode.dart';

class FileUploadModule extends StatefulWidget {
  // Common callbacks
  final Function(List<String>)? onFilesUploaded; // For bulk upload mode - returns URLs
  final Function(List<XFile>)? onFilesSelected; // For document mode - returns XFile objects
  
  // Common properties
  final String? title;
  final List<String>? allowedExtensions;
  final int maxFileSizeInMB;
  final bool? allowMultiple;
  final int? maxFiles;
  final FileUploadMode mode;
  
  // Bulk upload specific properties
  final String? uploadEndpoint;
  final String? method;
  final int? schoolId;
  final Function()? onSampleDownload;

  const FileUploadModule({
    super.key,
    this.onFilesUploaded,
    this.onFilesSelected,
    this.title,
    this.allowedExtensions,
    this.maxFileSizeInMB = 5,
    this.allowMultiple,
    this.maxFiles,
    this.mode = FileUploadMode.documentUpload,
    // Bulk upload properties
    this.uploadEndpoint,
    this.method = 'POST',
    this.schoolId,
    this.onSampleDownload,
  }) : assert(
         (mode == FileUploadMode.bulkUpload && onFilesUploaded != null && uploadEndpoint != null) ||
         (mode == FileUploadMode.documentUpload && onFilesSelected != null),
         'For bulkUpload mode: onFilesUploaded and uploadEndpoint are required. '
         'For documentUpload mode: onFilesSelected is required.',
       );

  @override
  State<FileUploadModule> createState() => _FileUploadModuleState();
}

class _FileUploadModuleState extends State<FileUploadModule> with LogMixin {
  late FileUploadBloc? _fileUploadBloc;
  List<String> _completedUrls = [];
  List<XFile> _selectedDocuments = [];
  DropzoneViewController? _dropzoneController;
  bool _isDragOver = false;

  // Computed properties based on mode and widget parameters
  String get effectiveTitle => widget.title ?? widget.mode.defaultTitle;
  List<String> get effectiveAllowedExtensions => widget.allowedExtensions ?? widget.mode.defaultAllowedExtensions;
  bool get effectiveAllowMultiple => widget.allowMultiple ?? widget.mode.defaultAllowMultiple;
  int get effectiveMaxFiles => widget.maxFiles ?? widget.mode.defaultMaxFiles;
  bool get showSampleDownload => widget.mode.showSampleDownload && widget.onSampleDownload != null;
  bool get showThumbnails => widget.mode.showThumbnails;

  @override
  void initState() {
    super.initState();
    // Only initialize FileUploadBloc for bulk upload mode
    if (widget.mode == FileUploadMode.bulkUpload) {
      _fileUploadBloc = GetIt.instance<FileUploadBloc>()
        ..add(FileUploadEvent.initial(widget.uploadEndpoint!, widget.method!, widget.schoolId));
    } else {
      _fileUploadBloc = null;
    }
  }

  @override
  void dispose() {
    if (widget.mode == FileUploadMode.bulkUpload && _fileUploadBloc != null) {
      _fileUploadBloc!.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          effectiveTitle,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 16),
        
        // Sample download section for bulk upload mode
        if (showSampleDownload) ...[
          _buildSampleDownloadSection(),
          const SizedBox(height: 16),
        ],
        
        // Upload Area with Drag & Drop
        _buildUploadArea(),
        
        const SizedBox(height: 16),
        
        // File List - different behavior based on mode
        if (widget.mode == FileUploadMode.bulkUpload)
          _buildBulkUploadFileList()
        else
          _buildDocumentFileList(),
      ],
    );

    // Wrap with BlocProvider only for bulk upload mode
    if (widget.mode == FileUploadMode.bulkUpload && _fileUploadBloc != null) {
      return BlocProvider.value(
        value: _fileUploadBloc!,
        child: content,
      );
    } else {
      return content;
    }
  }

  Widget _buildSampleDownloadSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.download, color: Colors.blue.shade600, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Download Sample File',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade800,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'Get a sample file format for bulk import',
                  style: TextStyle(
                    color: Colors.blue.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: widget.onSampleDownload,
            icon: Icon(Icons.file_download, size: 16, color: Colors.blue.shade600),
            label: Text('Download', style: TextStyle(color: Colors.blue.shade600)),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadArea() {
    if (widget.mode == FileUploadMode.bulkUpload) {
      return BlocBuilder<FileUploadBloc, FileUploadState>(
        builder: (context, state) {
          return _buildUploadAreaContent(
            isUploading: state.isUploading,
            canAddMore: _completedUrls.length + state.files.length < effectiveMaxFiles,
          );
        },
      );
    } else {
      // Document mode - no bloc needed
      return _buildUploadAreaContent(
        isUploading: false,
        canAddMore: _selectedDocuments.length < effectiveMaxFiles,
      );
    }
  }

  Widget _buildUploadAreaContent({required bool isUploading, required bool canAddMore}) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 180,
        maxHeight: 220,
      ),
      child: Stack(
        children: [
          // Web drag & drop zone
          if (kIsWeb && canAddMore) ...[ 
            DropzoneView(
              operation: DragOperation.copy,
              cursor: CursorType.grab,
              onCreated: (DropzoneViewController controller) {
                _dropzoneController = controller;
              },
              onLoaded: () {
                logD('Dropzone loaded and ready');
              },
              onError: (String? error) {
                logE('Dropzone error: $error');
                _showError('Drag & drop error: $error');
              },
              onHover: () {
                setState(() {
                  _isDragOver = true;
                });
              },
              onLeave: () {
                setState(() {
                  _isDragOver = false;
                });
              },
              onDropFile: (DropzoneFileInterface file) async {
                setState(() {
                  _isDragOver = false;
                });
                
                await _handleDroppedFiles([file]);
              },
            ),
          ]
          // Desktop drag & drop support
          else if (!kIsWeb && canAddMore) ...[
            DragTarget<List<XFile>>(
              onWillAccept: (data) {
                setState(() {
                  _isDragOver = true;
                });
                return true;
              },
              onLeave: (data) {
                setState(() {
                  _isDragOver = false;
                });
              },
              onAccept: (List<XFile> files) {
                setState(() {
                  _isDragOver = false;
                });
                _handleDesktopDroppedFiles(files);
              },
              builder: (context, candidateData, rejectedData) {
                return Container(width: double.infinity, height: double.infinity);
              },
            ),
          ],
          
          // Upload area UI
          _buildUploadAreaUI(canAddMore, isUploading),
        ],
      ),
    );
  }

  Widget _buildUploadAreaUI(bool canAddMore, bool isUploading) {
    final borderColor = _isDragOver 
        ? Colors.blue.shade500 
        : canAddMore 
            ? Colors.blue.shade300 
            : Colors.grey.shade300;
    
    final backgroundColor = _isDragOver 
        ? Colors.blue.withOpacity(0.1)
        : canAddMore 
            ? Colors.blue.withOpacity(0.05)
            : Colors.grey.withOpacity(0.05);

    return DottedBorder(
      borderType: BorderType.RRect,
      radius: const Radius.circular(12),
      color: borderColor,
      dashPattern: _isDragOver ? [12, 6] : [8, 4],
      strokeWidth: _isDragOver ? 3 : 2,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: canAddMore && !isUploading ? _pickFiles : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Upload icon with animation
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    transform: Matrix4.identity()..scale(_isDragOver ? 1.1 : 1.0),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _isDragOver
                            ? Colors.blue.withOpacity(0.2)
                            : canAddMore
                                ? Colors.blue.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: isUploading
                          ? const SizedBox(
                              width: 32,
                              height: 32,
                              child: CircularProgressIndicator(strokeWidth: 3),
                            )
                          : Icon(
                              _isDragOver
                                  ? Icons.file_download_outlined
                                  : Icons.cloud_upload_outlined,
                              size: 32,
                              color: _isDragOver
                                  ? Colors.blue.shade600
                                  : canAddMore
                                      ? Colors.blue.shade500
                                      : Colors.grey,
                            ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Main text
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    color: _isDragOver 
                        ? Colors.blue.shade700
                        : canAddMore 
                            ? Colors.grey.shade700 
                            : Colors.grey.shade500,
                    fontSize: _isDragOver ? 16 : 14,
                    fontWeight: _isDragOver ? FontWeight.w600 : FontWeight.w500,
                  ),
                  child: Text(
                    _isDragOver 
                        ? widget.mode.dragDropText.replaceAll('📁 ', '🎯 Drop ')
                        : canAddMore 
                            ? widget.mode.dragDropText
                            : '🚫 Maximum files reached ($effectiveMaxFiles)',
                    textAlign: TextAlign.center,
                  ),
                ),
                
                const SizedBox(height: 6),
                
                // Secondary actions
                if (canAddMore && !_isDragOver) ...[
                  const Text(
                    'or',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  OutlinedButton.icon(
                    onPressed: isUploading ? null : _pickFiles,
                    icon: const Icon(Icons.folder_open, size: 16),
                    label: Text(widget.mode.browseButtonText),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      side: BorderSide(
                        color: canAddMore ? Colors.blue.shade400 : Colors.grey.shade400,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                ],
                
                // File constraints info
                if (!_isDragOver) ...[
                  Text(
                    'Allowed: ${effectiveAllowedExtensions.join(', ')}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    'Max size: ${widget.maxFileSizeInMB}MB per file',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  if (canAddMore) ...[
                    Text(
                      '${effectiveMaxFiles - _getFileCount()} more files allowed',
                      style: TextStyle(
                        color: Colors.blue.shade600,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBulkUploadFileList() {
    return BlocListener<FileUploadBloc, FileUploadState>(
      listener: (context, state) {
        // Handle completed uploads
        for (final file in state.files) {
          if (file.status == UploadStatus.completed && 
              !_completedUrls.contains(file.fileName)) {
            _completedUrls.add(file.fileName);
            widget.onFilesUploaded?.call(_completedUrls);
          }
        }
      },
      child: BlocBuilder<FileUploadBloc, FileUploadState>(
        builder: (context, state) {
          final allFiles = [..._getCompletedFiles(), ...state.files];
          
          if (allFiles.isEmpty) {
            return const SizedBox.shrink();
          }
          
          return _buildFileGrid(allFiles);
        },
      ),
    );
  }

  Widget _buildDocumentFileList() {
    // For document mode, just show selected files without uploading
    if (_selectedDocuments.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Selected Documents',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _selectedDocuments.map((file) => _buildDocumentFileItem(file)).toList(),
        ),
      ],
    );
  }

  Widget _buildFileGrid(List<UploadFile> files) {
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
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: files.map((file) => _buildFileItem(file)).toList(),
        ),
      ],
    );
  }

  Widget _buildFileItem(UploadFile file) {
    final isImage = _isImageFile(file.fileName);
    
    return Container(
      width: 120,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail/Icon
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: showThumbnails && isImage 
                      ? _buildImageThumbnail(file.fileName)
                      : _buildFileIcon(file.fileName),
                ),
              ),
              
              // Status indicator
              Positioned(
                top: 8,
                right: 8,
                child: _buildStatusIcon(file.status),
              ),
              
              // Remove button
              if (file.status != UploadStatus.uploading)
                Positioned(
                  top: 8,
                  left: 8,
                  child: InkWell(
                    onTap: () => _removeFile(file.fileName),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          
          // File info
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.fileName.length > 15 
                      ? '${file.fileName.substring(0, 12)}...'
                      : file.fileName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (file.fileSize.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    file.fileSize,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
                
                // Progress bar
                if (file.status == UploadStatus.uploading || file.status == UploadStatus.idle) ...[
                  const SizedBox(height: 8),
                  _buildProgressBar(file),
                ],
                
                // Error message
                if (file.errorMessage != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    file.errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 10,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentFileItem(XFile file) {
    final isImage = _isImageFile(file.name);
    
    return Container(
      width: 120,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail/Icon
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: showThumbnails && isImage 
                      ? _buildFilePreview(file)
                      : _buildFileIcon(file.name),
                ),
              ),
              
              // Remove button
              Positioned(
                top: 8,
                right: 8,
                child: InkWell(
                  onTap: () => _removeDocument(file),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          // File info
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name.length > 15 
                      ? '${file.name.substring(0, 12)}...'
                      : file.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                FutureBuilder<int>(
                  future: file.length(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      final sizeInMB = snapshot.data! / (1024 * 1024);
                      return Text(
                        '${sizeInMB.toStringAsFixed(1)} MB',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageThumbnail(String fileName) {
    if (_completedUrls.contains(fileName)) {
      return Image.network(
        fileName, // Assuming fileName is URL for completed files
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildFileIcon(fileName),
      );
    } else {
      return Container(
        color: Colors.grey.shade100,
        child: const Icon(Icons.image, color: Colors.grey, size: 32),
      );
    }
  }

  Widget _buildFilePreview(XFile file) {
    if (kIsWeb) {
      return FutureBuilder<Uint8List>(
        future: file.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return Image.memory(
              snapshot.data!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildFileIcon(file.name),
            );
          }
          return Container(
            color: Colors.grey.shade100,
            child: const Icon(Icons.image, color: Colors.grey, size: 32),
          );
        },
      );
    } else {
      return Image.file(
        File(file.path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildFileIcon(file.name),
      );
    }
  }

  Widget _buildFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    Color bgColor;
    IconData icon;

    switch (extension) {
      case 'pdf':
        bgColor = Colors.red.shade100;
        icon = Icons.picture_as_pdf;
        break;
      case 'doc':
      case 'docx':
        bgColor = Colors.blue.shade100;
        icon = Icons.description;
        break;
      case 'csv':
      case 'xlsx':
      case 'xls':
        bgColor = Colors.green.shade100;
        icon = Icons.table_chart;
        break;
      case 'vcf':
        bgColor = Colors.orange.shade100;
        icon = Icons.contact_page;
        break;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        bgColor = Colors.purple.shade100;
        icon = Icons.image;
        break;
      default:
        bgColor = Colors.grey.shade100;
        icon = Icons.insert_drive_file;
    }

    return Container(
      color: bgColor,
      child: Center(
        child: Icon(icon, color: bgColor.withOpacity(0.7), size: 32),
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
          child: const Icon(Icons.error, color: Colors.white, size: 12),
        );
      case UploadStatus.uploading:
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade300,
                blurRadius: 2,
              ),
            ],
          ),
          child: const SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(strokeWidth: 1.5),
          ),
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
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4,
              width: 96 * (file.progress / 100), // Adjust for container width
              decoration: BoxDecoration(
                color: file.status == UploadStatus.error ? Colors.red : Colors.green,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${file.progress}%',
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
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

  bool _isImageFile(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension);
  }

  int _getFileCount() {
    if (widget.mode == FileUploadMode.bulkUpload) {
      return _completedUrls.length + (_fileUploadBloc?.state.files.length ?? 0);
    } else {
      return _selectedDocuments.length;
    }
  }

  /// Handle dropped files from drag & drop operation
  Future<void> _handleDroppedFiles(List<DropzoneFileInterface> droppedFiles) async {
    try {
      final remainingSlots = effectiveMaxFiles - _getFileCount();
      
      if (remainingSlots <= 0) {
        _showError('Maximum number of files ($effectiveMaxFiles) already reached');
        return;
      }
      
      int processedCount = 0;
      int validFileCount = 0;
      List<XFile> validFiles = [];
      
      for (final droppedFile in droppedFiles) {
        if (processedCount >= remainingSlots) break;
        
        // Validate file extension
        final fileName = droppedFile.name;
        final extension = fileName.split('.').last.toLowerCase();
        
        if (!effectiveAllowedExtensions.contains(extension)) {
          _showError('File "$fileName" has unsupported extension: .$extension');
          continue;
        }
        
        // Validate file size
        final fileSizeInBytes = droppedFile.size;
        final fileSizeInMB = fileSizeInBytes / (1024 * 1024);
        
        if (fileSizeInMB > widget.maxFileSizeInMB) {
          _showError('File "$fileName" is too large (${fileSizeInMB.toStringAsFixed(1)}MB). Max: ${widget.maxFileSizeInMB}MB');
          continue;
        }
        
        try {
          // Create file URL for the dropped file
          final fileUrl = await _dropzoneController?.createFileUrl(droppedFile);
          
          if (fileUrl != null) {
            // Create XFile from dropped file
            final xFile = XFile(
              fileUrl,
              name: fileName,
              length: fileSizeInBytes,
            );
            
            validFiles.add(xFile);
            validFileCount++;
            processedCount++;
          }
        } catch (e) {
          logE('Error processing dropped file "$fileName": $e');
          _showError('Error processing file "$fileName": ${e.toString()}');
        }
      }
      
      // Handle files based on mode
      if (validFiles.isNotEmpty) {
        if (widget.mode == FileUploadMode.bulkUpload) {
          // Add to upload queue for bulk upload
          for (final file in validFiles) {
            _fileUploadBloc?.add(FileUploadEvent.addFile(file));
          }
        } else {
          // Add to selected documents for document mode
          setState(() {
            _selectedDocuments.addAll(validFiles);
          });
          widget.onFilesSelected?.call(_selectedDocuments);
        }
        
        successToast(
          context,
          title: 'Files Added',
          description: validFileCount == 1 
              ? '1 file added'
              : '$validFileCount files added',
        );
      }
      
      // Show warning if some files were skipped due to limit
      if (droppedFiles.length > remainingSlots) {
        infoToast(
          context,
          title: 'File Limit Reached',
          description: 'Only $remainingSlots of ${droppedFiles.length} files were added due to the maximum file limit.',
        );
      }
      
    } catch (e) {
      logE('Error handling dropped files: $e');
      _showError('Error processing dropped files: ${e.toString()}');
    }
  }

  /// Handle dropped files from desktop drag & drop operation
  void _handleDesktopDroppedFiles(List<XFile> droppedFiles) {
    try {
      final remainingSlots = effectiveMaxFiles - _getFileCount();
      
      if (remainingSlots <= 0) {
        _showError('Maximum number of files ($effectiveMaxFiles) already reached');
        return;
      }
      
      int validFileCount = 0;
      final filesToProcess = droppedFiles.take(remainingSlots).toList();
      List<XFile> validFiles = [];
      
      for (final file in filesToProcess) {
        if (_validateFile(file)) {
          validFiles.add(file);
          validFileCount++;
        }
      }
      
      // Handle files based on mode
      if (validFiles.isNotEmpty) {
        if (widget.mode == FileUploadMode.bulkUpload) {
          // Add to upload queue for bulk upload
          for (final file in validFiles) {
            _fileUploadBloc?.add(FileUploadEvent.addFile(file));
          }
        } else {
          // Add to selected documents for document mode
          setState(() {
            _selectedDocuments.addAll(validFiles);
          });
          widget.onFilesSelected?.call(_selectedDocuments);
        }
        
        successToast(
          context,
          title: 'Files Added',
          description: validFileCount == 1 
              ? '1 file added'
              : '$validFileCount files added',
        );
      }
      
      // Show warning if some files were skipped due to limit
      if (droppedFiles.length > remainingSlots) {
        infoToast(
          context,
          title: 'File Limit Reached',
          description: 'Only $remainingSlots of ${droppedFiles.length} files were added due to the maximum file limit.',
        );
      }
      
    } catch (e) {
      logE('Error handling desktop dropped files: $e');
      _showError('Error processing dropped files: ${e.toString()}');
    }
  }

  Future<void> _pickFiles() async {
    try {
      final typeGroup = XTypeGroup(
        label: 'Allowed files',
        extensions: effectiveAllowedExtensions,
      );

      if (effectiveAllowMultiple) {
        final List<XFile> files = await openFiles(acceptedTypeGroups: [typeGroup]);
        final remainingSlots = effectiveMaxFiles - _getFileCount();
        
        final filesToProcess = files.take(remainingSlots).toList();
        List<XFile> validFiles = [];
        
        for (final file in filesToProcess) {
          if (_validateFile(file)) {
            validFiles.add(file);
          }
        }
        
        // Handle files based on mode
        if (validFiles.isNotEmpty) {
          if (widget.mode == FileUploadMode.bulkUpload) {
            // Add to upload queue for bulk upload
            for (final file in validFiles) {
              _fileUploadBloc?.add(FileUploadEvent.addFile(file));
            }
          } else {
            // Add to selected documents for document mode
            setState(() {
              _selectedDocuments.addAll(validFiles);
            });
            widget.onFilesSelected?.call(_selectedDocuments);
          }
        }
        
        // Show warning if some files were skipped due to limit
        if (files.length > remainingSlots) {
          infoToast(
            context,
            title: 'File Limit Reached',
            description: 'Only $remainingSlots of ${files.length} files were added due to the maximum file limit.',
          );
        }
      } else {
        final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);
        if (file != null && _validateFile(file)) {
          if (widget.mode == FileUploadMode.bulkUpload) {
            _fileUploadBloc?.add(FileUploadEvent.addFile(file));
          } else {
            setState(() {
              _selectedDocuments.add(file);
            });
            widget.onFilesSelected?.call(_selectedDocuments);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        logE('Error picking files: $e');
        errorToast(context,
            errorTitle: "Upload Error",
            errorDescription: 'Error picking files: ${e.toString()}');
      }
    }
  }

  bool _validateFile(XFile file) {
    // Get file extension more reliably by using the name property
    logD("File name: ${file.name}, size: ${file.path} bytes");
    final fileName = file.name;
    final lastDotIndex = fileName.lastIndexOf('.');
    
    if (lastDotIndex == -1) {
      _showError('File has no extension: $fileName');
      return false;
    }
    
    final extension = fileName.substring(lastDotIndex + 1).toLowerCase();
    if (!effectiveAllowedExtensions.contains(extension)) {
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
      widget.onFilesUploaded?.call(_completedUrls);
    } else {
      _fileUploadBloc?.add(FileUploadEvent.removeFile(fileName));
    }
  }

  void _removeDocument(XFile file) {
    setState(() {
      _selectedDocuments.remove(file);
    });
    widget.onFilesSelected?.call(_selectedDocuments);
  }

  void _showError(String message) {
    if (mounted) {
      errorToast(context, errorTitle: 'Upload Error', errorDescription: message);
    }
  }
}