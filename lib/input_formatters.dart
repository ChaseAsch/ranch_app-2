import 'package:flutter/services.dart';

/// Formats dates as MM/DD/YYYY while typing.
class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (text.length > 8) {
      text = text.substring(0, 8);
    }

    var formatted = '';

    if (text.length >= 2) {
      formatted = "${text.substring(0, 2)}/";
    } else if (text.isNotEmpty) {
      formatted = text;
    }

    if (text.length >= 4) {
      formatted = "$formatted${text.substring(2, 4)}/";
    } else if (text.length > 2) {
      formatted = "$formatted${text.substring(2)}";
    }

    if (text.length > 4) {
      formatted = "$formatted${text.substring(4)}";
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Formats currency as $X,XXX.XX while typing.
class DollarInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (text.isEmpty) {
      return const TextEditingValue(text: '');
    }

    // Convert to cents
    final value = double.tryParse(text) ?? 0;
    final amount = value / 100;

    final formatted = "\$${amount.toStringAsFixed(2)}";

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Formats weight input (numbers only, no commas or symbols).
class WeightInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

