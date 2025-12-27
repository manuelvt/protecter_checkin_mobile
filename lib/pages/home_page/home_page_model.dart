import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'home_page_widget.dart' show HomePageWidget;
import 'package:flutter/material.dart';

class HomePageModel extends FlutterFlowModel<HomePageWidget> {
  ///  Local state fields for this page.

  String? url;

  double? similarity = 0.0;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (Upload Image for Face Recog)] action in HomePage widget.
  ApiCallResponse? apiResultUploadFace;
  // Stores action output result for [Backend Call - API (Face Recognition)] action in HomePage widget.
  ApiCallResponse? apiResultFaceRecog;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
