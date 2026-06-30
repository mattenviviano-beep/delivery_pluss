import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:get/get.dart';

class RecaptchaWebViewScreen extends StatefulWidget {
  final String url;
  final Map<String, dynamic> postData;
  final String token; // إضافة التوكن كمعامل

  const RecaptchaWebViewScreen({
    Key? key,
    required this.url,
    required this.postData,
    required this.token, // الحصول على التوكن من الخارج
  }) : super(key: key);

  @override
  State<RecaptchaWebViewScreen> createState() => _RecaptchaWebViewScreenState();
}

class _RecaptchaWebViewScreenState extends State<RecaptchaWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });

            // تحقق إذا كانت هذه صفحة النجاح بعد التحقق
            _checkForSuccess(url);
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              _isLoading = false;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            // تحقق من كل طلب تنقل
            if (request.url.contains('success') ||
                request.url.contains('token') ||
                request.url.contains('dashboard') ||
                request.url.contains('home')) {
              _checkForSuccess(request.url);
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(
        Uri.parse(widget.url),
        method: LoadRequestMethod.post,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.token}', // استخدام widget.token
        },
        body: Uint8List.fromList(utf8.encode(jsonEncode(widget.postData))),
      );
  }

  void _checkForSuccess(String url) async {
    try {
      // تحقق من URL للعثور على دلائل النجاح
      if (url.contains('api/') ||
          url.contains('success') ||
          url.contains('dashboard') ||
          url.contains('home') ||
          !url.contains('recaptcha')) {

        // احصل على محتوى الصفحة للتحقق
        final String? content = await _controller.getTitle();

        // إذا كانت الصفحة تحتوي على JSON (استجابة API) بدلاً من HTML
        if (content != null &&
            (content.trim().startsWith('{') || content.trim().startsWith('['))) {
          try {
            final jsonResponse = jsonDecode(content);
            if (jsonResponse['token'] != null || jsonResponse['success'] != null) {
              Get.back(result: {'success': true, 'response': jsonResponse});
              return;
            }
          } catch (e) {
            // ليس JSON، استمر في التحقق
          }
        }

        // إذا كان URL يشير إلى نجاح العملية
        if (!url.contains('recaptcha') && !url.contains('bot')) {
          Get.back(result: {'success': true, 'url': url});
        }
      }
    } catch (e) {
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('التحقق من أنك لست روبوت'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Get.back(result: {'success': false, 'message': 'User cancelled'}),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}