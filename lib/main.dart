//
//
//
//
//
//
//
//
//
//
//
// import 'dart:async';
// import 'dart:convert';
// import 'dart:developer';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:notaryapp/signature_screen.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:signature/signature.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:video_player/video_player.dart';
// import 'package:flutter_inappwebview/flutter_inappwebview.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:open_file/open_file.dart';
// import 'package:http/http.dart' as http;
// import 'package:webview_flutter/webview_flutter.dart';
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
//       // theme: ThemeData(scaffoldBackgroundColor: Colors.black),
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
//     _controller = VideoPlayerController.asset('assets/images/splash.mp4')
//       ..initialize().then((_) {
//         setState(() {});
//         _controller.play();
//       });
//
//     // Simulate loading for 1 second and navigate to the next screen
//     Future.delayed(const Duration(seconds: 6), () {
//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute(builder: (context) => const WebviewDownloadTest()),
//       );
//     });
//
//     _controller.addListener(() {
//       if (_controller.value.position == _controller.value.duration) {
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(builder: (context) => const WebviewDownloadTest()),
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
//             : Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   // CircularProgressIndicator(color: Colors.green),
//                   SizedBox(height: 20),
//                   Center(
//                     child: Image.asset(
//                       'assets/images/gif.gif',
//                       width: 60,
//                       height: 60, // Set your desired height
//                       fit: BoxFit.contain,
//                     ),
//                   ),
//                 ],
//               ),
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
//   bool showbutton = false;
//   String? lastLoadedUrl;
//   bool isFormFilled = false;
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
//                   webviewJavaScriptHandlers(controller, context);
//                 },
//                 onLoadStart: (controller, url) {
//                   setState(() {
//                     isLoading = true;
//                   });
//                 },
//                 onLoadStop: (controller, url) async {
//                   setState(() {
//                     isLoading = false;
//                   });
//
//                   if (url != null) {
//                     print("Current URL: ${url.toString()}");
//                   }
//
//                   // Inject JavaScript to listen for the button click
//                   controller.evaluateJavascript(
//                     source: """
//     document.querySelector('#signature').addEventListener('click', function() {
//       // Check if the form fields are filled
//       var formFieldsFilled = true;
//       var formElements = document.querySelectorAll('input, select, textarea');
//
//       formElements.forEach(function(element) {
//         if (element.value.trim() === '') {
//           formFieldsFilled = false;
//         }
//       });
//
//       if (formFieldsFilled) {
//         window.flutter_inappwebview.callHandler('navigateToNextPage');
//       } else {
//         alert('Please fill all the required fields');
//       }
//     });
//   """,
//                   );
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
//                 Center(
//                   child: Image.asset(
//                     'assets/images/gif.gif',
//                     width: 60,
//                     height: 60,
//                     fit: BoxFit.contain,
//                   ),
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
//     }
//     return true;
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
//     controller.addJavaScriptHandler(
//       handlerName: 'blobToBinaryHandler',
//       callback: (data) async {
//         if (data.isNotEmpty) {
//           final String byteString = data[0];
//           final String receivedMimeType = data[1];
//           final String extension = _mapMimeTypeToExtension(receivedMimeType);
//
//           if (byteString.isNotEmpty && extension.isNotEmpty) {
//             await _saveAndOpenFile(byteString,
//                 'downloaded_file_${DateTime.now().microsecondsSinceEpoch}.$extension');
//           } else {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text('Invalid binary data or MIME type.')),
//             );
//           }
//         }
//       },
//     );
//     controller.addJavaScriptHandler(
//       handlerName: 'navigateToNextPage',
//       callback: (data) async {
//         // Get the current URL
//         final currentUrl = await webViewController?.getUrl();
//         print(
//             "Button clicked! Current URL: $currentUrl"); // Print the URL to the console
//
//         // Navigate to the next page
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(builder: (context) => DigitalSignatureScreen()),
//         );
//       },
//     );
//   }
//
//   String _mapMimeTypeToExtension(String mimeType) {
//     if (mimeType == 'application/vnd.ms-excel') return 'xls';
//     if (mimeType == 'application/pdf') return 'pdf';
//     if (mimeType == 'image/jpeg') return 'jpg';
//     if (mimeType == 'text/plain') return 'txt';
//     return 'xls';
//   }
//
//   Future<void> _saveAndOpenFile(String byteString, String fileName) async {
//     try {
//       Directory? directory = Directory('/storage/emulated/0/Download');
//       if (!await directory.exists()) {
//         directory = await getExternalStorageDirectory();
//       }
//
//       if (directory != null) {
//         String filePath = '${directory.path}/$fileName';
//         File file = File(filePath);
//         await file.writeAsBytes(base64Decode(byteString));
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('File saved: $filePath')),
//         );
//
//         OpenResult result = await OpenFile.open(filePath);
//         if (result.type != ResultType.done) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('Could not open file')),
//           );
//         }
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e')),
//       );
//     }
//   }
// }
//
// ///sIGNATURE
//
// class DigitalSignatureScreen extends StatefulWidget {
//   const DigitalSignatureScreen({super.key});
//
//   @override
//   State<DigitalSignatureScreen> createState() => _DigitalSignatureScreenState();
// }
//
// class _DigitalSignatureScreenState extends State<DigitalSignatureScreen> {
//   bool _isSubmitting = false;
//   bool _showWebView = false; // Control WebView visibility
//   late InAppWebViewController _webViewController;
//
//   // Signature controllers (unchanged)
//   final SignatureController firstPartyController = SignatureController(
//     penStrokeWidth: 1,
//     penColor: Colors.black,
//     exportBackgroundColor: Colors.grey,
//   );
//   final SignatureController secondPartyController = SignatureController(
//     penStrokeWidth: 1,
//     penColor: Colors.black,
//     exportBackgroundColor: Colors.grey,
//   );
//   final SignatureController notaryController = SignatureController(
//     penStrokeWidth: 1,
//     penColor: Colors.black,
//     exportBackgroundColor: Colors.grey,
//   );
//   final SignatureController firstProofController = SignatureController(
//     penStrokeWidth: 1,
//     penColor: Colors.black,
//     exportBackgroundColor: Colors.grey,
//   );
//   final SignatureController secondProofController = SignatureController(
//     penStrokeWidth: 1,
//     penColor: Colors.black,
//     exportBackgroundColor: Colors.grey,
//   );
//
//   @override
//   void dispose() {
//     // Dispose controllers
//     firstPartyController.dispose();
//     secondPartyController.dispose();
//     notaryController.dispose();
//     firstProofController.dispose();
//     secondProofController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _submitSignatures() async {
//     setState(() {
//       _isSubmitting = true; // Disable the button
//     });
//
//     try {
//       // Export and encode signatures (unchanged)
//       final firstPartySignature = await firstPartyController.toPngBytes();
//       final secondPartySignature = await secondPartyController.toPngBytes();
//       final notarySignature = await notaryController.toPngBytes();
//       final firstProofSignature = await firstProofController.toPngBytes();
//       final secondProofSignature = await secondProofController.toPngBytes();
//
//       if (firstPartySignature == null ||
//           secondPartySignature == null ||
//           notarySignature == null ||
//           firstProofSignature == null ||
//           secondProofSignature == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("All signatures must be filled!"),
//             backgroundColor: Colors.red,
//           ),
//         );
//         setState(() {
//           _isSubmitting = false; // Re-enable the button
//         });
//         return;
//       }
//
//       final sign1 = base64Encode(firstPartySignature);
//       final sign2 = base64Encode(secondPartySignature);
//       final sign3 = base64Encode(notarySignature);
//       final sign4 = base64Encode(firstProofSignature);
//       final sign5 = base64Encode(secondProofSignature);
//
//       const url = "https://snis.versatileitsolution.com/Api/signature.php?id=8";
//
//       final response = await http.post(
//         Uri.parse(url),
//         body: {
//           'sign1': sign1,
//           'sign2': sign2,
//           'sign3': sign3,
//           'sign4': sign4,
//           'sign5': sign5,
//         },
//       );
//
//       if (response.statusCode == 200) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Signatures submitted successfully!"),
//             backgroundColor: Colors.green,
//           ),
//         );
//
//         // Show WebView after successful submission
//         setState(() {
//           _showWebView = true;
//         });
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               "Failed to submit signatures. Error: ${response.statusCode}",
//             ),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (e) {
//       log("Error submitting signatures: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("An error occurred while submitting signatures."),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       setState(() {
//         _isSubmitting = false; // Re-enable the button
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         if (_showWebView) {
//           // If WebView is already showing, keep it open and return to the same URL
//           setState(() {
//             _showWebView =
//                 false; // Hide the WebView on back press to return to the form
//           });
//           return false; // Prevent default back navigation behavior
//         }
//         return true; // Allow default back navigation behavior when WebView is not shown
//       },
//       child: Scaffold(
//         body: _showWebView
//             ? InAppWebView(
//                 initialUrlRequest: URLRequest(
//                   url: WebUri("http://snis.versatileitsolution.com/notary"),
//                 ),
//                 onWebViewCreated: (controller) {
//                   _webViewController = controller;
//                 },
//                 onLoadError: (controller, url, code, message) {
//                   // Show error message if webpage fails to load
//                   setState(() {
//                     _showWebView = false; // Stop showing WebView
//                   });
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Webpage not available: $message')),
//                   );
//                 },
//                 onLoadHttpError: (controller, url, statusCode, description) {
//                   // Show error message if HTTP error occurs
//                   setState(() {
//                     _showWebView = false; // Stop showing WebView
//                   });
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                         content:
//                             Text('HTTP Error: $statusCode - $description')),
//                   );
//                 },
//               )
//             : SafeArea(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.symmetric(
//                       horizontal:
//                           28.0), // Padding applied to both left and right
//                   child: Column(
//                     children: [
//                       buildSignatureSection(
//                         title: "First Witness Signatures",
//                         controller: firstPartyController,
//                       ),
//                       buildSignatureSection(
//                         title: "Second Witness Signatures",
//                         controller: secondPartyController,
//                       ),
//                       buildSignatureSection(
//                         title: "Notary Witness Signatures",
//                         controller: notaryController,
//                       ),
//                       buildSignatureSection(
//                         title: "First Proof Witness",
//                         controller: firstProofController,
//                       ),
//                       buildSignatureSection(
//                         title: "Second Proof Witness",
//                         controller: secondProofController,
//                       ),
//                       const SizedBox(height: 20),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           SizedBox(
//                             width: 200,
//                             child: ElevatedButton(
//                               onPressed:
//                                   _isSubmitting ? null : _submitSignatures,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: const Color(0xFF482C2C),
//                                 padding:
//                                     const EdgeInsets.symmetric(vertical: 15),
//                               ),
//                               child: _isSubmitting
//                                   ? const CircularProgressIndicator(
//                                       color: Colors.white,
//                                     )
//                                   : const Text(
//                                       "Submit",
//                                       style: TextStyle(color: Colors.white),
//                                     ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 20),
//                     ],
//                   ),
//                 ),
//               ),
//       ),
//     );
//   }
//
//   Widget buildSignatureSection({
//     required String title,
//     required SignatureController controller,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Center(
//           child: Text(
//             title,
//             style: const TextStyle(
//               color: Colors.black,
//               fontWeight: FontWeight.w700,
//               fontSize: 17,
//             ),
//           ),
//         ),
//         const SizedBox(height: 10),
//         Signature(
//           controller: controller,
//           height: 150,
//           backgroundColor: const Color(0xFFEBDFB0),
//         ),
//         Container(
//           decoration: const BoxDecoration(color: Color(0xFF482C2C)),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               IconButton(
//                 icon: const Icon(Icons.undo),
//                 color: Colors.white,
//                 onPressed: () {
//                   setState(() => controller.undo());
//                 },
//               ),
//               IconButton(
//                 icon: const Icon(Icons.redo),
//                 color: Colors.white,
//                 onPressed: () {
//                   setState(() => controller.redo());
//                 },
//               ),
//               IconButton(
//                 icon: const Icon(Icons.clear),
//                 color: Colors.white,
//                 onPressed: () {
//                   setState(() => controller.clear());
//                 },
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 10),
//       ],
//     );
//   }
// }

