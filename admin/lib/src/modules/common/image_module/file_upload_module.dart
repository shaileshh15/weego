// File upload module
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_selector/file_selector.dart';
import 'package:get_it/get_it.dart';
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:dotted_border/dotted_border.dart';
import '../file_upload/file_upload_bloc.dart';


class FileUploadModule extends StatefulWidget {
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

  const FileUploadModule({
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
    this.maxFiles = 5,
  });

  @override
  State<FileUploadModule> createState() => _FileUploadModuleState();
}

class _FileUploadModuleState extends State<FileUploadModule> with LogMixin {
  late FileUploadBloc _fileUploadBloc;
  List<String> _completedUrls = [];
  DropzoneViewController? _dropzoneController;
  bool _isDragOver = false;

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
          
          // Upload Area with Drag & Drop
          _buildUploadArea(),
          
          const SizedBox(height: 16),
          
          // File List with Progress Indicators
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
                
                return _buildFileGrid(allFiles);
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
                  // onDropMultiple: (List<DropzoneFileInterface>? files) async {
                  //   setState(() {
                  //     _isDragOver = false;
                  //   });
                  //
                  //   if (files != null && files.isNotEmpty) {
                  //     await _handleDroppedFiles(files);
                  //   }
                  // },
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
              _buildUploadAreaUI(canAddMore, isUploading, state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUploadAreaUI(bool canAddMore, bool isUploading, FileUploadState state) {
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
                        ? '🎯 Drop ${widget.allowMultiple ? 'files' : 'file'} here to upload'
                        : canAddMore 
                            ? '📁 Drag and drop ${widget.allowMultiple ? 'files' : 'file'} here'
                            : '🚫 Maximum files reached (${widget.maxFiles})',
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
                    label: Text(widget.allowMultiple ? 'Browse Files' : 'Browse File'),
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
                    'Allowed: ${widget.allowedExtensions.join(', ')}',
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
                  
                  if (canAddMore && _completedUrls.length + state.files.length > 0) ...[
                    Text(
                      '${widget.maxFiles - (_completedUrls.length + state.files.length)} more files allowed',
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
                  child: isImage 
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
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        bgColor = Colors.green.shade100;
        icon = Icons.image;
        break;
      default:
        bgColor = Colors.grey.shade100;
        icon = Icons.insert_drive_file;
    }

    return Container(
      color: bgColor,
      child: Center(
        child: Icon(icon, color: bgColor, size: 32),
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

  /// Handle dropped files from drag & drop operation
  Future<void> _handleDroppedFiles(List<DropzoneFileInterface> droppedFiles) async {
    try {
      final remainingSlots = widget.maxFiles - (_completedUrls.length + _fileUploadBloc.state.files.length);
      
      if (remainingSlots <= 0) {
        _showError('Maximum number of files (${widget.maxFiles}) already reached');
        return;
      }
      
      int processedCount = 0;
      int validFileCount = 0;
      
      for (final droppedFile in droppedFiles) {
        if (processedCount >= remainingSlots) break;
        
        // Validate file extension
        final fileName = droppedFile.name;
        final extension = fileName.split('.').last.toLowerCase();
        
        if (!widget.allowedExtensions.contains(extension)) {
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
            
            // Add to upload queue
            _fileUploadBloc.add(FileUploadEvent.addFile(xFile));
            validFileCount++;
            processedCount++;
          }
        } catch (e) {
          logE('Error processing dropped file "$fileName": $e');
          _showError('Error processing file "$fileName": ${e.toString()}');
        }
      }
      
      // Show success message for processed files
      if (validFileCount > 0) {
        successToast(
          context,
          title: 'Files Added',
          description: validFileCount == 1 
              ? '1 file added to upload queue'
              : '$validFileCount files added to upload queue',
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
      final remainingSlots = widget.maxFiles - (_completedUrls.length + _fileUploadBloc.state.files.length);
      
      if (remainingSlots <= 0) {
        _showError('Maximum number of files (${widget.maxFiles}) already reached');
        return;
      }
      
      int validFileCount = 0;
      final filesToProcess = droppedFiles.take(remainingSlots).toList();
      
      for (final file in filesToProcess) {
        if (_validateFile(file)) {
          _fileUploadBloc.add(FileUploadEvent.addFile(file));
          validFileCount++;
        }
      }
      
      // Show success message for processed files
      if (validFileCount > 0) {
        successToast(
          context,
          title: 'Files Added',
          description: validFileCount == 1 
              ? '1 file added to upload queue'
              : '$validFileCount files added to upload queue',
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
        extensions: widget.allowedExtensions,
      );

      if (widget.allowMultiple) {
        final List<XFile> files = await openFiles(acceptedTypeGroups: [typeGroup]);
        final remainingSlots = widget.maxFiles - (_completedUrls.length + _fileUploadBloc.state.files.length);
        
        final filesToProcess = files.take(remainingSlots).toList();
        
        for (final file in filesToProcess) {
          if (_validateFile(file)) {
            _fileUploadBloc.add(FileUploadEvent.addFile(file));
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
          _fileUploadBloc.add(FileUploadEvent.addFile(file));
        }
      }
    } catch (e) {
      if (mounted) {
        errorToast(context,
            errorTitle: "Upload Error",
            errorDescription: 'Error picking files: ${e.toString()}');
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



//
// class FileUploadModule extends StatelessWidget {
//   final Function(String) onFileUploaded;
//   final String? currentImageUrl;
//   final String title;
//   final bool isUploading;
//
//   const FileUploadModule({
//     super.key,
//     required this.onFileUploaded,
//     this.currentImageUrl,
//     required this.title,
//     this.isUploading = false,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: const TextStyle(
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//           ),
//         ),
//         const SizedBox(height: 8),
//         Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(color: Colors.grey.shade300),
//           ),
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               DottedBorderContainer(
//                 child: InkWell(
//                   onTap: isUploading ? null : () => _pickFile(context),
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 20),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         if (isUploading)
//                           const CircularProgressIndicator()
//                         else
//                           const Icon(Icons.cloud_upload_outlined,
//                               size: 40, color: Colors.grey),
//                         const SizedBox(height: 8),
//                         Text(
//                           'Drag and Drop files here or',
//                           style: TextStyle(color: Colors.grey.shade700),
//                         ),
//                         TextButton(
//                           onPressed:
//                               isUploading ? null : () => _pickFile(context),
//                           child: const Text('choose file'),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               if (currentImageUrl != null && currentImageUrl!.isNotEmpty)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 16),
//                   child: Row(
//                     children: [
//                       ClipRRect(
//                         borderRadius: BorderRadius.circular(8),
//                         child: Image.network(
//                           currentImageUrl!,
//                           width: 80,
//                           height: 80,
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) {
//                             return Container(
//                               width: 80,
//                               height: 80,
//                               color: Colors.grey.shade200,
//                               child: const Icon(Icons.error_outline),
//                             );
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Future<void> _pickFile(BuildContext context) async {
//     try {
//       final ImagePicker picker = ImagePicker();
//       final XFile? image = await picker.pickImage(source: ImageSource.gallery);
//
//       if (image != null) {
//         // Here you would normally upload the file to your backend
//         // For this example, we'll just pass the local path as a placeholder
//         // In a real app, you'd use a service to upload and get a URL back
//         final imageUrl = await _uploadFile(File(image.path));
//         onFileUploaded(imageUrl);
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error picking image: ${e.toString()}')),
//       );
//     }
//   }
//
//   Future<String> _uploadFile(File file) async {
//     // This would be replaced with your actual file upload logic
//     // For this example, we'll just return a dummy URL
//     await Future.delayed(const Duration(seconds: 2)); // Simulate upload time
//     return 'https://example.com/uploaded_image.jpg';
//   }
// }
//
class DottedBorderContainer extends StatelessWidget {
  final Widget child;

  const DottedBorderContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1,
          style: BorderStyle.solid,
        ),
      ),
      child: child,
    );
  }
}
