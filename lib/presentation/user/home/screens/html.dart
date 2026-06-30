import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart'; // 👈 استيراد حزمة url_launcher

class HtmlViewScreen extends StatefulWidget {
  final String url; // <-- بدلًا من htmlContent نأخذ رابط الصفحة

  const HtmlViewScreen({super.key, required this.url});

  @override
  State<HtmlViewScreen> createState() => _HtmlViewScreenState();
}


class _HtmlViewScreenState extends State<HtmlViewScreen> {
  late final WebViewController _controller;
  bool isLoading = true;

  // دالة مساعدة لفتح الرابط المخصص
  Future<void> _launchCustomUrl(Uri url) async {
    // التحقق مما إذا كان نظام التشغيل قادراً على فتح الرابط (التطبيق)
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      // إذا فشل الفتح (مثل: التطبيق غير مثبت)، يمكنك طباعة رسالة أو إظهار تنبيه
      debugPrint('🚨 ERROR: Could not launch $url. Is the app installed?');
    }
  }

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => isLoading = true),
          onPageFinished: (_) => setState(() => isLoading = false),
          onWebResourceError: (error) {
            debugPrint('❌ WebView Error: $error');
          },

          // 👈 الجزء الأكثر أهمية: اعتراض محاولات التنقل
          onNavigationRequest: (request) {
            final uri = Uri.parse(request.url);

            // التحقق مما إذا كان الرابط يستخدم المخطط المخصص 'deliveryplus'
            if (uri.scheme == 'deliveryplus') {

              // 1. تمرير الرابط إلى دالة launchUrl ليقوم نظام التشغيل بفتحه
              _launchCustomUrl(uri);

              // 2. إيقاف عملية تحميل الرابط داخل الـ WebView
              // هذا يمنع ظهور الخطأ net::ERR_UNKNOWN_URL_SCHEME الذي رأيته
              return NavigationDecision.prevent;
            }

            // السماح لأي رابط آخر (مثل http/https) بالتحميل بشكل طبيعي داخل الـ WebView
            return NavigationDecision.navigate;
          },
        ),
      )
      ..setUserAgent(
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36')
      ..loadRequest(Uri.parse(widget.url));
  }

  @override

  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(title: const Text('صفحة من السيرفر')),

      body: Stack(

        children: [

          WebViewWidget(controller: _controller),

          if (isLoading)

            const Center(

              child: CircularProgressIndicator(),

            ),

        ],

      ),

    );

  }

// ... (بقية الكود الخاص بـ build)
}