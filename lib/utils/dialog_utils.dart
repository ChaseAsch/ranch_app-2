import 'package:flutter/material.dart';
import '../widgets/confirm_dialog.dart';

class DialogUtils {
  /// Legacy-safe confirm dialog wrapper.
  /// Uses the unified ConfirmDialog widget for consistent styling.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    final result = await ConfirmDialog.show(
      context,
      title: title,
      message: message,
    );

    return result ?? false;
  }
}