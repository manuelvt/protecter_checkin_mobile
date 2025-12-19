import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'face_rec_page_model.dart';
export 'face_rec_page_model.dart';

class FaceRecPageWidget extends StatefulWidget {
  const FaceRecPageWidget({super.key});

  static String routeName = 'FaceRecPage';
  static String routePath = '/faceRecPage';

  @override
  State<FaceRecPageWidget> createState() => _FaceRecPageWidgetState();
}

class _FaceRecPageWidgetState extends State<FaceRecPageWidget> {
  late FaceRecPageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => FaceRecPageModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Container(
                  width: double.infinity,
                  height: 720.0,
                  decoration: BoxDecoration(
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                  ),
                  child: Container(
                    width: double.infinity,
                    height: 720.0,
                    child: custom_widgets.FaceDetectionPage(
                      width: double.infinity,
                      height: 720.0,
                      code: 0,
                      token: 'token',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
