// write and extension for widget open the dialog with the UI of file upload.
import 'package:flutter/material.dart';

import 'file_upload_component.dart';

extension WidgetExt on StatelessWidget {
  void openFileUploadDialog(BuildContext context, String uploadUrl, String method, int schoolId) {
    showDialog(
      context: context,
      builder: (context) {
        // Get screen dimensions to create responsive sizing
        final screenSize = MediaQuery.of(context).size;
        final dialogWidth = screenSize.width * 0.7; // 70% of screen width
        final dialogHeight = screenSize.height * 0.6; // 60% of screen height

        return AlertDialog(
          title: const Text('File Upload'),
          content: SizedBox(
            width: dialogWidth,
            height: dialogHeight,
            child: FileUploadComponent(
              uploadUrl: uploadUrl,
              method: method,
              schoolId: schoolId,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
