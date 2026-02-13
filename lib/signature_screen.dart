import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:signature/signature.dart';
import 'package:url_launcher/url_launcher.dart';

class DigitalSignatureScreen extends StatefulWidget {
  const DigitalSignatureScreen({super.key});

  @override
  State<DigitalSignatureScreen> createState() => _DigitalSignatureScreenState();
}

class _DigitalSignatureScreenState extends State<DigitalSignatureScreen> {
  // Controllers for each Signature widget
  final SignatureController firstPartyController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );
  final SignatureController secondPartyController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );
  final SignatureController notaryController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );
  final SignatureController firstProofController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );
  final SignatureController secondProofController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );
  Future<void> _launchURL() async {
    const url = 'https://snis.versatileitsolution.com/notary?layout=edit';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }
  @override
  void dispose() {
    // Dispose all controllers
    firstPartyController.dispose();
    secondPartyController.dispose();
    notaryController.dispose();
    firstProofController.dispose();
    secondProofController.dispose();
    super.dispose();
  }

  Future<void> _submitSignatures() async {
    try {
      // Export signatures as images (Uint8List)
      final firstPartySignature = await firstPartyController.toPngBytes();
      final secondPartySignature = await secondPartyController.toPngBytes();
      final notarySignature = await notaryController.toPngBytes();
      final firstProofSignature = await firstProofController.toPngBytes();
      final secondProofSignature = await secondProofController.toPngBytes();

      // Validation: Check if any signature is empty
      if (firstPartySignature == null ||
          secondPartySignature == null ||
          notarySignature == null ||
          firstProofSignature == null ||
          secondProofSignature == null) {
        log("Validation failed: One or more signatures are empty.");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("All signatures must be filled!"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Encode signatures to Base64
      final sign1 = base64Encode(firstPartySignature);
      final sign2 = base64Encode(secondPartySignature);
      final sign3 = base64Encode(notarySignature);
      final sign4 = base64Encode(firstProofSignature);
      final sign5 = base64Encode(secondProofSignature);

      // Log the signatures
      log("First Party Signature: $sign1");
      log("Second Party Signature: $sign2");
      log("Notary Signature: $sign3");
      log("First Proof Signature: $sign4");
      log("Second Proof Signature: $sign5");

      // API URL
      const url =
          "https://snis.versatileitsolution.com/Api/signature.php?id=903";

      // API Call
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

      // Log the API response
      log("API Request URL: $url");
      log("API Response Status: ${response.statusCode}");
      log("API Response Body: ${response.body}");

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Signatures submitted successfully!"),
            backgroundColor: Colors.green,
          ),
        );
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
    }
  }

  Widget buildSignatureSection(
      {required String title, required SignatureController controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            title,
            style: const TextStyle(
                color: Colors.black, fontWeight: FontWeight.w700, fontSize: 17),
          ),
        ),
        const SizedBox(height: 10),
        Signature(
          controller: controller,
          height: 150,
          backgroundColor: Colors.white,
        ),
        Container(
          decoration: const BoxDecoration(color: Color(0xFF79542B)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: const Icon(Icons.undo),
                color: Colors.white,
                onPressed: () {
                  setState(() => controller.undo());
                },
                tooltip: 'Undo',
              ),
              IconButton(
                icon: const Icon(Icons.redo),
                color: Colors.white,
                onPressed: () {
                  setState(() => controller.redo());
                },
                tooltip: 'Redo',
              ),
              IconButton(
                icon: const Icon(Icons.clear),
                color: Colors.white,
                onPressed: () {
                  setState(() => controller.clear());
                },
                tooltip: 'Clear',
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Launch the URL when back button is pressed
        _launchURL();
        return false; // Prevent default back action
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF79542B),
          centerTitle: true,
          title: const Text(
            'Digital Signature',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0), // Left and right padding
            child: Padding(
              padding: const EdgeInsets.all(16.0), // Padding for inner content
              child: Column(
                children: [
                  buildSignatureSection(
                    title: "First Party",
                    controller: firstPartyController,
                  ),
                  buildSignatureSection(
                    title: "Second Party",
                    controller: secondPartyController,
                  ),
                  buildSignatureSection(
                    title: "Notary Registrar",
                    controller: notaryController,
                  ),
                  buildSignatureSection(
                    title: "First Proof",
                    controller: firstProofController,
                  ),
                  buildSignatureSection(
                    title: "Second Proof",
                    controller: secondProofController,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: _submitSignatures,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF79542B)),
                        child: const Text(
                          "Submit",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


}
