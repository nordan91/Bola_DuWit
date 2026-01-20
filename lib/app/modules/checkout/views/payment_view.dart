import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:bola_duwit/app/theme/app_theme.dart';

class PaymentView extends StatefulWidget {
  final String url;

  const PaymentView({super.key, required this.url});

  @override
  State<PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<PaymentView> {
  late final WebViewController _controller;
  bool isLoading = true;
  bool isSuccess = false;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              isLoading = false;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            if (kDebugMode) {
              print('Navigating to: ${request.url}');
            }

            if (_isClosing) {
              return NavigationDecision.prevent;
            }

            // Check for Midtrans callback/redirects
            if (request.url.contains('transaction_status') ||
                request.url.contains('order_id') ||
                request.url.contains('example.com')) {
              setState(() {
                isSuccess = true;
                _isClosing = true;
              });

              final uri = Uri.parse(request.url);
              final status = uri.queryParameters['transaction_status'];
              final orderId = uri.queryParameters['order_id'];

              // Use Future.delayed to avoid conflicts during event dispatch
              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted && Navigator.canPop(context)) {
                  Navigator.of(context).pop({
                    'success': true,
                    'status': status,
                    'orderId': orderId,
                  });
                }
              });

              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (isLoading)
              const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.primaryColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
