import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_static/shelf_static.dart';

class FileServer {
  HttpServer? _server;
  String _ip = "0.0.0.0";
  final StreamController<bool> _statusController = StreamController<bool>.broadcast();
  final StreamController<bool> _completionController = StreamController<bool>.broadcast();

  String get ipAddress => _ip;
  Stream<bool> get statusStream => _statusController.stream;
  Stream<bool> get completionStream => _completionController.stream;

  // Start the file server
  Future<void> start(String filePath) async {
    final path = File(filePath).parent.path;
    _ip = await _getLocalIpAddress();
    
    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addHandler(_handleRequests(path));

    _server = await io.serve(handler, _ip, 8080);
    debugPrint('Serving at http://${_server!.address.host}:${_server!.port}');
    _statusController.add(true);
  }

  // Stop the file server
  void stop() {
    _server?.close();
    _statusController.add(false);
    debugPrint('Server stopped');
  }

  // Handle incoming requests
  Handler _handleRequests(String filePath) {
    final staticHandler = createStaticHandler(filePath, listDirectories: true);

    return (Request request) async {
      if (request.url.path == 'completed' && request.method == 'POST') {
        stop();
        _completionController.add(true);
        return Response.ok('Server stopped');
      }
      return staticHandler(request);
    };
  }

  // Helper function to get the local IP address
  Future<String> _getLocalIpAddress() async {
    final interfaces = await NetworkInterface.list();
    for (final interface in interfaces) {
      for (final address in interface.addresses) {
        if (address.type == InternetAddressType.IPv4 && !address.isLoopback) {
          return address.address;
        }
      }
    }
    return '0.0.0.0'; // Fallback to local loopback address
  }
}
