import 'package:file_selector/file_selector.dart';

typedef Decoder<T> = T Function(Map<String, dynamic> data);
typedef FileDecoder<T> = T Function(XFile data);
