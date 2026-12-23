import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tdb_shuttle_mobile/l10n/app_localizations.dart';
import 'package:tdb_shuttle_mobile/validation/booking_validators.dart';

class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.fieldKey,
    required this.controller,
    this.enabled = true,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      key: fieldKey,
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
      decoration: InputDecoration(
        labelText: l10n.phoneNumber,
        helperText: l10n.phoneHelper,
        prefixIcon: const Icon(Icons.phone_outlined),
        counterText: '',
      ),
      validator: (value) {
        return switch (phoneIssue(value)) {
          PhoneIssue.empty => l10n.phoneRequired,
          PhoneIssue.digitCount => l10n.phoneDigits,
          PhoneIssue.invalid => l10n.phoneInvalid,
          null => null,
        };
      },
    );
  }
}
