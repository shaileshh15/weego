import 'dart:io';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';


import '../../preference/app_preferences.dart';
import 'base_interceptor.dart';

@Injectable()
class HeaderInterceptor extends BaseInterceptor with LogMixin {
  HeaderInterceptor(
    this._appInfo,
    this._appPreferences,
  );

  Map<String, dynamic> _headers = {};
  final AppInfo _appInfo;
  final AppPreferences _appPreferences;

  @override
  int get priority => BaseInterceptor.headerPriority;

  set headers(Map<String, dynamic> headers) {
    _headers = headers;
  }

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final userAgentValue = userAgentClientHintsHeader();
    options.headers[ServerRequestResponseConstants.userAgentKey] =
        userAgentValue;
    options.headers[ServerRequestResponseConstants.allowOriginKey] = "*";
    options.headers['Access-Control-Allow-Credentials'] = "true";
    options.headers['Access-Control-Allow-Methods'] = "OPTIONS, GET, POST, PUT, DELETE, PATCH";
    options.headers['Access-Control-Allow-Headers'] =
        "Content-Type, Depth, User-Agent, X-File-Size, X-Requested-With, If-Modified-Since, X-File-Name, Cache-Control";
    options.headers.addAll(_headers);
    handler.next(options);
  }

  String userAgentClientHintsHeader() {
    if (kIsWeb){
      return '${_appInfo.webBrowser?.data["browserName"]} - ${_appInfo.versionName}(${_appInfo
          .versionCode})';
    } else {
      return '${Platform.operatingSystem} - ${_appInfo.versionName}(${_appInfo
          .versionCode})';
    }
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.headers
            .value(ServerRequestResponseConstants.basicAuthorization)
            ?.isNotEmpty == true) {
      _saveTokenAndUser(response.headers);
    }
    super.onResponse(response, handler);
  }

  Future<void> _saveTokenAndUser(Headers headers) async {
    final String idToken =
        headers.value(ServerRequestResponseConstants.basicAuthorization) ?? '';
    logD("Response Header Access Token $idToken");
    if (idToken.isNotEmpty)  {
       await _appPreferences.saveAccessToken(idToken);
    }
  }
}
