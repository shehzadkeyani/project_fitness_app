import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'add_food.dart';

/// Whether this device can read barcodes. The Windows and Mac apps cannot.
bool get canScan =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

/// Reads a barcode with the camera. The picture never leaves it.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});
  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final _camera = MobileScannerController(
    formats: const [
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.itf14,
    ],
  );
  bool _done = false;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _finish(String code) {
    if (_done) return;
    _done = true;
    Navigator.pop(context, code);
  }

  void _seen(BarcodeCapture capture) {
    for (final b in capture.barcodes) {
      final raw = b.rawValue;
      if (raw == null) continue;
      final code = b.format == BarcodeFormat.upcE
          ? expandUpcE(raw) ?? raw
          : raw;
      if (normalBarcode(code) != null) return _finish(code);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Scan a barcode'),
      actions: [
        // Few cameras have one that a browser can switch on.
        if (!kIsWeb)
          IconButton(
            tooltip: 'Light',
            icon: const Icon(Icons.flashlight_on),
            onPressed: _camera.toggleTorch,
          ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: MobileScanner(
            controller: _camera,
            onDetect: _seen,
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  error.errorCode == MobileScannerErrorCode.permissionDenied
                      ? 'The camera is off for this app. Allow it in your ${kIsWeb ? 'browser' : 'phone’s settings'}, or type the digits.'
                      : 'The camera is not working right now. You can type the digits.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: TextButton(
            onPressed: () async {
              final code = await askBarcode(context);
              if (code != null && context.mounted) _finish(code);
            },
            child: const Text('Type the digits instead'),
          ),
        ),
      ],
    ),
  );
}
