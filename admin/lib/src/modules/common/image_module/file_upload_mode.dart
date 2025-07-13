/// Enum defining the different modes for file upload functionality
enum FileUploadMode {
  /// Bulk upload mode for importing data files (CSV, Excel, etc.)
  /// - Typically used for bulk importing students, drivers, etc.
  /// - Focuses on data processing files
  /// - Usually single file upload with validation
  /// - May include sample file downloads
  bulkUpload,

  /// Document upload mode for attaching documents to entities
  /// - Used for vehicle documents, student certificates, etc.
  /// - Focuses on document storage and attachment
  /// - Supports multiple file uploads
  /// - Includes image previews and file management
  documentUpload,
}

extension FileUploadModeExtension on FileUploadMode {
  /// Returns the default title for the upload mode
  String get defaultTitle {
    switch (this) {
      case FileUploadMode.bulkUpload:
        return 'Bulk Import';
      case FileUploadMode.documentUpload:
        return 'Upload Documents';
    }
  }

  /// Returns the default allowed extensions for the upload mode
  List<String> get defaultAllowedExtensions {
    switch (this) {
      case FileUploadMode.bulkUpload:
        return ['csv', 'xlsx', 'xls', 'vcf'];
      case FileUploadMode.documentUpload:
        return ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'];
    }
  }

  /// Returns whether multiple files are allowed by default
  bool get defaultAllowMultiple {
    switch (this) {
      case FileUploadMode.bulkUpload:
        return false; // Usually single file for bulk import
      case FileUploadMode.documentUpload:
        return true; // Multiple documents allowed
    }
  }

  /// Returns the default maximum file count
  int get defaultMaxFiles {
    switch (this) {
      case FileUploadMode.bulkUpload:
        return 1;
      case FileUploadMode.documentUpload:
        return 10;
    }
  }

  /// Returns the drag and drop text for the mode
  String get dragDropText {
    switch (this) {
      case FileUploadMode.bulkUpload:
        return '📁 Drag and drop your data file here';
      case FileUploadMode.documentUpload:
        return '📁 Drag and drop documents here';
    }
  }

  /// Returns the browse button text for the mode
  String get browseButtonText {
    switch (this) {
      case FileUploadMode.bulkUpload:
        return 'Browse Data File';
      case FileUploadMode.documentUpload:
        return 'Browse Documents';
    }
  }

  /// Returns whether sample file download should be shown
  bool get showSampleDownload {
    switch (this) {
      case FileUploadMode.bulkUpload:
        return true; // Show sample for bulk imports
      case FileUploadMode.documentUpload:
        return false; // No sample for documents
    }
  }

  /// Returns whether thumbnails should be shown for files
  bool get showThumbnails {
    switch (this) {
      case FileUploadMode.bulkUpload:
        return false; // Simple list for data files
      case FileUploadMode.documentUpload:
        return true; // Show thumbnails for documents
    }
  }
}