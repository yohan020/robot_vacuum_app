import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:robot_vacuum/connection_screen.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ControlScreen extends StatefulWidget {
  final BluetoothConnection connection;

  const ControlScreen({super.key, required this.connection});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  late StreamSubscription _subscription;
  Timer? _continuousSendTimer;
  late final WebViewController _webViewController;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // WebView 초기화
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse('http://10.176.55.191:8080'));

    _subscription = widget.connection.input!.listen(
      (Uint8List data) {
        // Handle incoming data if needed
      },
      onDone: () {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const ConnectionScreen(),
            ),
          );
        }
      },
      onError: (error) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const ConnectionScreen(),
            ),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    _continuousSendTimer?.cancel();
    _subscription.cancel();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  void _sendMessage(String message) {
    widget.connection.output.add(Uint8List.fromList(utf8.encode(message)));
  }

  void _startSending(String message) {
    _continuousSendTimer?.cancel(); // Cancel any previous timer
    // Send the first message immediately
    _sendMessage(message);
    // Then start the timer to send periodically
    _continuousSendTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      _sendMessage(message);
    });
  }

  void _stopSending() {
    _continuousSendTimer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('로봇 청소기 제어'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 동영상 스트림을 표시할 WebView
            Container(
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: WebViewWidget(controller: _webViewController),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '방향 제어',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                  onTapDown: (_) => _startSending('2'), // 좌
                  onTapUp: (_) => _stopSending(),
                  onTapCancel: () => _stopSending(),
                  child: const Icon(Icons.arrow_back, size: 64.0),
                ),
                GestureDetector(
                  onTapDown: (_) => _startSending('3'), // 상
                  onTapUp: (_) => _stopSending(),
                  onTapCancel: () => _stopSending(),
                  child: const Icon(Icons.arrow_upward, size: 64.0),
                ),
                GestureDetector(
                  onTapDown: (_) => _startSending('4'), // 우
                  onTapUp: (_) => _stopSending(),
                  onTapCancel: () => _stopSending(),
                  child: const Icon(Icons.arrow_forward, size: 64.0),
                ),
              ],
            ),
            const SizedBox(height: 50),
            const Text(
              '기타 제어',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _sendMessage('1'),
                  child: const Text('시작'),
                ),
                ElevatedButton(
                  onPressed: () => _sendMessage('0'),
                  child: const Text('종료'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _sendMessage('5'),
                  child: const Text('자동 모드'),
                ),
                ElevatedButton(
                  onPressed: () => _sendMessage('6'),
                  child: const Text('수동 모드'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
