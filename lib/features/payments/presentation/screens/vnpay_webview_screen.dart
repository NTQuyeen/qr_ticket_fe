import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class VnpayWebViewScreen extends StatefulWidget {
  final String paymentUrl;
  final String returnUrl;

  const VnpayWebViewScreen({
    super.key,
    required this.paymentUrl,
    required this.returnUrl,
  });

  @override
  State<VnpayWebViewScreen> createState() {
    return _VnpayWebViewScreenState();
  }
}

class _VnpayWebViewScreenState extends State<VnpayWebViewScreen> {
  late final WebViewController _controller;
  int _loadingProgress = 0;
  bool _handleReturn = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) {
              setState(() => _loadingProgress = progress);
            }
          },
          onNavigationRequest: (request) {
            if (_isReturnUrl(request.url)) {
              if (!_handleReturn) {
                _handleReturn = true;
                final uri = Uri.parse(request.url);
                Navigator.of(context).pop<Map<String, String>>(
                  Map<String, String>.from(uri.queryParameters),
                );
              }
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  bool _isReturnUrl(String url) {
    if (url.startsWith(widget.returnUrl)) {
      return true;
    }
    final uri = Uri.tryParse(url);
    return uri != null && uri.path.contains('/api/payments/vnpay/return');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cổng thanh toán VNPay'),
        leading: IconButton(
          tooltip: 'Đóng',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(null),
        ),
        bottom: _loadingProgress < 100
            ? PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: LinearProgressIndicator(value: _loadingProgress / 100),
              )
            : null,
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
