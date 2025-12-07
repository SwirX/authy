// transfer_page.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '/src/transfer/local/http_qr_scanner.dart';
import 'package:otp_manager/totp.dart';

class LocalTransferPage extends StatefulWidget {
  const LocalTransferPage({super.key});

  @override
  _LocalTransferPageState createState() => _LocalTransferPageState();
}

class _LocalTransferPageState extends State<LocalTransferPage> {
  final TextEditingController _ipController = TextEditingController();
  bool _isLoading = false;
  String? _message;

  Future<void> _transferData(String ip) async {
    setState(() {
      _isLoading = true;
      _message = null;
    });

    final url = Uri.parse('http://$ip:8080/otps.bin');
    final closeUrl = Uri.parse('http://$ip:8080/completed');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = response.bodyBytes;
        await OTPManager().importFromBytes(data);

        setState(() {
          _message = 'Transfer successful!';
        });

        // Notify sender that the transfer is complete.
        http.post(closeUrl);
      } else {
        setState(() {
          _message = 'Failed to transfer: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _message = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onTransferPressed() {
    final ip = _ipController.text.trim();
    if (ip.isEmpty || !_isValidIp(ip)) {
      setState(() {
        _message = 'Please enter a valid IP address.';
      });
      return;
    }
    _transferData(ip);
  }

  bool _isValidIp(String ip) {
    final regex = RegExp(
        r'^(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$');
    return regex.hasMatch(ip);
  }

  void _onScanQrPressed() async {
    final scannedData = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HttpQrScanner()),
    );

    if (scannedData != null && scannedData is String) {
      String ip = scannedData;
      if (scannedData.startsWith('http://') ||
          scannedData.startsWith('https://')) {
        try {
          final uri = Uri.parse(scannedData);
          ip = uri.host;
        } catch (e) {
          setState(() {
            _message = 'Invalid URL scanned.';
          });
          return;
        }
      }

      _ipController.text = ip;
      _transferData(ip);
    }
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Use app bar theme for text color or fallback to textTheme
    final appBarTextColor =
        theme.appBarTheme.foregroundColor ?? theme.textTheme.titleMedium?.color;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Transfer OTPs',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: appBarTextColor,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _ipController,
              decoration: InputDecoration(
                labelText: 'Device IP Address',
                hintText: 'e.g., 192.168.1.100',
                border: const OutlineInputBorder(),
                labelStyle: TextStyle(color: theme.hintColor),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _onTransferPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.onPrimary,
                minimumSize: const Size.fromHeight(50),
              ),
              child: _isLoading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          theme.colorScheme.onPrimary,
                        ),
                        strokeWidth: 2.0,
                      ),
                    )
                  : const Text('Transfer'),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _onScanQrPressed,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan QR Code'),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.onPrimary,
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 16),
            if (_message != null)
              Text(
                _message!,
                style: TextStyle(
                  fontSize: 16,
                  color: _message!.startsWith('Error') ||
                          _message!.startsWith('Failed')
                      ? theme.colorScheme.error
                      : theme.colorScheme.secondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
