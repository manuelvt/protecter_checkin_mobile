// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:image/image.dart' as I;
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

class FaceDetectionPage extends StatefulWidget {
  const FaceDetectionPage({
    super.key,
    this.width,
    this.height,
    this.token,
    this.code,
  });

  final double? width;
  final double? height;
  final String? token;
  final int? code;

  @override
  State<FaceDetectionPage> createState() => _FaceDetectionPageState();
}

class _FaceDetectionPageState extends State<FaceDetectionPage> {
  final FaceDetector faceDetector = FaceDetector(
    options: FaceDetectorOptions(
        enableContours: true,
        enableClassification: true,
        minFaceSize: 0.3,
        performanceMode: FaceDetectorMode.fast),
  );

  // @override
  // Widget build(BuildContext context) {
  //   return Container();
  // }

  late CameraController cameraController;
  bool isCameraInitialized = false;
  bool isDetecting = false;
  bool isFrontCamera = true;
  // List<String> challengeActions = ['smile', 'blink', 'lookRight', 'lookLeft'];
  List<String> challengeActions = [
    'smile',
    'blink',
    'lookRight',
    'lookLeft',
    'lookUpDown'
  ];
  int currentActionIndex = 0;
  bool waitingForNeutral = false;

  bool _isCapturing = false;
  bool _photoTaken = false;

  double? smilingProbability;
  double? leftEyeOpenProbability;
  double? rightEyeOpenProbability;
  double? headEulerAngleY;
  double? headEulerAngleX;
  CameraImage? imageSmiling;
  CameraImage? imageBlinking;

  double umbralSmile = 0.7; // greater than
  double umbralOpenEyes = 0.1; // less than that for blink
  double umbralLookRight = -10; // less than
  double umbralLookLeft = 10; // greater than
  double umbralLookUp = 12; // greater than
  double umbralLookDown = -12; // less than

  @override
  void initState() {
    super.initState();
    initializeCamera();
    challengeActions.shuffle();
  }

