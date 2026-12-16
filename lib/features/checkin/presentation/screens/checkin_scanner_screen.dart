import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/models/checkin_response.dart';
import '../../data/repositories/checkin_repository.dart';
import '../providers/checkin_providers.dart';

class CheckInScannerScreen extends ConsumerStatefulWidget {
  const CheckInScannerScreen({super.key});

  @override
  ConsumerState<CheckInScannerScreen> createState() {
    return _CheckInScannerScreenState();
  }
}

class _CheckInScannerScreenState extends ConsumerState<CheckInScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();

  bool _isProcessing = false;
  CheckInResponse? _result;
  String? _errorMessage;

  Future<void> _handleBarcode(BarcodeCapture capture) async {
    if (_isProcessing || _result != null) return;
    final barcode = capture.barcodes.firstOrNull;
    final qrToken = barcode?.rawValue?.trim();

    if (qrToken == null || qrToken.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    await _controller.stop();

    try {
      final CheckInRepository repository = ref.read(checkInRepositoryProvider);
      final result = await repository.checkIn(qrToken);
      if (!mounted) return;
      setState(() {
        _result = result;
        _isProcessing = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isProcessing = false;
      });
      await Future.delayed(const Duration(seconds: 2));
      if (mounted && _result == null) {
        await _controller.start();
      }
    }
  }

  Future<void> _scanAgain() async {
    setState(() {
      _result = null;
      _errorMessage = null;
      _isProcessing = false;
    });
    await _controller.start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quét vé Check-In'),
        actions: [
          IconButton(
            onPressed: () => _controller.toggleTorch(),
            icon: Icon(Icons.flash_on),
            tooltip: 'Bật/Tắt đèn Flash',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _handleBarcode,
                ),
                Center(
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.greenAccent, width: 3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                if (_isProcessing)
                  Container(
                    color: Colors.black54,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
          Expanded(flex: 2, child: Center(child: _buildResult())),
        ],
      ),
    );
  }

  Widget _buildResult() {
    if (_result != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 56),
            const SizedBox(height: 12),
            const Text(
              'Check-In thành công',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            Text('Mã Vé: ${_result!.ticketCode}'),
            Text('Trạng Thái: ${_result!.ticketStatus}'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _scanAgain,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Quét vé tiếp theo'),
            ),
          ],
        ),
      );
    }
    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 8),
            const Text(
              'CHECK-IN THẤT BẠI',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _scanAgain,
              child: const Text('Quét Lại'),
            ),
          ],
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_scanner, size: 42),
          SizedBox(height: 12),
          Text(
            'Đưa mã QR vé vào khung để checkin',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
