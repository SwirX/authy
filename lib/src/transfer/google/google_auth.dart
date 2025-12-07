import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:otp_manager/totp.dart';
import 'proto/migration_payload.pb.dart';
import 'package:base32/base32.dart';

class GoogleAuthImport {
  final Uri uri;

  GoogleAuthImport(this.uri);

  Future<void> process() async {
    if (uri.scheme != 'otpauth-migration' || uri.host != 'offline') {
      throw Exception('Invalid URI format');
    }

    final data = uri.queryParameters['data'];
    if (data == null) {
      throw Exception('No data found in URI');
    }

    final decodedData = base64.decode(data);
    final migrationPayload = MigrationPayload.fromBuffer(decodedData);

    final otpManager = OTPManager();

    for (var otpParams in migrationPayload.otpParameters) {
      final secret = base32.encode(Uint8List.fromList(otpParams.secret));
      final name = otpParams.name;
      final issuer = otpParams.issuer;
      final period =
          otpParams.type == MigrationPayload_OtpType.OTP_TYPE_TOTP ? 30 : 0;
      final digits =
          otpParams.digits == MigrationPayload_DigitCount.DIGIT_COUNT_SIX
              ? 6
              : 8;
      final type = otpParams.type == MigrationPayload_OtpType.OTP_TYPE_TOTP
          ? 'TOTP'
          : 'HOTP';

      if (kDebugMode) {
        print("$issuer, $name, $period, $digits, $type, $secret");
      }

      await otpManager.addOTP(
        issuer,
        name,
        secret,
        period: period,
        algorithm: otpParams.algorithm.name,
        digits: digits,
        type: type,
      );
    }
  }
}

class GoogleAuthExport {}
