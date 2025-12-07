import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:json_theme/json_theme.dart';
import 'package:permission_handler/permission_handler.dart';

import 'src/classes/theming.dart';
import 'src/app.dart';
import 'src/settings/settings_controller.dart';
import 'src/settings/settings_service.dart';

Map<String, dynamic> convertJsonListsToString(Map<String, dynamic> json) {
  json.forEach((key, value) {
    if (value is List) {
      if (value.every((e) => e is String)) {
        json[key] = List<String>.from(value);
      }
    } else if (value is Map<String, dynamic>) {
      json[key] = convertJsonListsToString(value);
    }
  });
  return json;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Set up the SettingsController, which will glue user settings to multiple
  // Flutter Widgets.
  final settingsController = SettingsController(SettingsService());

  // Load the user's preferred theme while the splash screen is displayed.
  // This prevents a sudden theme change when the app is first displayed.
  await settingsController.loadSettings();

  // Run the app and pass in the SettingsController. The app listens to the
  // SettingsController for changes, then passes it further down to the
  // SettingsView.
  final lightJson = convertJsonListsToString(
    jsonDecode(
      await rootBundle.loadString("assets/themes/monochrome_light.json"),
    ),
  );
  final darkJson = convertJsonListsToString(
    jsonDecode(
      await rootBundle.loadString("assets/themes/monochrome_dark.json"),
    ),
  );

  final light = ThemeDecoder().decodeThemeData(lightJson);
  final dark = ThemeDecoder().decodeThemeData(darkJson);
  //
  // final light = ThemeData.from(
  //   colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
  // );
  // final dark = ThemeData.from(
  //   colorScheme: ColorScheme.fromSeed(
  //     seedColor: Colors.blue,
  //     brightness: Brightness.dark,
  //   ),
  // );

  final theming = Theming(light: light!, dark: dark!);

  if (Platform.isAndroid || Platform.isIOS) {
    await Permission.camera.request();
    await Permission.storage.request();
    await Permission.manageExternalStorage.request();
  }

  runApp(MyApp(settingsController: settingsController, theming: theming));
}
