class CookingTimeHelper {
  CookingTimeHelper._();

  static final RegExp _timeRegex = RegExp(
    r'(\d+)(?:\s*-\s*(\d+))?\s*(phút|ph|min|minutes|giờ|tiếng|h|hours|giây|s)\b',
    caseSensitive: false,
  );

  /// Trả về số giây phát hiện được từ văn bản hướng dẫn
  static int? extractDurationInSeconds(String text) {
    final match = _timeRegex.firstMatch(text);
    if (match == null) return null;

    final upperNumber = match.group(2) ?? match.group(1);
    final number = int.tryParse(upperNumber ?? '') ?? 0;
    if (number <= 0) return null;

    final unit = (match.group(3) ?? '').toLowerCase();

    if (unit == 'giờ' || unit == 'tiếng' || unit == 'h' || unit == 'hours') {
      return number * 3600;
    } else if (unit.startsWith('ph') || unit.startsWith('min')) {
      return number * 60;
    } else if (unit.startsWith('gi') || unit == 's') {
      return number;
    }
    return number * 60;
  }

  /// Trả về nhãn thời gian hiển thị (ví dụ: "15 phút", "1 giờ")
  static String? extractTimeLabel(String text) {
    final match = _timeRegex.firstMatch(text);
    if (match == null) return null;
    return match.group(0);
  }

  /// Định dạng số giây thành mm:ss hoặc hh:mm:ss
  static String formatSeconds(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

