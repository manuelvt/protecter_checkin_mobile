import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'login_widget.dart' show LoginWidget;
import 'package:flutter/material.dart';

class LoginModel extends FlutterFlowModel<LoginWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for code widget.
  FocusNode? codeFocusNode;
  TextEditingController? codeTextController;
  String? Function(BuildContext, String?)? codeTextControllerValidator;
  // State field(s) for idCard widget.
  FocusNode? idCardFocusNode;
  TextEditingController? idCardTextController;
  late bool idCardVisibility;
  String? Function(BuildContext, String?)? idCardTextControllerValidator;
  // Stores action output result for [Backend Call - API (LoginAuth)] action in Button widget.
  ApiCallResponse? apiResultAuth;
  // Stores action output result for [Backend Call - API (Verify code and id card)] action in Button widget.
  ApiCallResponse? apiResultVerify;

  @override
  void initState(BuildContext context) {
    idCardVisibility = false;
  }

  @override
  void dispose() {
    codeFocusNode?.dispose();
    codeTextController?.dispose();

    idCardFocusNode?.dispose();
    idCardTextController?.dispose();
  }
}
