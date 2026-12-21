import 'package:flutter/material.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/services/util_service.dart';

class PantryColors {
  PantryColors._();

  static const Color kPrimaryColor = Color(0xFF9A3412);
  static const Color kColorSecondaryText = Color(0xFF475569);
  static const Color kCardColor = Color(0xFF222232);
  static const Color kBgColor = Color(0xFFFFFBEB);
  static const Color errorColor = Color(0xFFDC2626);
}

class ImageSearchHelper {
  static final Map<String, String> _cache = {};

  static Future<String> findImage(String query) async {
    if (_cache.containsKey(query)) return _cache[query]!;

    String? serverImage;
    try {
      serverImage = await UtilService.searchImage(query);
    } catch (_) {}

    if (serverImage != null && serverImage.isNotEmpty) {
      _cache[query] = serverImage;
      return serverImage;
    }

    return '';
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
    final l10n = AppL10n.current;
    final diff = date.difference(DateTime.now()).inDays;
    return diff < 0
        ? l10n.expiredStatus
        : (diff == 0 ? l10n.expiresTodayStatus : l10n.daysLeftStatus(diff));
  }

  static String localizedStatusText(BuildContext context, DateTime date) {
    final l10n = context.l10n;
    final diff = date.difference(DateTime.now()).inDays;
    return diff < 0
        ? l10n.expiredStatus
        : (diff == 0 ? l10n.expiresTodayStatus : l10n.daysLeftStatus(diff));
  }
}

