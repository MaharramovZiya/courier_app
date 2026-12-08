/// Generic, reusable form validation helpers with zero feature coupling.
abstract final class FormValidators {
  static String? requiredText(
    String? value, {
    required String emptyMessage,
    int? minLength,
    String? minLengthMessage,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return emptyMessage;
    if (minLength != null && trimmed.length < minLength) {
      return minLengthMessage ?? emptyMessage;
    }
    return null;
  }

  static String? positiveNumber(
    String? value, {
    required String emptyMessage,
    required String invalidMessage,
  }) {
    final trimmed = value?.trim().replaceAll(',', '.') ?? '';
    if (trimmed.isEmpty) return emptyMessage;
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite || parsed <= 0) {
      return invalidMessage;
    }
    return null;
  }
}
