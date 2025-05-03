import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:file_selector/file_selector.dart';
import '../../model/base_data/data_response.dart';
import '../base/base_success_response_mapper.dart';

@Injectable()
class DownloadFileResponseMapper
    extends BaseSuccessResponseMapper<void, DataResponse<XFile>> with LogMixin {
  @override
  // ignore: avoid-dynamic
  DataResponse<XFile> map(dynamic response, Decoder<void>? decoder) {
    logD("######################################################");
    final file = File("sample_file");
    file.writeAsBytesSync(response, mode: FileMode.write);

    final xFile = XFile(file.path);
    logD("File path: ${xFile.path}");
    // Return the DataResponse with the XFile
    return DataResponse<XFile>(
      data: xFile,
      success: true,
      message: 'File downloaded successfully',
    );
  }
}
