import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({Key? key}) : super(key: key);

  @override
  _QRScannerPageState createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  bool isScanning = true;
  bool isTorchOn = false;
  CameraFacing cameraFacing = CameraFacing.back;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner le QR code'),
        backgroundColor: const Color(0xFF1E1E1E),
        actions: [
          IconButton(
            icon: Icon(
              isTorchOn ? Icons.flash_on : Icons.flash_off,
              color: isTorchOn ? Colors.yellow : Colors.grey,
            ),
            onPressed: () async {
              await controller.toggleTorch();
              setState(() {
                isTorchOn = !isTorchOn;
              });
            },
          ),
          IconButton(
            icon: Icon(
              cameraFacing == CameraFacing.front
                  ? Icons.camera_front
                  : Icons.camera_rear,
            ),
            onPressed: () async {
              await controller.switchCamera();
              setState(() {
                cameraFacing = cameraFacing == CameraFacing.front
                    ? CameraFacing.back
                    : CameraFacing.front;
              });
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              if (!isScanning) return;

              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  isScanning = false;
                  Navigator.pop(context, barcode.rawValue);
                  break;
                }
              }
            },
          ),
          CustomPaint(
            painter: QrScannerOverlay(
              borderColor: const Color(0xFFFFD700),
              borderLength: 30,
              borderWidth: 10,
              cutOutSize: 250,
            ),
            child: Container(),
          ),
        ],
      ),
    );
  }
}

class QrScannerOverlay extends CustomPainter {
  final Color borderColor;
  final double borderLength;
  final double borderWidth;
  final double cutOutSize;

  QrScannerOverlay({
    required this.borderColor,
    required this.borderLength,
    required this.borderWidth,
    required this.cutOutSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    // Draw overlay
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.largest), // Full screen
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(size.width / 2, size.height / 2),
                width: cutOutSize,
                height: cutOutSize,
              ),
              const Radius.circular(10),
            ),
          )
          ..close(),
      ),
      paint,
    );

    // Draw border
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    final path = Path();
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final halfCutOut = cutOutSize / 2;

    // Top-left corner
    path.moveTo(centerX - halfCutOut, centerY - halfCutOut + borderLength);
    path.lineTo(centerX - halfCutOut, centerY - halfCutOut);
    path.lineTo(centerX - halfCutOut + borderLength, centerY - halfCutOut);

    // Top-right corner
    path.moveTo(centerX + halfCutOut - borderLength, centerY - halfCutOut);
    path.lineTo(centerX + halfCutOut, centerY - halfCutOut);
    path.lineTo(centerX + halfCutOut, centerY - halfCutOut + borderLength);

    // Bottom-right corner
    path.moveTo(centerX + halfCutOut, centerY + halfCutOut - borderLength);
    path.lineTo(centerX + halfCutOut, centerY + halfCutOut);
    path.lineTo(centerX + halfCutOut - borderLength, centerY + halfCutOut);

    // Bottom-left corner
    path.moveTo(centerX - halfCutOut + borderLength, centerY + halfCutOut);
    path.lineTo(centerX - halfCutOut, centerY + halfCutOut);
    path.lineTo(centerX - halfCutOut, centerY + halfCutOut - borderLength);

    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
