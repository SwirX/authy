// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:otp_manager/totp.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

import '/src/home/otp_details.dart';
import 'addons/otp_search_delegate.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final OTPManager otp = OTPManager();
  final TextEditingController appTitleController = TextEditingController();
  final TextEditingController accountNameController = TextEditingController();
  final TextEditingController secretKeyController = TextEditingController();
  final TextEditingController searchController = TextEditingController();

  List<OTPEntry> fullOtpList = [];
  List<OTPEntry> filteredOtpList = [];

  String selectedOtpType = 'All';
  int selectedDigitCount = 0;

  @override
  void initState() {
    super.initState();
    searchController.addListener(_filterOtpList);
  }

  void _filterOtpList() {
    final query = searchController.text.toLowerCase();
    filteredOtpList = fullOtpList.where((otp) {
      final matchesTitle = otp.title.toLowerCase().contains(query);
      final matchesAccount = otp.accountName.toLowerCase().contains(query);
      final matchesType = selectedOtpType == 'All' ||
          (selectedOtpType == 'TOTP' && otp.type == OTPType.TOTP) ||
          (selectedOtpType == 'HOTP' && otp.type == OTPType.HOTP);
      final matchesDigits =
          selectedDigitCount == 0 || otp.digits == selectedDigitCount;
      return (matchesTitle || matchesAccount) && matchesType && matchesDigits;
    }).toList();
  }

  void _showSecretEntry() {
    showCupertinoDialog(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(context);
        return AlertDialog(
          backgroundColor: theme.dialogBackgroundColor,
          title: Text(
            "Enter Account's setup key",
            style: TextStyle(color: theme.colorScheme.onBackground),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: appTitleController,
                decoration: InputDecoration(
                  labelText: "App title",
                  labelStyle: TextStyle(color: theme.hintColor),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: accountNameController,
                decoration: InputDecoration(
                  labelText: "Account Name",
                  labelStyle: TextStyle(color: theme.hintColor),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: secretKeyController,
                decoration: InputDecoration(
                  labelText: "Secret Key",
                  labelStyle: TextStyle(color: theme.hintColor),
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: Text("Cancel",
                  style: TextStyle(color: theme.colorScheme.primary)),
            ),
            TextButton(
              onPressed: () async {
                await otp.addOTP(
                  appTitleController.text,
                  accountNameController.text,
                  secretKeyController.text,
                );
                Navigator.of(dialogContext).pop();
                _filterOtpList();
              },
              child: Text("Add",
                  style: TextStyle(color: theme.colorScheme.primary)),
            ),
          ],
        );
      },
    );
  }

  void _updateOtpList(List<OTPEntry> entries) {
    fullOtpList = entries;
    _filterOtpList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final onPrimary = theme.colorScheme.onPrimary;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Authenticator",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: theme.appBarTheme.foregroundColor,
          ),
        ),
        centerTitle: true,
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: theme.appBarTheme.foregroundColor),
            onPressed: () {
              showSearch(
                context: context,
                delegate: OTPEntrySearchDelegate(fullOtpList),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                selectedOtpType = value;
                _filterOtpList();
              });
            },
            itemBuilder: (context) => [
              for (var type in ['All', 'TOTP', 'HOTP'])
                PopupMenuItem(
                  value: type,
                  child: Text(
                    type == 'All' ? 'All Types' : type,
                    style: TextStyle(color: theme.appBarTheme.foregroundColor),
                  ),
                ),
            ],
            icon: Icon(Icons.filter_list,
                color: theme.appBarTheme.foregroundColor),
          ),
          PopupMenuButton<int>(
            onSelected: (value) {
              setState(() {
                selectedDigitCount = value;
                _filterOtpList();
              });
            },
            itemBuilder: (context) => [
              for (var digits in [0, 6, 8, 10])
                PopupMenuItem(
                  value: digits,
                  child: Text(
                    digits == 0 ? 'All Digits' : '$digits Digits',
                    style: TextStyle(color: theme.appBarTheme.foregroundColor),
                  ),
                ),
            ],
            icon: Icon(Icons.filter_alt,
                color: theme.appBarTheme.foregroundColor),
          ),
        ],
      ),
      floatingActionButton: SpeedDial(
        icon: Icons.add,
        activeIcon: Icons.close,
        backgroundColor: primary,
        overlayColor: theme.scaffoldBackgroundColor,
        overlayOpacity: 0.2,
        spacing: 12,
        spaceBetweenChildren: 8,
        children: [
          if (Platform.isAndroid || Platform.isIOS)
            SpeedDialChild(
              child: Icon(Icons.qr_code_scanner,
                  color: theme.scaffoldBackgroundColor),
              backgroundColor: primary,
              label: 'Scan QR Code',
              labelStyle:
                  TextStyle(fontSize: 16, color: theme.colorScheme.onSurface),
              onTap: () => Navigator.of(context).pushNamed("qrScan"),
            ),
          SpeedDialChild(
            child: Icon(Icons.edit, color: theme.scaffoldBackgroundColor),
            backgroundColor: primary,
            label: 'Enter Secret Manually',
            labelStyle:
                TextStyle(fontSize: 16, color: theme.colorScheme.onSurface),
            onTap: _showSecretEntry,
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: theme.drawerTheme.backgroundColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: primary,
                borderRadius: const BorderRadius.only(
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: theme.scaffoldBackgroundColor,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: Icon(EvaIcons.settings, color: primary),
              title: Text('Settings',
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
              onTap: () => Navigator.of(context).pushNamed("settings"),
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<OTPEntry>>(
        stream: otp.otpStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child:
                  CircularProgressIndicator(color: theme.colorScheme.secondary),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: TextStyle(
                  fontSize: 16,
                  color: theme.colorScheme.error,
                ),
              ),
            );
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            _updateOtpList(snapshot.data!);
            return ListView.builder(
              itemCount: filteredOtpList.length,
              itemBuilder: (context, index) {
                final otpEntry = filteredOtpList[index];
                final generator = OTPGenerator(secret: otpEntry.secret);
                final codes = generator.getCodes();
                final remainingTime = generator.getRemainingTime();
                return GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => OtpDetailsPage(
                          otpEntry: otpEntry, otpManager: OTPManager()),
                    ),
                  ),
                  child: Card(
                    margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    color: theme.cardColor,
                    elevation: 3,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: remainingTime / generator.interval,
                            strokeWidth: 4,
                            valueColor: AlwaysStoppedAnimation<Color>(primary),
                            backgroundColor:
                                theme.colorScheme.onPrimary.withOpacity(0.1),
                          ),
                          Text(
                            "${remainingTime}s",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      title: Text(
                        otpEntry.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      subtitle: GestureDetector(
                        onTap: () => Clipboard.setData(
                            ClipboardData(text: codes.current)),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            codes.current,
                            style: TextStyle(
                              fontSize: 24,
                              letterSpacing: 2.0,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.tertiary,
                            ),
                          ),
                        ),
                      ),
                      trailing: GestureDetector(
                        onTap: () =>
                            Clipboard.setData(ClipboardData(text: codes.next)),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Next Code",
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.hintColor,
                              ),
                            ),
                            Text(
                              codes.next,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: theme.textTheme.bodyLarge?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          } else {
            return Center(
              child: Text(
                "No OTP entries available.",
                style: TextStyle(
                  fontSize: 16,
                  color: theme.hintColor,
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
