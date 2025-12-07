import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';
import 'package:otp_manager/totp.dart';

class OtpDetailsPage extends StatefulWidget {
  const OtpDetailsPage({
    super.key,
    required this.otpEntry,
    required this.otpManager,
  });

  final OTPEntry otpEntry;
  final OTPManager otpManager;

  @override
  State<OtpDetailsPage> createState() => _OtpDetailsPageState();
}

class _OtpDetailsPageState extends State<OtpDetailsPage> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticated = false;

  Future<void> _authenticate() async {
    try {
      final didAuthenticate = await auth.authenticate(
        localizedReason: 'Please authenticate to view the secret',
        options: const AuthenticationOptions(biometricOnly: false),
      );

      if (didAuthenticate) {
        setState(() => _isAuthenticated = true);
      }
    } catch (e) {
      if (kDebugMode) print("Authentication error: $e");
    }
  }

  Widget _buildSecretSection() {
    final theme = Theme.of(context);
    return _isAuthenticated
        ? Row(
            children: [
              Expanded(
                child: SelectableText(
                  widget.otpEntry.secret,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(
                      ClipboardData(text: widget.otpEntry.secret));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Secret copied to clipboard")),
                  );
                },
              ),
            ],
          )
        : ElevatedButton.icon(
            onPressed: _authenticate,
            icon: const Icon(Icons.lock),
            label: const Text("Authenticate to view secret"),
          );
  }

  void _showEditDialog() {
    final titleController = TextEditingController(text: widget.otpEntry.title);
    final accountNameController =
        TextEditingController(text: widget.otpEntry.accountName);

    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: const Text('Edit OTP Entry'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: accountNameController,
                  decoration: const InputDecoration(labelText: 'Account Name'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: theme.textTheme.labelLarge),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty &&
                    accountNameController.text.isNotEmpty) {
                  widget.otpManager.editOTP(
                    widget.otpEntry.secret,
                    titleController.text,
                    accountNameController.text,
                  );
                  Navigator.pop(context);
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Entry updated")),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmationDialog() async {
    final didAuthenticate = await auth.authenticate(
      localizedReason: 'Authenticate to delete this OTP entry',
      options: const AuthenticationOptions(biometricOnly: false),
    );

    if (!didAuthenticate) return;

    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: const Text(
              'Are you sure you want to permanently delete this OTP entry?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: theme.textTheme.labelLarge),
            ),
            ElevatedButton.icon(
              onPressed: () {
                widget.otpManager.removeOTP(widget.otpEntry.secret);
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Entry deleted")),
                );
              },
              icon: const Icon(Icons.delete),
              label: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style:
                theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final otpEntry = widget.otpEntry;
    final formattedDate =
        DateFormat('yyyy-MM-dd HH:mm:ss').format(otpEntry.addedAt);

    return Scaffold(
      appBar: AppBar(
        title: Text(otpEntry.title),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _showEditDialog),
          IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _showDeleteConfirmationDialog),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildDetailRow('Account:', otpEntry.accountName),
            _buildDetailRow('Algorithm:', otpEntry.algorithm.name),
            _buildDetailRow('Digits:', '${otpEntry.digits}'),
            _buildDetailRow('Period:', '${otpEntry.period} seconds'),
            _buildDetailRow('Added at:', formattedDate),
            const SizedBox(height: 20),
            Text(
              'Secret:',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildSecretSection(),
          ],
        ),
      ),
    );
  }
}
