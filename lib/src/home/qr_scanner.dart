// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:otp_manager/totp.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  bool hasScanned = false;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.arrow_back,
            color: theme.appBarTheme.foregroundColor,
          ),
        ),
        title: Text(
          "Scan QR Code",
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.appBarTheme.foregroundColor,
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
              onDetect: (barcodeCapture) {
                // Only proceed once
                if (!hasScanned) {
                  setState(() {
                    hasScanned = true;
                  });
                  // Example usage: print the detected raw value
                  final rawValue = barcodeCapture.barcodes.first.rawValue;
                  if (rawValue != null) {
                    print(rawValue);
                    // Optionally, process the result further...
                  }
                }
              },
            ),
          ),
          // Optionally, you could add a modern flat info bar or instructions here.
          Container(
            padding: const EdgeInsets.all(16),
            alignment: Alignment.center,
            child: Text(
              'Align the QR code within the frame to scan',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  // This method is kept if you want to process QR results further.
  void _onQRViewCreated(BarcodeCapture capture) async {
    if (!hasScanned) {
      setState(() {
        hasScanned = true;
      });
      final qrText = capture.barcodes.first.rawValue;
      if (qrText != null) {
        if (qrText.startsWith('http')) {
          final otp = _extractSecretFromQR(qrText);
          if (otp != null) {
            try {
              await OTPManager().addOTP(otp.title, otp.accountName, otp.secret);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('OTP Added Successfully!')),
              );
              Navigator.of(context).pop();
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to Add OTP')),
              );
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Invalid QR Code')),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invalid QR Code')),
          );
        }
      }
    }
  }

  OTPEntry? _extractSecretFromQR(String qrText) {
    final uri = Uri.tryParse(qrText);
    if (uri != null && uri.queryParameters.containsKey('secret')) {
      final secret = uri.queryParameters['secret'];
      final issuer = uri.queryParameters['issuer'] ?? 'Unknown';
      final period = uri.queryParameters['period'] ?? '30';
      final displayName = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.last.split(":").last
          : issuer;

      return OTPEntry(issuer, displayName, secret!, period: int.parse(period));
    } else if (qrText.startsWith('otpauth://')) {
      final parts = qrText.split(':');
      if (parts.length >= 3) {
        final title = parts[1].split('=')[1];
        final accountName = parts[2].split('=')[1];
        final secret = parts[3].split('=')[1];
        final period = parts.length > 4 ? parts[4].split('=')[1] : '30';
        return OTPEntry(title, accountName, secret, period: int.parse(period));
      }
    }
    return null;
  }
}
