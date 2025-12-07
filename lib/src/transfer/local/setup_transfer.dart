// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:otp_manager/totp.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'server.dart';

class FileServerSetupPage extends StatefulWidget {
  const FileServerSetupPage({super.key, required this.settingsContext});

  final BuildContext settingsContext;

  @override
  // ignore: library_private_types_in_public_api
  _FileServerSetupPageState createState() => _FileServerSetupPageState();
}

class _FileServerSetupPageState extends State<FileServerSetupPage> {
  final FileServer _fileServer = FileServer();
  String? _serverIp;
  bool _serverRunning = false;
  String? _filePath;

  @override
  void initState() {
    super.initState();
    _setupFilePath();
    _fileServer.statusStream.listen((isRunning) {
      setState(() {
        _serverRunning = isRunning;
        if (!isRunning) {
          _serverIp = null; // Clear IP when server stops
        }
      });
    });
    _fileServer.completionStream.listen((isComplete) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(widget.settingsContext).showSnackBar(
        const SnackBar(
          content:
              Text('Transfer Complete!'),
        ),
      );
    });
  }

  Future<void> _setupFilePath() async {
    final directory = await Directory(
            "${(await getApplicationDocumentsDirectory()).path}/exports")
        .create();
    setState(() {
      _filePath = '${directory.path}/otps.bin';
    });

    await OTPManager().exportAllToFile(_filePath!);
  }

  Future<void> _startServer() async {
    if (_filePath == null) return;

    await _fileServer.start(_filePath!);
    final ip = _fileServer.ipAddress;

    setState(() {
      _serverIp = ip;
      _serverRunning = true;
    });
  }

  @override
  void dispose() {
    _fileServer.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Transfer Setup'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_serverRunning) ...[
              ElevatedButton(
                onPressed: _startServer,
                child: const Text('Start Transfer Server'),
              ),
            ] else ...[
              Text(
                'Server running at: http://$_serverIp:8080/otps.bin',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Instructions:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                  '1. On the other device, open the transfer page and enter the IP address above.\n',
                  style: TextStyle(fontSize: 22)),
              const Text(
                  '2. Click on the "Transfer" button to initiate the data transfer.\n',
                  style: TextStyle(fontSize: 22)),
              const Text(
                  '3. Alternatively, scan the QR code below to directly access the transfer URL.',
                  style: TextStyle(fontSize: 22)),
              const SizedBox(height: 16),
              Center(
                child: QrImageView(
                  data: 'http://$_serverIp:8080/otps.bin',
                  size: 200,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _fileServer.stop();
                },
                child: const Text('Stop Server'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
