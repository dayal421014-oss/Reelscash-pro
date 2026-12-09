import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: ReelsCashWebView(),
  ));
}

class ReelsCashWebView extends StatefulWidget {
  const ReelsCashWebView({super.key});

  @override
  State<ReelsCashWebView> createState() => _ReelsCashWebViewState();
}

class _ReelsCashWebViewState extends State<ReelsCashWebView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadFlutterAsset('index.html');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      body: SafeArea(
        child: WebViewWidget(controller: _controller),
      ),
    );
  }
}
