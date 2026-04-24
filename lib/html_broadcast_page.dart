import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:io'; 
import 'package:webview_flutter_android/webview_flutter_android.dart'; 

class HtmlBroadcastPage extends StatefulWidget {
  final String htmlContent;
  final int duration;
  final String orgId;

  const HtmlBroadcastPage({
    super.key,
    required this.htmlContent,
    required this.duration,
    required this.orgId,

  });

  @override
  State<HtmlBroadcastPage> createState() => _HtmlBroadcastPageState();
}

class _HtmlBroadcastPageState extends State<HtmlBroadcastPage> {
  late WebViewController _webViewController;

  @override
  void initState() {
    super.initState();
    print("🎨 ========== HtmlBroadcastPage Initialized ==========");
    print("🎨 Duration: ${widget.duration}");
    print("🎨 OrgId: ${widget.orgId}");

// added code for the full screen of the national anthem since modal_header is ignored by the flutter webview instead of changing in the backend I have write the HTML code here.
String cleanedContent = widget.htmlContent 
    .replaceAll(RegExp(r'<div class="modal-header">.*?</div>', dotAll: true), '')
    .trim();


String fullHtml = '''<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body { width: 100%; height: 100%; overflow: hidden; background: black; }
    iframe { width: 100vw !important; height: 100vh !important; border: none !important; }
  </style>
</head>
<body>
  $cleanedContent
</body>
</html>''';


    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)                             
      //..loadHtmlString(widget.htmlContent);
       ..loadHtmlString(fullHtml); 

      // added code
   if (Platform.isAndroid) {
      final androidController =
          _webViewController.platform as AndroidWebViewController;
      androidController.setMediaPlaybackRequiresUserGesture(false);
    }
  
    Future.delayed(Duration(seconds: widget.duration), () {
      print("⏰ Duration expired, closing HtmlBroadcastPage");
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          WebViewWidget(controller: _webViewController),
          
          // Close button
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 32),
              onPressed: () {
                print("❌ Manual close button pressed");
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}