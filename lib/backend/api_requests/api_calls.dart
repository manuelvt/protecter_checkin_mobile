import 'dart:convert';
import 'package:flutter/foundation.dart';

import '/flutter_flow/flutter_flow_util.dart';
import 'api_manager.dart';

export 'api_manager.dart' show ApiCallResponse;

const _kPrivateApiFunctionName = 'ffPrivateApiCall';

/// Start Protecter Auth Group Code

class ProtecterAuthGroup {
  static String getBaseUrl({
    String? app,
    String? version = '1.0.0',
    String? email,
    String? pass,
  }) {
    app ??= FFAppConstants.appKey;
    email ??= FFDevEnvironmentValues().fbUser;
    pass ??= FFDevEnvironmentValues().fbPass;
    return 'https://api-erp.protecterapp.com:3101';
  }

  static Map<String, String> headers = {};
  static LoginCall loginCall = LoginCall();
}

class LoginCall {
  Future<ApiCallResponse> call({
    String? app,
    String? version = '1.0.0',
    String? email,
    String? pass,
  }) async {
    app ??= FFAppConstants.appKey;
    email ??= FFDevEnvironmentValues().fbUser;
    pass ??= FFDevEnvironmentValues().fbPass;
    final baseUrl = ProtecterAuthGroup.getBaseUrl(
      app: app,
      version: version,
      email: email,
      pass: pass,
    );

    final ffApiRequestBody = '''
{
  "username": "${escapeStringForJson(email)}",
  "password": "${escapeStringForJson(pass)}"
}''';
    return ApiManager.instance.makeApiCall(
      callName: 'Login',
      apiUrl: '${baseUrl}/login?app=${app}&version=${version}',
      callType: ApiCallType.POST,
      headers: {},
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }

  String? token(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.token''',
      ));
  String? uid(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.user.uid''',
      ));
  List? access(dynamic response) => getJsonField(
        response,
        r'''$.user.access''',
        true,
      ) as List?;
  dynamic user(dynamic response) => getJsonField(
        response,
        r'''$.user''',
      );
  int? code(dynamic response) => castToType<int>(getJsonField(
        response,
        r'''$.user.code''',
      ));
}

/// End Protecter Auth Group Code

class ApiPagingParams {
  int nextPageNumber = 0;
  int numItems = 0;
  dynamic lastResponse;

  ApiPagingParams({
    required this.nextPageNumber,
    required this.numItems,
    required this.lastResponse,
  });

  @override
  String toString() =>
      'PagingParams(nextPageNumber: $nextPageNumber, numItems: $numItems, lastResponse: $lastResponse,)';
}

String _toEncodable(dynamic item) {
  if (item is DocumentReference) {
    return item.path;
  }
  return item;
}

String _serializeList(List? list) {
  list ??= <String>[];
  try {
    return json.encode(list, toEncodable: _toEncodable);
  } catch (_) {
    if (kDebugMode) {
      print("List serialization failed. Returning empty list.");
    }
    return '[]';
  }
}

String _serializeJson(dynamic jsonVar, [bool isList = false]) {
  jsonVar ??= (isList ? [] : {});
  try {
    return json.encode(jsonVar, toEncodable: _toEncodable);
  } catch (_) {
    if (kDebugMode) {
      print("Json serialization failed. Returning empty json.");
    }
    return isList ? '[]' : '{}';
  }
}

String? escapeStringForJson(String? input) {
  if (input == null) {
    return null;
  }
  return input
      .replaceAll('\\', '\\\\')
      .replaceAll('"', '\\"')
      .replaceAll('\n', '\\n')
      .replaceAll('\t', '\\t');
}
