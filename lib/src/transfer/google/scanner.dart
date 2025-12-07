// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '/src/transfer/google/google_auth.dart';

class GoogleQrScanner extends StatefulWidget {
  const GoogleQrScanner({super.key});

  @override
  State<GoogleQrScanner> createState() => _GoogleQrScannerState();
}

class _GoogleQrScannerState extends State<GoogleQrScanner> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'GA_QR');
  bool hasScanned = false;
  final TextEditingController gAuthUrlController = TextEditingController();

  @override
  void dispose() {
    gAuthUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appBarTextColor =
        theme.appBarTheme.foregroundColor ?? theme.textTheme.titleMedium?.color;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.arrow_back,
            color: appBarTextColor,
          ),
        ),
        title: Text(
          "Scan QR Code",
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: appBarTextColor,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            flex: 5,
            child: MobileScanner(
              key: qrKey,
              onDetect: (result) async {
                if (!hasScanned) {
                  setState(() => hasScanned = true);
                  await _processData(result.barcodes.first);
                }
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: gAuthUrlController,
              decoration: InputDecoration(
                labelText: "Enter URL to process",
                labelStyle: TextStyle(color: theme.hintColor),
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
              onSubmitted: (value) async {
                if (value.isNotEmpty) {
                  await _processUrl(Uri.parse(value));
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processData(Barcode scanData) async {
    final qrText = scanData.rawValue ?? '';
    if (qrText.isNotEmpty) {
      try {
        await GoogleAuthImport(Uri.parse(qrText)).process();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Transferred Codes from Google Authenticator Successfully!'),
          ),
        );
        Navigator.of(context).pop(); // Navigate back after success
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _processUrl(Uri url) async {
    try {
      await GoogleAuthImport(url).process();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Processed URL Successfully!'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid URL:\n$e')),
      );
    }
  }
}
