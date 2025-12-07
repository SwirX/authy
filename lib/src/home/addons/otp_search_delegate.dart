import 'package:flutter/material.dart';
import 'package:otp_manager/totp.dart';
import '../otp_details.dart';

class OTPEntrySearchDelegate extends SearchDelegate<OTPEntry?> {
  final List<OTPEntry> otpEntries;

  OTPEntrySearchDelegate(this.otpEntries);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  Widget _buildOtpList(List<OTPEntry> entries, BuildContext context,
      {bool enableTap = false}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final otpEntry = entries[index];
        final generator = OTPGenerator(secret: otpEntry.secret);
        final codes = generator.getCodes();
        final remainingTime = generator.getRemainingTime();

        final card = Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 5,
          color: theme.cardColor,
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: remainingTime / generator.interval,
                  strokeWidth: 4,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    theme.colorScheme.primary,
                  ),
                  backgroundColor: theme.colorScheme.surfaceVariant,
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
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              codes.current,
              style: theme.textTheme.headlineSmall?.copyWith(
                letterSpacing: 2.0,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Next Code",
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
                Text(
                  codes.next,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        );

        return enableTap
            ? GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => OtpDetailsPage(
                    otpEntry: otpEntry,
                    otpManager: OTPManager(),
                  ),
                )),
                child: card,
              )
            : card;
      },
    );
  }

  List<OTPEntry> _getFilteredResults() {
    return otpEntries.where((otpEntry) {
      return otpEntry.title.toLowerCase().contains(query.toLowerCase()) ||
          otpEntry.accountName.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  @override
  Widget buildResults(BuildContext context) =>
      _buildOtpList(_getFilteredResults(), context, enableTap: true);

  @override
  Widget buildSuggestions(BuildContext context) =>
      _buildOtpList(_getFilteredResults(), context);
}
