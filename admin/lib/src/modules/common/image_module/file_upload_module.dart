// File upload module
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';


class FileUploadModule extends StatefulWidget {
  final Function(String) onFileUploaded;
  final String? currentImageUrl;
  final String title;
  final List<String> allowedExtensions;
  final int maxFileSizeInMB;
  final String uploadEndpoint;
 // final ApiService apiService;

  const FileUploadModule({
    super.key,
    required this.onFileUploaded,
    this.currentImageUrl,
    required this.title,
    this.allowedExtensions = const ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
    this.maxFileSizeInMB = 5,
    required this.uploadEndpoint,
    //required this.apiService,
  });

  @override
  State<FileUploadModule> createState() => _FileUploadModuleState();
}

class _FileUploadModuleState extends State<FileUploadModule> {
  bool isUploading = false;
  String? error;
  List<String> uploadedFiles = [];

  @override
  void initState() {
    super.initState();
    if (widget.currentImageUrl != null) {
      uploadedFiles.add(widget.currentImageUrl!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              DottedBorderContainer(
                child: InkWell(
                  onTap: isUploading ? null : () => _pickFile(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isUploading)
                          const CircularProgressIndicator()
                        else
                          const Icon(Icons.cloud_upload_outlined, size: 40, color: Colors.grey),
                        const SizedBox(height: 8),
                        Text(
                          'Drag and Drop files here or',
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                        TextButton(
                          onPressed: isUploading ? null : () => _pickFile(),
                          child: const Text('choose file'),
                        ),
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        Text(
                          'Allowed extensions: ${widget.allowedExtensions.join(', ')}',
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                        ),
                        Text(
                          'Max size: ${widget.maxFileSizeInMB} MB',
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (uploadedFiles.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: uploadedFiles.map((url) {
                      final isImage = url.toLowerCase().endsWith('.jpg') ||
                          url.toLowerCase().endsWith('.jpeg') ||
                          url.toLowerCase().endsWith('.png');

                      return Stack(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: isImage
                                ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                url,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Center(
                                    child: Icon(Icons.error_outline, color: Colors.red.shade300),
                                  );
                                },
                              ),
                            )
                                : Center(
                              child: Icon(
                                url.toLowerCase().endsWith('.pdf')
                                    ? Icons.picture_as_pdf
                                    : Icons.insert_drive_file,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  uploadedFiles.remove(url);
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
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
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickFile() async {
    try {
      setState(() {
        error = null;
        isUploading = true;
      });

      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        final file = File(pickedFile.path);
        final extension = pickedFile.path.split('.').last.toLowerCase();

        // Validate file extension
        if (!widget.allowedExtensions.contains(extension)) {
          setState(() {
            error = 'File type not allowed. Please select one of these types: ${widget.allowedExtensions.join(', ')}';
            isUploading = false;
          });
          return;
        }

        // Validate file size
        final fileSizeInBytes = await file.length();
        final fileSizeInMB = fileSizeInBytes / (1024 * 1024);

        if (fileSizeInMB > widget.maxFileSizeInMB) {
          setState(() {
            error = 'File too large. Maximum allowed size is ${widget.maxFileSizeInMB} MB';
            isUploading = false;
          });
          return;
        }

        // Upload file
        // final fileUrl = await widget.apiService.uploadFile(
        //   widget.uploadEndpoint,
        //   file,
        //   fields: {'type': 'vehicle_document'},
        // );

        setState(() {
         // uploadedFiles.add(fileUrl);
          isUploading = false;
        });

       // widget.onFileUploaded(fileUrl);
      } else {
        setState(() {
          isUploading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Failed to upload file: ${e.toString()}';
        isUploading = false;
      });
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
