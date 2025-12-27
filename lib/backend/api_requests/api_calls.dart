import 'dart:convert';
import 'package:flutter/foundation.dart';

import '/flutter_flow/flutter_flow_util.dart';
import 'api_manager.dart';

export 'api_manager.dart' show ApiCallResponse;

const _kPrivateApiFunctionName = 'ffPrivateApiCall';

/// Start Protecter Group Code

class ProtecterGroup {
  static String getBaseUrl({
    String? app,
    String? version = '1.0.0',
    String? fbToken = '',
  }) {
    app ??= FFAppConstants.appKey;
    return 'https://app.protecterapp.com';
  }

  static Map<String, String> headers = {};
  static LoginAuthCall loginAuthCall = LoginAuthCall();
  static VerifyCodeAndIdCardCall verifyCodeAndIdCardCall =
      VerifyCodeAndIdCardCall();
  static FaceRecognitionCall faceRecognitionCall = FaceRecognitionCall();
  static UploadImageForFaceRecogCall uploadImageForFaceRecogCall =
      UploadImageForFaceRecogCall();
}

class LoginAuthCall {
  Future<ApiCallResponse> call({
    String? app,
    String? version = '1.0.0',
    String? fbToken = '',
  }) async {
    app ??= FFAppConstants.appKey;
    final baseUrl = ProtecterGroup.getBaseUrl(
      app: app,
      version: version,
      fbToken: fbToken,
    );

    final ffApiRequestBody = '''
{
  "fbToken": "${escapeStringForJson(fbToken)}"
}''';
    return ApiManager.instance.makeApiCall(
      callName: 'LoginAuth',
      apiUrl: '${baseUrl}/api/auth/login?app=${app}&version=${version}',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'application/json',
      },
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
}

class VerifyCodeAndIdCardCall {
  Future<ApiCallResponse> call({
    int? idStaff,
    String? idCard = '',
    String? app,
    String? version = '1.0.0',
    String? fbToken = '',
  }) async {
    app ??= FFAppConstants.appKey;
    final baseUrl = ProtecterGroup.getBaseUrl(
      app: app,
      version: version,
      fbToken: fbToken,
    );

    final ffApiRequestBody = '''
{
  "idStaff": ${idStaff},
  "idCard": "${escapeStringForJson(idCard)}"
}''';
    return ApiManager.instance.makeApiCall(
      callName: 'Verify code and id card',
      apiUrl: '${baseUrl}/api/auth/agent?app=${app}&version=${version}',
      callType: ApiCallType.POST,
      headers: {
        'Authorization': 'Bearer ${fbToken}',
      },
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

  int? id(dynamic response) => castToType<int>(getJsonField(
        response,
        r'''$.id''',
      ));
  String? lastName(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.lastName''',
      ));
  String? firstName(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.firstName''',
      ));
  String? status(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.status''',
      ));
  String? position(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.position''',
      ));
  int? idDpto(dynamic response) => castToType<int>(getJsonField(
        response,
        r'''$.idDepartment''',
      ));
}

class FaceRecognitionCall {
  Future<ApiCallResponse> call({
    String? url = '',
    String? urlRef = '',
    String? app,
    String? version = '1.0.0',
    String? fbToken = '',
  }) async {
    app ??= FFAppConstants.appKey;
    final baseUrl = ProtecterGroup.getBaseUrl(
      app: app,
      version: version,
      fbToken: fbToken,
    );

    return ApiManager.instance.makeApiCall(
      callName: 'Face Recognition',
      apiUrl:
          '${baseUrl}/api/face-recognition/recognition?app=${app}&version=${version}',
      callType: ApiCallType.GET,
      headers: {
        'Authorization': 'Bearer ${fbToken}',
      },
      params: {
        'url': url,
        'urlRef': urlRef,
      },
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class UploadImageForFaceRecogCall {
  Future<ApiCallResponse> call({
    int? id = 0,
    FFUploadedFile? file,
    String? app,
    String? version = '1.0.0',
    String? fbToken = '',
  }) async {
    app ??= FFAppConstants.appKey;
    final baseUrl = ProtecterGroup.getBaseUrl(
      app: app,
      version: version,
      fbToken: fbToken,
    );

    return ApiManager.instance.makeApiCall(
      callName: 'Upload Image for Face Recog',
      apiUrl:
          '${baseUrl}/api/uploads/images/staff?app=${app}&version=${version}&isPublic=true&id=${id}',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'multipart/form-data',
        'Authorization': 'Bearer ${fbToken}',
      },
      params: {
        'file': file,
      },
      bodyType: BodyType.MULTIPART,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

/// End Protecter Group Code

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