  // Initialize the camera controller
  Future<void> initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front);
    cameraController = CameraController(frontCamera, ResolutionPreset.high,
        enableAudio: false);
    await cameraController.initialize();
    if (mounted) {
      setState(() {
        isCameraInitialized = true;
      });
      startFaceDetection();
    }
  }

  // Start face detection on the camera image stream
  void startFaceDetection() {
    if (isCameraInitialized) {
      cameraController.startImageStream((CameraImage image) {
        if (!isDetecting) {
          isDetecting = true;
          detectFaces(image).then((_) {
            isDetecting = false;
          });
        }
      });
    }
  }

  // Detect faces in the camera image
  Future<void> detectFaces(CameraImage image) async {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: InputImageRotation.rotation270deg,
          format: InputImageFormat.nv21,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );

      final faces = await faceDetector.processImage(inputImage);

      if (!mounted) return;

      if (faces.isNotEmpty) {
        final face = faces.first;
        setState(() {
          smilingProbability = smilingProbability;
          leftEyeOpenProbability = leftEyeOpenProbability;
          rightEyeOpenProbability = rightEyeOpenProbability;
          headEulerAngleY = headEulerAngleY;
          headEulerAngleX = headEulerAngleX;
        });

        checkChallenge(face, image);
      }
    } catch (e) {
      debugPrint('Error in face detection: $e');
      context
          .goNamed('HomePage', extra: {"type": 'Error in face detection: $e'});
    }
  }

  // Check if the face is performing the current challenge action
  void checkChallenge(Face face, CameraImage image) async {
    if (waitingForNeutral) {
      if (isNeutralPosition(face)) {
        waitingForNeutral = false;
      } else {
        return;
      }
    }

    String currentAction = challengeActions[currentActionIndex];
    bool actionCompleted = false;

    switch (currentAction) {
      case 'smile':
        actionCompleted = face.smilingProbability != null &&
            face.smilingProbability! > umbralSmile;
        smilingProbability = actionCompleted ? face.smilingProbability : 0;
        imageSmiling = image;
        break;
      case 'blink':
        actionCompleted = (face.leftEyeOpenProbability != null &&
                face.leftEyeOpenProbability! < umbralOpenEyes) ||
            (face.rightEyeOpenProbability != null &&
                face.rightEyeOpenProbability! < umbralOpenEyes);
        leftEyeOpenProbability =
            actionCompleted ? face.leftEyeOpenProbability : 0;
        rightEyeOpenProbability =
            actionCompleted ? face.rightEyeOpenProbability : 0;
        imageBlinking = image;
        break;
      case 'lookRight':
        actionCompleted = face.headEulerAngleY != null &&
            face.headEulerAngleY! < umbralLookRight;
        headEulerAngleY = actionCompleted ? face.headEulerAngleY : 0;
        break;
      case 'lookLeft':
        actionCompleted = face.headEulerAngleY != null &&
            face.headEulerAngleY! > umbralLookLeft;
        headEulerAngleY = actionCompleted ? face.headEulerAngleY : 0;
        break;
      case 'lookUpDown':
        actionCompleted = face.headEulerAngleX != null &&
            (face.headEulerAngleX! > umbralLookUp ||
                face.headEulerAngleX! < umbralLookDown);
        headEulerAngleX = actionCompleted ? face.headEulerAngleX : 0;
    }

    if (actionCompleted) {
      currentActionIndex++;
      if (currentActionIndex >= challengeActions.length) {
        currentActionIndex = 0;
        if (mounted) {
          // IMPORTANTE: evita procesar cada frame; pon un lock o throttle.
          final uri1 = await cameraImageToJpegUri(
            imageSmiling!,
            rotationDegrees: 270, // p. ej. 90/270
            quality: 90,
          );

          final imageFile1 = await loadImageAsFFUploadedFile(uri1.toFilePath());

          final uri2 = await cameraImageToJpegUri(
            imageBlinking!,
            rotationDegrees: 270, // p. ej. 90/270
            quality: 90,
          );

          final imageFile2 = await loadImageAsFFUploadedFile(uri2.toFilePath());

          // uri.toFilePath() -> ruta del JPEG
          final res1 = 'JPEG: ${uri1.toFilePath()}';

          context.goNamed('HomePage', extra: {
            "type": res1,
            "file1": imageFile1,
            "file2": imageFile2,
            "smileValue": smilingProbability,
            "openLeftEyeValue": leftEyeOpenProbability,
            "openRightEyeValue": rightEyeOpenProbability,
            "headEulerAngleY": headEulerAngleY,
            "headEulerAngleX": headEulerAngleX,
          });
          // await _captureAndProceed();
        }
      } else {
        waitingForNeutral = true;
      }
    }
  }

  /// Convierte un CameraImage en un JPEG guardado en disco y devuelve su Uri.
  /// - [rotationDegrees] puede ser el `sensorOrientation` de la cámara
  ///   (p. ej., cameraDescription.sensorOrientation) o null si no quieres rotar.
  /// - [quality] 1–100.
  Future<Uri> cameraImageToJpegUri(
    CameraImage cameraImage, {
    int? rotationDegrees,
    int quality = 90,
  }) async {
    // 1) Convertir a bytes RGB usando `image` package
    I.Image rgb;

    // Nota: cameraImage.format.group requiere camera >= 0.10
    final formatGroup = cameraImage.format.group;

    if (formatGroup == ImageFormatGroup.bgra8888) {
      // iOS típico
      final bytes = cameraImage.planes[0].bytes;
      rgb = I.Image.fromBytes(
        width: cameraImage.width,
        height: cameraImage.height,
        bytes: bytes.buffer,
        numChannels: 4,
        order: I.ChannelOrder.bgra,
      );
    } else if (formatGroup == ImageFormatGroup.yuv420) {
      // Android típico
      rgb = _yuv420ToRgb(cameraImage);
    } else {
      throw UnsupportedError('Formato no soportado: $formatGroup');
    }

    // 2) Rotar si es necesario
    if (rotationDegrees != null && rotationDegrees % 360 != 0) {
      rgb = I.copyRotate(rgb, angle: rotationDegrees);
    }

    // 3) Codificar a JPEG
    final jpegBytes = Uint8List.fromList(I.encodeJpg(rgb, quality: quality));

    // 4) Guardar en archivo temporal
    final tmpDir = await getTemporaryDirectory();
    final file = File(
      '${tmpDir.path}/frame_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await file.writeAsBytes(jpegBytes, flush: true);

    // 5) Devolver Uri del archivo
    return Uri.file(file.path);
  }

  /// Conversión manual de YUV420 (Android) a RGB usando fórmula estándar.
  /// Optimizado para claridad; para producción, considera usar un Isolate.
  I.Image _yuv420ToRgb(CameraImage image) {
    final width = image.width;
    final height = image.height;

    final planeY = image.planes[0];
    final planeU = image.planes[1];
    final planeV = image.planes[2];

    final yBytes = planeY.bytes;
    final uBytes = planeU.bytes;
    final vBytes = planeV.bytes;

    final yRowStride = planeY.bytesPerRow;
    final uvRowStride = planeU.bytesPerRow;
    final uvPixelStride = planeU.bytesPerPixel ?? 1;

    final out = I.Image(width: width, height: height);

    // Recorremos píxel a píxel
    for (int y = 0; y < height; y++) {
      final yRow = yRowStride * y;
      final uvRow = uvRowStride * (y ~/ 2);

      for (int x = 0; x < width; x++) {
        final yIndex = yRow + x;
        final uvIndex = uvRow + (x ~/ 2) * uvPixelStride;

        final Y = yBytes[yIndex] & 0xFF;
        final U = (uBytes[uvIndex] & 0xFF) - 128;
        final V = (vBytes[uvIndex] & 0xFF) - 128;

        // Conversión YUV -> RGB (BT.601)
        double r = Y + 1.402 * V;
        double g = Y - 0.344136 * U - 0.714136 * V;
        double b = Y + 1.772 * U;

        // Clamp
        int ri = r < 0 ? 0 : (r > 255 ? 255 : r.toInt());
        int gi = g < 0 ? 0 : (g > 255 ? 255 : g.toInt());
        int bi = b < 0 ? 0 : (b > 255 ? 255 : b.toInt());

        out.setPixelRgb(x, y, ri, gi, bi);
      }
    }

    return out;
  }

  Future<FFUploadedFile> loadImageAsFFUploadedFile(String filePath) async {
    final bytes = await File(filePath).readAsBytes();
    return FFUploadedFile(
      name: p.basename(filePath),
      bytes: bytes,
    );
  }

  // ****** UNUSED **************************************************
  // Captura segura: detiene stream, toma foto y navega
  // Future<void> _captureAndProceed() async {
  //   if (!mounted || _isCapturing || _photoTaken) return;
  //   _isCapturing = true;

  //   // final appState = context.watch<FFAppState>(); // redibuja cuando cambie

  //   try {
  //     // Detener el stream antes de takePicture() para evitar excepción
  //     try {
  //       await cameraController.stopImageStream();
  //     } catch (_) {
  //       // ignorar si ya está detenido
  //     }

  //     // Pequeño delay para permitir autoexposición/autoenfoque
  //     await Future.delayed(const Duration(milliseconds: 150));

  //     final XFile picture = await cameraController.takePicture();
  //     _photoTaken = true;

  //     if (!mounted) return;

  //     final code = FFAppConstants.defaultCode;
  //     final token = FFAppConstants.defaultToken;
  //     final uri = Uri.parse(
  //         'https://api.protecterapp.com//api/uploads/images/staff?app=protecter_services&version=1.0.0&isPublic=true&id=$code');

  //     final responseBody = await uploadSelfieMultipart(
  //       url: uri,
  //       picture: picture,
  //       fieldName: 'file', // o el nombre que exija tu backend
  //       headers: {
  //         'Content-Type': 'multipart/form-data',
  //         'Authorization': 'Bearer $token',
  //       },
  //       fields: {},
  //     );

  //     // Aquí puedes parsear JSON si tu API responde JSON
  //     // final data = jsonDecode(responseBody);

  //     // Puedes guardar el path en FFAppState o pasarlo por navegación.
  //     // Aquí lo enviamos como extra; ajusta la ruta/nombre de página a tu app.
  //     context.goNamed('HomePage');
  //   } catch (e) {
  //     debugPrint('Error al capturar foto: $e');
  //     // En caso de error, reanudar stream para reintentar
  //     if (isCameraInitialized && mounted) {
  //       startFaceDetection();
  //     }
  //   } finally {
  //     _isCapturing = false;
  //   }
  // }

  // Check if the face is in a neutral position ***********************************
  bool isNeutralPosition(Face face) {
    return (face.smilingProbability == null ||
            face.smilingProbability! < 0.1) &&
        (face.leftEyeOpenProbability == null ||
            face.leftEyeOpenProbability! > 0.7) &&
        (face.rightEyeOpenProbability == null ||
            face.rightEyeOpenProbability! > 0.7) &&
        (face.headEulerAngleY == null ||
            (face.headEulerAngleY! > -9 && face.headEulerAngleY! < 9)) &&
        (face.headEulerAngleX == null ||
            (face.headEulerAngleX! > -9 && face.headEulerAngleX! < 9));
  }

  //  bool isNeutralPosition(Face face) {
  //   return (face.smilingProbability == null ||
  //           face.smilingProbability! < 0.1) &&
  //       (face.leftEyeOpenProbability == null ||
  //           face.leftEyeOpenProbability! > 0.7) &&
  //       (face.rightEyeOpenProbability == null ||
  //           face.rightEyeOpenProbability! > 0.7) &&
  //       (face.headEulerAngleY == null ||
  //           (face.headEulerAngleY! > -10 && face.headEulerAngleY! < 10));
  // }

  @override
  void dispose() {
    cameraController.stopImageStream();
    faceDetector.close();
    cameraController.dispose();
    super.dispose();
  }

  // Widget
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        toolbarHeight: 70,
        centerTitle: true,
        title: const Text("Verificando Identidad"),
      ),
      body: isCameraInitialized
          ? Stack(
              children: [
                Positioned.fill(
                  child: CameraPreview(cameraController),
                ),
                CustomPaint(
                  painter: HeadMaskPainter(),
                  child: Container(),
                ),
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.black54,
                    child: Column(
                      children: [
                        Text(
                          'Por favor ${getActionDescription(challengeActions[currentActionIndex])}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Paso ${currentActionIndex + 1} de ${challengeActions.length}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 16,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.black54,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Smile: ${smilingProbability != null ? (smilingProbability! * 100).toStringAsFixed(2) : 'N/A'}%',
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          'Blink: ${leftEyeOpenProbability != null && rightEyeOpenProbability != null ? (((leftEyeOpenProbability! + rightEyeOpenProbability!) / 2) * 100).toStringAsFixed(2) : 'N/A'}%',
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          'Look 1: ${headEulerAngleY != null ? headEulerAngleY!.toStringAsFixed(2) : 'N/A'}°',
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          'Look 2: ${headEulerAngleX != null ? headEulerAngleX!.toStringAsFixed(2) : 'N/A'}°',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  // Get the description of the current challenge action
  String getActionDescription(String action) {
    switch (action) {
      case 'smile':
        return 'Sonrie';
      case 'blink':
        return 'Parpadea';
      case 'lookRight':
        return 'Mira a la derecha';
      case 'lookLeft':
        return 'Mira a la izquierda';
      case 'lookUpDown':
        return 'Mueve la cabeza de arriba a abajo';
      default:
        return '';
    }
  }
}

// Custom painter for head mask
class HeadMaskPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

/// Sube un XFile a una URL mediante multipart/form-data.
/// Devuelve el cuerpo de la respuesta si status 2xx, lanza excepción en error.
Future<String> uploadSelfieMultipart({
  required Uri url,
  required XFile picture,
  String fieldName =
      'file', // cambia a lo que espere tu API: "file", "image", etc.
  Map<String, String>? fields, // campos extra del formulario
  Map<String, String>? headers, // ej: {'Authorization': 'Bearer <token>'}
  Duration timeout = const Duration(seconds: 45),
}) async {
  final mimeType = lookupMimeType(picture.path) ?? 'image/jpeg';
  final mediaType = MediaType.parse(mimeType);

  final req = http.MultipartRequest('POST', url)
    ..headers.addAll(headers ?? {})
    ..fields.addAll(fields ?? {})
    ..files.add(
      await http.MultipartFile.fromPath(
        fieldName,
        picture.path,
        filename: p.basename(picture.path),
        contentType: mediaType,
      ),
    );

  final streamed = await req.send().timeout(timeout);
  final resp = await http.Response.fromStream(streamed);

  if (resp.statusCode >= 200 && resp.statusCode < 300) {
    return resp.body;
  }
  throw HttpException(
    'Upload failed (${resp.statusCode}): ${resp.body}',
    uri: url,
  );
}
