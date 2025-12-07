// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:otp_manager/totp.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'settings_controller.dart';
import '/src/transfer/local/setup_transfer.dart';

/// Displays the settings screen allowing the user to import/export OTPs and choose theming options.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key, required this.controller});

  static const routeName = 'settings';
  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor =
        theme.appBarTheme.foregroundColor ?? theme.textTheme.bodyLarge?.color;
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(color: textColor)),
        backgroundColor: theme.appBarTheme.backgroundColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Import/Export Section
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  "Import/Export",
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 32,
                    color: textColor,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: theme.cardColor,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          "File Transfer",
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 22,
                            color: textColor,
                          ),
                        ),
                      ),
                      ListTile(
                        leading: Icon(
                          FontAwesome.file_arrow_down_solid,
                          color: textColor,
                        ),
                        title: Text(
                          'Import OTPs from a file',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: textColor,
                          ),
                        ),
                        onTap: () async {
                          await _importOTPs(context);
                        },
                      ),
                      ListTile(
                        leading: Icon(
                          FontAwesome.file_arrow_up_solid,
                          color: textColor,
                        ),
                        title: Text(
                          'Export OTPs to a file',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: textColor,
                          ),
                        ),
                        onTap: () async {
                          await _exportOTPs(context);
                        },
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32),
                        child: Divider(),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          "Nearby Transfer",
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 22,
                            color: textColor,
                          ),
                        ),
                      ),
                      ListTile(
                        leading: Icon(
                          FontAwesome.share_from_square,
                          color: textColor,
                        ),
                        title: Text(
                          'Import from a nearby device',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: textColor,
                          ),
                        ),
                        onTap: () async {
                          Navigator.pushNamed(context, "local_import");
                        },
                      ),
                      ListTile(
                        leading: Icon(
                          FontAwesome.share_from_square_solid,
                          color: textColor,
                        ),
                        title: Text(
                          'Export to a nearby device',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: textColor,
                          ),
                        ),
                        onTap: () async {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (innerContext) =>
                                  FileServerSetupPage(settingsContext: context),
                            ),
                          );
                        },
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32),
                        child: Divider(),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          "Google Transfer",
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 22,
                            color: textColor,
                          ),
                        ),
                      ),
                      ListTile(
                        leading: Icon(Bootstrap.google, color: textColor),
                        title: Text(
                          'Import from Google Authenticator',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: textColor,
                          ),
                        ),
                        onTap: () {
                          Navigator.pushNamed(context, "google_transfer");
                        },
                      ),
                    ],
                  ),
                ),
              ),
              // Theming Section
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  "Theming",
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 32,
                    color: textColor,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: theme.cardColor,
                  child: ListTile(
                    leading: Icon(
                      Bootstrap.brightness_alt_high_fill,
                      color: textColor,
                    ),
                    title: Text(
                      'Theme Mode',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: textColor,
                      ),
                    ),
                    trailing: DropdownButton<ThemeMode>(
                      value: controller.themeMode,
                      onChanged: controller.updateThemeMode,
                      items: [
                        DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text(
                            'System Theme',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: textColor,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text(
                            'Light Theme',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: textColor,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text(
                            'Dark Theme',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                      underline: const SizedBox(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _importOTPs(BuildContext context) async {
    await Permission.manageExternalStorage.request();
    await Permission.storage.request();
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      final filePath = result.files.single.path!;
      final file = File(filePath);
      final fileBytes = await file.openRead(0, 10).toList();
      final header = utf8.decode(fileBytes.expand((x) => x).toList());
      if (header == 'ENCRYPTED:') {
        final password = await _askForPassword(
          context,
          'Enter decryption password',
        );
        if (password != null) {
          // try {
          await OTPManager().importFromFile(filePath, password: password);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('OTPs imported successfully!')),
          );
          // } catch (e) {
          //   ScaffoldMessenger.of(context).showSnackBar(
          //     SnackBar(content: Text('Failed to import OTPs: $e')),
          //   );
          // }
        }
      } else {
        // try {
        await OTPManager().importFromFile(filePath);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTPs imported successfully!')),
        );
        // } catch (e) {
        //   ScaffoldMessenger.of(
        //     context,
        //   ).showSnackBar(SnackBar(content: Text('Failed to import OTPs: $e')));
        // }
      }
    }
  }

  Future<void> _exportOTPs(BuildContext context) async {
    await Permission.manageExternalStorage.request();
    await Permission.storage.request();
    final encrypt = await _askForEncryption(context);
    String? encryptionPassword;
    if (encrypt) {
      encryptionPassword = await _askForPassword(
        context,
        'Enter encryption password',
      );
      if (encryptionPassword == null) return;
    }

    Uint8List bytes;
    try {
      bytes = await OTPManager().exportAllAsBytes(password: encryptionPassword);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTPs exported successfully!')),
      );
    } catch (e) {
      bytes = Uint8List(0);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to export OTPs: $e')));
    }

    final directory = await getDownloadsDirectory();
    String? outputPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Save OTPs file',
      fileName: 'otps.bin',
      initialDirectory: directory?.path,
      bytes: bytes,
    );
  }

  Future<bool> _askForEncryption(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Encrypt File'),
          content: const Text(
            'Do you want to encrypt the file with a password?',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('No'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: const Text('Yes'),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<String?> _askForPassword(BuildContext context, String prompt) async {
    return showDialog<String?>(
      context: context,
      builder: (BuildContext context) {
        String password = '';
        return AlertDialog(
          title: Text(prompt),
          content: TextField(
            autofocus: true,
            onChanged: (value) => password = value,
            decoration: const InputDecoration(hintText: 'Enter password'),
            obscureText: true,
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(null),
            ),
            TextButton(
              child: const Text('OK'),
              onPressed: () => Navigator.of(context).pop(password),
            ),
          ],
        );
      },
    );
  }
}
