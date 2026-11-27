import 'package:flutter/material.dart';
import '../../../../feature/services/util_service.dart';

class PantryColors {
  PantryColors._();

  static const Color kPrimaryColor = Color(0xFF568C4C);
  static const Color kColorSecondaryText = Color(0xFF57636C);
  static const Color kCardColor = Color(0xFF222232);
  static const Color kBgColor = Color(0xFFF5F7FA);
  static const Color errorColor = Color(0xFFFF5963);
}

class ImageSearchHelper {
  static final Map<String, String> _cache = {};

  static Future<String> findImage(String query) async {
    if (_cache.containsKey(query)) return _cache[query]!;

    String? serverImage;
    try {
      serverImage = await UtilService.searchImage("$query món ăn");
    } catch (_) {}

    if (serverImage != null && serverImage.isNotEmpty) {
      _cache[query] = serverImage;
      return serverImage;
    }

    final String prompt =
        "delicious $query cooked dish, professional food photography, cinematic lighting, 8k";
    final String fallback =
        "https://image.pollinations.ai/prompt/${Uri.encodeComponent(prompt)}";

    _cache[query] = fallback;
    return fallback;
  }
}

class PantryHelper {
  PantryHelper._();

  static String getValidImageUrl(String? path, String baseUrl) {
    if (path == null || path.isEmpty) return "";
    if (path.startsWith("http")) return path;

    String cleanPath = path.replaceAll(r'\\', '/');
    if (!cleanPath.startsWith("/")) cleanPath = "/$cleanPath";

    String rootUrl = baseUrl;
    if (rootUrl.endsWith("/")) {
      rootUrl = rootUrl.substring(0, rootUrl.length - 1);
    }
    if (rootUrl.endsWith("/api")) {
      rootUrl = rootUrl.substring(0, rootUrl.length - 4);
    }

    return "$rootUrl$cleanPath";
  }

  static DateTime parseDate(String? dateStr) {
    if (dateStr == null) return DateTime.now().add(const Duration(days: 365));
    return DateTime.tryParse(dateStr) ?? DateTime.now();
  }

  static Color getExpirationColor(DateTime date) =>
      date.difference(DateTime.now()).inDays < 0
          ? Colors.red.shade100
          : Colors.white;

  static Color getTextColor(DateTime date) =>
      date.difference(DateTime.now()).inDays < 0
          ? Colors.red.shade700
          : Colors.green.shade700;

  static String getStatusText(DateTime date) {
    final diff = date.difference(DateTime.now()).inDays;
    return diff < 0
        ? "Đã hết hạn"
        : (diff == 0 ? "Hết hạn hôm nay" : "Còn $diff ngày");
  }
}

