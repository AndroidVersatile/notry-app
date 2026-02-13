// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:video_player/video_player.dart';
// import 'package:flutter_inappwebview/flutter_inappwebview.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:open_file/open_file.dart';
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Permission.camera.request();
//   await Permission.microphone.request();
//   await Permission.storage.request();
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         scaffoldBackgroundColor: Colors.black,
//       ),
//       home: SplashScreen(),
//     );
//   }
// }
//
// class SplashScreen extends StatefulWidget {
//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen> {
//   late VideoPlayerController _controller;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _controller = VideoPlayerController.asset('assets/images/ESESPLASH.mp4')
//       ..initialize().then((_) {
//         setState(() {});
//         _controller.play();
//       });
//
//     _controller.addListener(() {
//       if (_controller.value.position == _controller.value.duration) {
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(
//             builder: (context) => const WebviewDownloadTest(),
//           ),
//         );
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Center(
//         child: _controller.value.isInitialized
//             ? SizedBox.expand(
//                 child: FittedBox(
//                   fit: BoxFit.cover,
//                   child: SizedBox(
//                     width: _controller.value.size.width,
//                     height: _controller.value.size.height,
//                     child: VideoPlayer(_controller),
//                   ),
//                 ),
//               )
//             : const CircularProgressIndicator(color: Colors.white),
//       ),
//     );
//   }
// }
//
// class WebviewDownloadTest extends StatefulWidget {
//   const WebviewDownloadTest({Key? key}) : super(key: key);
//
//   @override
//   State<WebviewDownloadTest> createState() => _WebviewDownloadTestState();
// }
//
// class _WebviewDownloadTestState extends State<WebviewDownloadTest> {
//   InAppWebViewController? webViewController;
//   bool isLoading = true;
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: WillPopScope(
//         onWillPop: _onWillPop,
//         child: Scaffold(
//           body: Stack(
//             children: [
//               InAppWebView(
//                 initialUrlRequest: URLRequest(
//                   url: WebUri('https://snis.versatileitsolution.com/'),
//                 ),
//                 onWebViewCreated: (InAppWebViewController controller) {
//                   webViewController = controller;
//
//                   webviewJavaScriptHandlers(controller, context);
//                 },
//                 onLoadStart: (controller, url) {
//                   setState(() {
//                     isLoading = true;
//                   });
//                 },
//                 onLoadStop: (controller, url) {
//                   setState(() {
//                     isLoading = false;
//                   });
//                 },
//                 onDownloadStartRequest: (controller, url) async {
//                   await controller.evaluateJavascript(
//                     source: blobToBinaryJsCode.replaceAll(
//                       "blobUrlPlaceholder",
//                       url.url.toString(),
//                     ),
//                   );
//                 },
//               ),
//               if (isLoading)
//                 const Center(
//                   child: CircularProgressIndicator(color: Colors.blue),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<bool> _onWillPop() async {
//     if (await webViewController?.canGoBack() ?? false) {
//       webViewController?.goBack();
//       return false;
//     } else {
//       return true;
//     }
//   }
//
//   final String blobToBinaryJsCode = r"""
//     var xhr = new XMLHttpRequest();
//     var blobUrl = "blobUrlPlaceholder";
//     xhr.open('GET', blobUrl, true);
//     xhr.responseType = 'blob';
//     xhr.onload = function(e) {
//         if (this.status == 200) {
//             var blob = this.response;
//             var reader = new FileReader();
//             reader.readAsArrayBuffer(blob);
//             reader.onloadend = function() {
//                 var binary = '';
//                 var bytes = new Uint8Array(reader.result);
//                 var len = bytes.byteLength;
//                 for (var i = 0; i < len; i++) {
//                     binary += String.fromCharCode(bytes[i]);
//                 }
//                 var base64data = btoa(binary);
//                 window.flutter_inappwebview.callHandler('blobToBinaryHandler', base64data, 'application/vnd.ms-excel');
//             };
//         }
//     };
//     xhr.send();
//     """;
//
//   void webviewJavaScriptHandlers(
//       InAppWebViewController controller, BuildContext context) {
//     const String webViewHandlerName = 'blobToBinaryHandler';
//
//     controller.addJavaScriptHandler(
//       handlerName: webViewHandlerName,
//       callback: (data) async {
//         if (data.isNotEmpty) {
//           final String byteString = data[0];
//           final String receivedMimeType = data[1];
//           final String yourExtension =
//               _mapMimeTypeToYourExtension(receivedMimeType);
//
//           if (byteString.isNotEmpty && yourExtension.isNotEmpty) {
//             await _createFileFromBytes(byteString,
//                 'downloaded_file_${DateTime.now().microsecondsSinceEpoch}.$yourExtension');
//           } else {
//             ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(content: Text('Invalid binary data or MIME type.')));
//           }
//         }
//       },
//     );
//   }
//
//   String _mapMimeTypeToYourExtension(String mimeType) {
//     if (mimeType == 'application/vnd.ms-excel' ||
//         mimeType == 'application/x-excel' ||
//         mimeType == 'application/x-msexcel') {
//       return 'xls';
//     }
//     if (mimeType == 'application/pdf') return 'pdf';
//     if (mimeType == 'image/jpeg') return 'jpg';
//     if (mimeType == 'text/plain') return 'txt';
//     return 'xls';
//   }
//
//   Future<void> _createFileFromBytes(String byteString, String fileName) async {
//     try {
//       await _requestPermissions();
//       Directory? directory = Directory('/storage/emulated/0/Download');
//       if (!await directory.exists()) {
//         directory = await getExternalStorageDirectory();
//       }
//
//       if (directory != null) {
//         // Append the current timestamp to the file name
//         String timestamp =
//             DateTime.now().toIso8601String().replaceAll(':', '-');
//         String filePath = '${directory.path}/$timestamp-$fileName';
//
//         print('Saving file to: $filePath');
//
//         // Decode the base64 string into bytes
//         List<int> bytes = base64Decode(byteString);
//
//         // Save the file
//         File savedFile = File(filePath);
//         await savedFile.writeAsBytes(bytes);
//
//         // Notify the user and attempt to open the file
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('File saved to: $filePath')),
//         );
//
//         OpenResult result = await OpenFile.open(filePath);
//         if (result.type != ResultType.done) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('Could not open file')),
//           );
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Could not get directory path')),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error saving file: $e')),
//       );
//     }
//   }
//
//   Future<void> _requestPermissions() async {
//     if (await Permission.storage.isGranted ||
//         await Permission.manageExternalStorage.isGranted) {
//     } else {
//       if (await Permission.storage.request().isGranted ||
//           await Permission.manageExternalStorage.request().isGranted) {
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Storage permission denied')),
//         );
//       }
//     }
//   }
// }