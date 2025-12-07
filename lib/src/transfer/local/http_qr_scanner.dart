// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:otp_manager/totp.dart';
import 'package:http/http.dart' as http;

class HttpQrScanner extends StatefulWidget {
  const HttpQrScanner({super.key});

  @override
  State<HttpQrScanner> createState() => _HttpQrScannerState();
}

class _HttpQrScannerState extends State<HttpQrScanner> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'HTTP_QR');
  bool hasScanned = false;

  @override
  void dispose() {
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
        ],
      ),
    );
  }

  Future<void> _processData(Barcode scanData) async {
    final qrText = scanData.rawValue ?? '';
    if (qrText.isNotEmpty) {
      try {
        final response = await http.get(Uri.parse(qrText));
        final bytes = response.bodyBytes;
        await OTPManager().importFromBytes(bytes);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTPs imported successfully!')),
        );
        Navigator.of(context).pop(); // Navigate back after success
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
