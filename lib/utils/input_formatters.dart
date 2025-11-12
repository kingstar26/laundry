import 'package:flutter/services.dart';

/// Keeps a fixed prefix at the start of the input and prevents the user from
/// deleting or editing the prefix portion.
class PrefixTextInputFormatter extends TextInputFormatter {
  final String prefix;

  PrefixTextInputFormatter({required this.prefix});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // If the new value doesn't start with the prefix, restore the prefix.
    if (!newValue.text.startsWith(prefix)) {
      final trimmed = newValue.text.replaceAll(prefix, '');
      final newText = prefix + trimmed;
      // Keep cursor at the end or after the prefix if user attempted to move
      final selectionIndex = newValue.selection.end < prefix.length
          ? prefix.length
          : newValue.selection.end;
      return TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(offset: selectionIndex));
    }

    // Prevent selection / cursor from moving into the prefix
    final selStart = newValue.selection.start < prefix.length
        ? prefix.length
        : newValue.selection.start;
    final selEnd = newValue.selection.end < prefix.length
        ? prefix.length
        : newValue.selection.end;

    return TextEditingValue(
      text: newValue.text,
      selection: TextSelection(baseOffset: selStart, extentOffset: selEnd),
      composing: TextRange.empty,
    );
  }
}
