// import 'dart:async';
// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart';
// import 'package:injectable/injectable.dart';
//
// /// A cross-platform data source for file uploads
// @Injectable()
// class FileUploadDataSource {
//   final Dio _dio;
//   final String _baseUrl;
//
//   FileUploadDataSource(this._dio, this._baseUrl);
//
//   /// Uploads a file and reports progress
//   /// Works on all platforms (mobile, desktop, web)
//   Future<String> uploadFile(
//       dynamic file,
//       void Function(double progress) onProgress,
//       ) async {
//     if (kIsWeb) {
//       // Web implementation
//       return _uploadFileWeb(file, onProgress);
//     } else {
//       // Mobile/Desktop implementation using compute
//       return compute(_uploadFileCompute, _UploadParams(
//         filePath: (file as dynamic).path,
//         baseUrl: _baseUrl,
//         onProgress: onProgress,
//       ));
//     }
//   }
//
//   /// Web implementation of file upload
//   Future<String> _uploadFileWeb(
//       dynamic file,
//       void Function(double progress) onProgress,
//       ) async {
//     final formData = FormData.fromMap({
//       'file': MultipartFile.fromBytes(
//         await file.readAsBytes(),
//         filename: file.name,
//       ),
//     });
//
//     final response = await _dio.post(
//       '$_baseUrl/upload',
//       data: formData,
//       onSendProgress: (int sent, int total) {
//         if (total != 0) {
//           final progress = sent / total;
//           onProgress(progress);
//         }
//       },
//     );
//
//     return response.data['url'] as String;
//   }
//
//   /// Implementation for mobile/desktop using compute
//   static Future<String> _uploadFileCompute(_UploadParams params) async {
//     final dio = Dio();
//     final controller = StreamController<double>();
//
//     // Set up the listener for progress updates
//     // This is a workaround since we can't directly pass callbacks to compute
//     controller.stream.listen(params.onProgress);
//
//     try {
//       final formData = FormData.fromMap({
//         'file': await MultipartFile.fromFile(params.filePath),
//       });
//
//       final response = await dio.post(
//         '${params.baseUrl}/upload',
//         data: formData,
//         onSendProgress: (int sent, int total) {
//           if (total != 0) {
//             final progress = sent / total;
//             controller.add(progress);
//           }
//         },
//       );
//
//       await controller.close();
//       return response.data['url'] as String;
//     } catch (e) {
//       await controller.close();
//       throw e;
//     }
//   }
// }
//
// /// Helper class for passing parameters to compute
// class _UploadParams {
//   final String filePath;
//   final String baseUrl;
//   final void Function(double progress) onProgress;
//
//   _UploadParams({
//     required this.filePath,
//     required this.baseUrl,
//     required this.onProgress,
//   });
// }