///Id Wala code hai jo pass ho raha hai ok Comment wala

import 'dart:convert';
import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:notaryapp/signature_screen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:signature/signature.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Permission.camera.request();
  await Permission.microphone.request();
  await Permission.storage.request();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // theme: ThemeData(scaffoldBackgroundColor: Colors.black),
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/images/SPLASH.mp4')
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
      });

    // Simulate loading for 1 second and navigate to the next screen
    Future.delayed(const Duration(seconds: 6), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const WebviewDownloadTest()),
      );
    });

    _controller.addListener(() {
      if (_controller.value.position == _controller.value.duration) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const WebviewDownloadTest()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _controller.value.isInitialized
            ? SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller.value.size.width,
                    height: _controller.value.size.height,
                    child: VideoPlayer(_controller),
                  ),
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // CircularProgressIndicator(color: Colors.green),
                  SizedBox(height: 20),
                  Center(
                    child: Image.asset(
                      'assets/images/gif.gif',
                      width: 60,
                      height: 60, // Set your desired height
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class WebviewDownloadTest extends StatefulWidget {
  const WebviewDownloadTest({Key? key}) : super(key: key);

  @override
  State<WebviewDownloadTest> createState() => _WebviewDownloadTestState();
}

class _WebviewDownloadTestState extends State<WebviewDownloadTest> {
  InAppWebViewController? webViewController;
  bool isLoading = true;
  bool showbutton = false;
  String? lastLoadedUrl;
  bool isFormFilled = false;
  bool hasSubmitted = false; // Flag to track if the form is submitted

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
          body: Stack(
            children: [
              InAppWebView(
                initialUrlRequest: URLRequest(
                  url: WebUri('https://snis.versatileitsolution.com/'),
                ),
                initialSettings: InAppWebViewSettings(
                  cacheEnabled: true,
                  cacheMode: CacheMode.LOAD_CACHE_ELSE_NETWORK,
                ),
                onWebViewCreated: (InAppWebViewController controller) {
                  webViewController = controller;
                  webviewJavaScriptHandlers(controller, context);
                },
                onLoadStart: (controller, url) {
                  // await _clearCache(controller);
                  if (hasSubmitted) {
                    // Prevent the URL from reloading after submission
                    controller.stopLoading();
                    setState(() {
                      isLoading = false;
                    });
                    return;
                  }
                  setState(() {
                    isLoading = true;
                  });
                },
                onLoadStop: (controller, url) async {
                  setState(() => isLoading = false);

                  if (url == null) return;

                  print("Current URL: ${url.toString()}");

                  // Inject JavaScript to handle button click every time the page loads
                  controller.evaluateJavascript(source: """
    // Remove any existing event listeners to avoid duplicates
    document.querySelectorAll('.btn.authentication').forEach(button => {
      button.removeEventListener('click', handleButtonClick);
    });

    // Define the click handler function
    function handleButtonClick() {
      var idValue = this.id; // Get the button's ID
           console.log('Button IDdfdfdsfsd:', idValue); // Log the ID to the console

      // Pass the ID to Flutter
      window.flutter_inappwebview.callHandler('saveIdAndNavigate', { id: idValue });

      // Navigate to the digital signature page
      window.location.href = 'https://snis.versatileitsolution.com/signature?id=' + idValue;
    }

    // Reattach the event listener for all buttons
    document.querySelectorAll('.btn.authentication').forEach(button => {
      button.addEventListener('click', handleButtonClick);
    });
  """);
                  // Register the JavaScript handler for Flutter communication
                  controller.addJavaScriptHandler(
                    handlerName: 'saveIdAndNavigate',
                    callback: (args) async {
                      if (args.isNotEmpty && args[0]['id'] != null) {
                        String id = args[0]['id'];
                        print("Button ID: $id");

                        // Save the ID to SharedPreferences
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('id', id);
                        print("ID saved to SharedPreferences");

                        // Smooth navigation to DigitalSignatureScreen with animation
                        Navigator.of(context).push(
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) {
                              return DigitalSignatureScreen(id: id);
                            },
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              const begin = Offset(1.0, 0.0);
                              const end = Offset.zero;
                              const curve = Curves.easeInOut;

                              var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                              var offsetAnimation = animation.drive(tween);

                              return SlideTransition(position: offsetAnimation, child: child);
                            },
                          ),
                        );
                      }
                    },
                  );
                },

                onDownloadStartRequest: (controller, url) async {
                  await controller.evaluateJavascript(
                    source: blobToBinaryJsCode.replaceAll(
                      "blobUrlPlaceholder",
                      url.url.toString(),
                    ),
                  );
                },
              ),
              if (isLoading)
                Center(
                  child: Image.asset(
                    'assets/images/gif.gif',
                    width: 60,
                    height: 60,
                    fit: BoxFit.contain,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (await webViewController?.canGoBack() ?? false) {
      webViewController?.goBack();
      return false;
    }
    return true;
  }

  final String blobToBinaryJsCode = r"""
var xhr = new XMLHttpRequest();
var blobUrl = "blobUrlPlaceholder";
xhr.open('GET', blobUrl, true);
xhr.responseType = 'blob';
xhr.onload = function(e) {
    if (this.status == 200) {
        var blob = this.response;
        var reader = new FileReader();
        reader.readAsArrayBuffer(blob);
        reader.onloadend = function() {
            var binary = '';
            var bytes = new Uint8Array(reader.result);
            var len = bytes.byteLength;
            for (var i = 0; i < len; i++) {
                binary += String.fromCharCode(bytes[i]);
            }
            var base64data = btoa(binary);
            window.flutter_inappwebview.callHandler('blobToBinaryHandler', base64data, 'application/pdf');
        };
    }
};
xhr.send();
""";

  void webviewJavaScriptHandlers(
      InAppWebViewController controller, BuildContext context) {
    // JavaScript handler for blob to binary conversion and saving the file
    controller.addJavaScriptHandler(
      handlerName: 'blobToBinaryHandler',
      callback: (data) async {
        if (data.isNotEmpty) {
          final String byteString = data[0];
          final String receivedMimeType = data[1];
          final String extension = _mapMimeTypeToExtension(receivedMimeType);

          if (byteString.isNotEmpty && extension == 'pdf') {
            await _saveAndOpenFile(
              byteString,
              'downloaded_file_${DateTime.now().microsecondsSinceEpoch}.pdf',
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Invalid binary data or not a PDF file.')),
            );
          }
        }
      },
    );

    // JavaScript handler for navigation to the next page
    controller.addJavaScriptHandler(
      handlerName: 'navigateToNextPage',
      callback: (data) async {
        // Get the current URL
        final currentUrl = await controller.getUrl();
        print("Button clicked! Current URL: $currentUrl");

        // Retrieve the randomId from SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        final id = prefs.getString('randomid') ?? 'No ID Found';

        // Navigate to the next page, passing the randomId
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => DigitalSignatureScreen(id: id),
          ),
        );
        // hasSubmitted = false;
        // await prefs.remove('randomid');
      },
    );

    // JavaScript handler to save the random ID to SharedPreferences and navigate
    controller.addJavaScriptHandler(
      handlerName: 'saveRandomId',
      callback: (data) async {
        if (data.isNotEmpty) {
          final String id = data[0];
          print("Random ID received: $id");

          // Save the randomId to SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('randomid', id);
          print("Random ID saved to SharedPreferences: $id");
          hasSubmitted = true; // Mark as submitted

          // Navigate to the next page, passing the saved randomId
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => DigitalSignatureScreen(id: id),
            ),
          );
        }
      },
    );

    // Additional handler for form validation and button click handling
    controller.addJavaScriptHandler(
      handlerName: 'validateAndNavigate',
      callback: (data) async {
        final bool isValid = data.isNotEmpty && data[0] == true;

        if (isValid) {
          print("Form validated successfully, navigating to the next page.");

          // Retrieve the randomId from SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          final id = prefs.getString('randomid') ?? 'No ID Found';

          // Navigate to the next page, passing the randomId
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => DigitalSignatureScreen(id: id),
            ),
          );
        } else {
          print("Form validation failed.");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Please fill in all required fields.')),
          );
        }
      },
    );

    controller.addJavaScriptHandler(
      handlerName: 'navigateBackToWebviewDownloadTest',
      callback: (data) async {
        // After navigating back from the DigitalSignatureScreen, navigate to WebviewDownloadTest
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => WebviewDownloadTest(),
          ),
        );
      },
    );
  }

  String _mapMimeTypeToExtension(String mimeType) {
    if (mimeType == 'application/pdf') return 'pdf';
    if (mimeType == 'application/vnd.ms-excel') return 'xls';
    if (mimeType == 'image/jpeg') return 'jpg';
    if (mimeType == 'text/plain') return 'txt';
    return 'pdf'; // Default to PDF
  }

  Future<void> _saveAndOpenFile(String byteString, String fileName) async {
    try {
      Directory? directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists()) {
        directory = await getExternalStorageDirectory();
      }

      if (directory != null) {
        String filePath = '${directory.path}/$fileName';
        File file = File(filePath);
        await file.writeAsBytes(base64Decode(byteString));

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF File saved: $filePath')),
        );

        OpenResult result = await OpenFile.open(filePath);
        if (result.type != ResultType.done) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open file')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}

///sIGNATURE

class DigitalSignatureScreen extends StatefulWidget {
  final String id;
  const DigitalSignatureScreen({super.key, required this.id});

  @override
  State<DigitalSignatureScreen> createState() => _DigitalSignatureScreenState();
}

class _DigitalSignatureScreenState extends State<DigitalSignatureScreen> {
  bool _isSubmitting = false;
  bool _showWebView = false;
  late InAppWebViewController _webViewController;

  // Signature controllers
  final SignatureController firstPartyController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportBackgroundColor: Colors.grey,
  );
  final SignatureController secondPartyController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportBackgroundColor: Colors.grey,
  );
  final SignatureController notaryController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportBackgroundColor: Colors.grey,
  );
  final SignatureController firstProofController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportBackgroundColor: Colors.grey,
  );
  final SignatureController secondProofController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportBackgroundColor: Colors.grey,
  );

  @override
  void dispose() {
    firstPartyController.dispose();
    secondPartyController.dispose();
    notaryController.dispose();
    firstProofController.dispose();
    secondProofController.dispose();
    super.dispose();
  }

  Future<void> _submitSignatures() async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      // Retrieve the randomId from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getString('id') ?? 'No ID Found';
      print("ID saved : $id");

      // Check if the randomId is valid
      if (id == 'No ID Found') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Random ID not found!"),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isSubmitting = false;
        });
        return;
      }

      final firstPartySignature = await firstPartyController.toPngBytes();
      final secondPartySignature = await secondPartyController.toPngBytes();
      final notarySignature = await notaryController.toPngBytes();
      final firstProofSignature = await firstProofController.toPngBytes();
      final secondProofSignature = await secondProofController.toPngBytes();

      if (firstPartySignature == null ||
          secondPartySignature == null ||
          notarySignature == null ||
          firstProofSignature == null ||
          secondProofSignature == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("All signatures must be filled!"),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isSubmitting = false;
        });
        return;
      }

      final sign1 = base64Encode(firstPartySignature);
      final sign2 = base64Encode(secondPartySignature);
      final sign3 = base64Encode(notarySignature);
      final sign4 = base64Encode(firstProofSignature);
      final sign5 = base64Encode(secondProofSignature);

      final url =
          "https://snis.versatileitsolution.com/Api/signature.php?id=$id";
      print("Complete URL: $url");
      final response = await http.post(
        Uri.parse(url),
        body: {
          'sign1': sign1,
          'sign2': sign2,
          'sign3': sign3,
          'sign4': sign4,
          'sign5': sign5,
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Signatures submitted successfully!"),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          _showWebView = true;
        });
        // Navigator.pop(context, true); // Return true on successful submission
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Failed to submit signatures. Error: ${response.statusCode}",
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      log("Error submitting signatures: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("An error occurred while submitting signatures."),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_showWebView) {
          // Check if the WebView can go back
          bool canGoBack = await _webViewController.canGoBack();
          if (canGoBack) {
            // If the WebView has a history, go back to the previous page in the WebView
            _webViewController.goBack();
            return false; // Don't pop the current screen
          } else {
            // If the WebView doesn't have any history, allow normal back navigation
            setState(() {
              _showWebView = false;
            });
            return true; // Pop the current screen
          }
        }
        return true; // Default back behavior (close the current screen)
      },
      child: Scaffold(
        body: _showWebView
            ? InAppWebView(
                initialUrlRequest: URLRequest(
                  url: WebUri("http://snis.versatileitsolution.com/notary"),
                ),
                onWebViewCreated: (controller) {
                  _webViewController = controller;
                },
                onLoadError: (controller, url, code, message) {
                  setState(() {
                    _showWebView = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Webpage not available: $message')),
                  );
                },
                onLoadHttpError: (controller, url, statusCode, description) {
                  setState(() {
                    _showWebView = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text('HTTP Error: $statusCode - $description')),
                  );
                },
              )
            : SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28.0),
                  child: Column(
                    children: [
                      buildSignatureSection(
                        title: "First Party Signature",
                        controller: firstPartyController,
                      ),
                      buildSignatureSection(
                        title: "Second Party Signature",
                        controller: secondPartyController,
                      ),
                      buildSignatureSection(
                        title: "Notary Witness Signature",
                        controller: notaryController,
                      ),
                      buildSignatureSection(
                        title: "First Witness Signature",
                        controller: firstProofController,
                      ),
                      buildSignatureSection(
                        title: "Second Witness Signature",
                        controller: secondProofController,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 200,
                            child: ElevatedButton(
                              onPressed:
                                  _isSubmitting ? null : _submitSignatures,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF482C2C),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 15),
                              ),
                              child: _isSubmitting
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const Text(
                                      "Submit",
                                      style: TextStyle(color: Colors.white),
                                    ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget buildSignatureSection({
    required String title,
    required SignatureController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Signature(
          controller: controller,
          height: 150,
          backgroundColor: const Color(0xFFEBDFB0),
        ),
        Container(
          decoration: const BoxDecoration(color: Color(0xFF482C2C)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: const Icon(Icons.undo),
                color: Colors.white,
                onPressed: () {
                  setState(() => controller.undo());
                },
              ),
              IconButton(
                icon: const Icon(Icons.redo),
                color: Colors.white,
                onPressed: () {
                  setState(() => controller.redo());
                },
              ),
              IconButton(
                icon: const Icon(Icons.clear),
                color: Colors.white,
                onPressed: () {
                  setState(() => controller.clear());
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
