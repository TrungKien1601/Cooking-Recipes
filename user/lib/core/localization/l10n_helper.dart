import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../services/storage_service.dart';

/// Truy cập [AppLocalizations] bên ngoài Widget tree (Dio, Services, Providers)
/// dựa trên ngôn ngữ đang lưu trong [StorageService].
class AppL10n {
  AppL10n._();

  static AppLocalizations get current {
    String code = 'vi';
    try {
      code = StorageService.instance.languageCode;
    } catch (_) {
      // Bỏ qua trong unit test chưa init StorageService
    }
    return forCode(code);
  }

  static AppLocalizations forCode(String code) {
    final normalized = code.toLowerCase().startsWith('en') ? 'en' : 'vi';
    return lookupAppLocalizations(Locale(normalized));
  }
}

extension L10nBuildContextX on BuildContext {
  /// Lấy [AppLocalizations] hiện tại (tự động đăng ký lắng nghe thay đổi Locale)
  /// và fallback an toàn khi Widget test chưa gắn delegates.
  AppLocalizations get l10n => AppLocalizations.of(this) ?? AppL10n.current;

  bool get isEnglish {
    final localeCode = Localizations.maybeLocaleOf(this)?.languageCode;
    if (localeCode != null) return localeCode == 'en';
    return l10n.localeName == 'en';
  }
}

/// Chuyển đổi nhãn hiển thị cho các giá trị chuẩn hóa từ Backend/DB
/// mà vẫn giữ nguyên giá trị gốc khi gửi lên API.
class DomainLocalizer {
  DomainLocalizer._();

  /// Map 2 chiều cho Tags, Vùng miền, Chế độ ăn, Tình trạng sức khỏe & Khảo sát.
  static const Map<String, String> _viToEnTerms = {
    'Tất cả': 'All',
    'Chưa cập nhật': 'Not updated',

    // Giờ ăn & Bữa ăn
    'Bữa sáng': 'Breakfast',
    'Bữa trưa': 'Lunch',
    'Bữa tối': 'Dinner',
    'Ăn vặt': 'Snack',
    'Sáng': 'Breakfast',
    'Trưa': 'Lunch',
    'Tối': 'Dinner',
    'Xế chiều': 'Afternoon Snack',
    'Gợi ý': 'Suggested',

    // Độ khó & Trạng thái
    'Dễ': 'Easy',
    'Trung bình': 'Medium',
    'Khó': 'Hard',
    'Chờ duyệt': 'Pending',
    'Đã duyệt': 'Approved',
    'Từ chối': 'Rejected',

    // Tủ lạnh / Lưu trữ
    'Ngăn đông': 'Freezer',
    'Ngăn mát': 'Fridge',
    'Tủ bếp': 'Pantry',

    // Thời gian nấu
    'Dưới 15 phút': 'Under 15 mins',
    '15-30 phút': '15-30 mins',
    '30-60 phút': '30-60 mins',
    'Trên 1 giờ': 'Over 1 hour',

    // Vùng miền & Ẩm thực
    'Miền Bắc': 'Northern Vietnam',
    'Miền Trung': 'Central Vietnam',
    'Miền Nam': 'Southern Vietnam',
    'Miền Tây': 'Mekong Delta',
    'Tây Nguyên': 'Central Highlands',
    'Cơm nhà dân dã': 'Vietnamese Homestyle',
    'Món nước (Phở, Bún, Mì)': 'Noodle Soups (Pho, Bun, Noodles)',
    'Hàn Quốc': 'Korean',
    'Nhật Bản': 'Japanese',
    'Trung Hoa': 'Chinese',
    'Thái Lan': 'Thai',
    'Âu - Mỹ': 'Western',
    'Ý / Địa Trung Hải': 'Italian / Mediterranean',
    'Ấn Độ': 'Indian',
    'Á - Âu': 'Asian Fusion',
    'Việt Nam': 'Vietnamese',

    // Cách chế biến
    'Nướng / Áp chảo': 'Grilled / Pan-seared',
    'Xào / Rim': 'Stir-fried / Braised',
    'Luộc / Hấp': 'Boiled / Steamed',
    'Canh / Súp': 'Soup / Broth',
    'Trộn / Salad': 'Mixed / Salad',

    // Danh mục thực phẩm & Loại nguyên liệu
    'Thịt & Gia cầm': 'Meat & Poultry',
    'Hải sản': 'Seafood',
    'Rau củ & Trái cây': 'Vegetables & Fruits',
    'Ngũ cốc, Trứng & Sữa': 'Grains, Eggs & Dairy',
    'Gia vị & Thảo mộc': 'Spices & Herbs',
    'Thực phẩm tươi sống': 'Fresh Produce',
    'Đồ khô & Ngũ cốc': 'Dry Goods & Grains',
    'Đồ đóng gói': 'Packaged Food',
    'Sản phẩm mã vạch': 'Barcode Product',

    // Khảo sát: Tình trạng sức khỏe
    'Dạ dày / Trào ngược': 'Acid Reflux / Gastric',
    'Tiểu đường': 'Diabetes',
    'Cao huyết áp': 'Hypertension',
    'Mỡ máu / Tim mạch': 'High Cholesterol / Heart',
    'Gout': 'Gout',
    'Đang mang thai / Cho con bú': 'Pregnancy / Nursing',
    'Không có': 'None',

    // Khảo sát: Dị ứng / Kiêng kị
    'Hải sản (Tôm, cua)': 'Shellfish (Shrimp, Crab)',
    'Đậu phộng / Hạt': 'Peanuts / Tree Nuts',
    'Sữa / Lactose': 'Dairy / Lactose',
    'Trứng': 'Eggs',
    'Gluten / Lúa mì': 'Gluten / Wheat',
    'Đậu nành': 'Soy',

    // Khảo sát: Thói quen
    'Hay bỏ bữa sáng': 'Skip Breakfast',
    'Ăn khuya': 'Late-Night Snacking',
    'Ăn vặt nhiều': 'Frequent Snacking',
    'Uống ít nước': 'Low Water Intake',
    'Ăn nhanh / Ít nhai': 'Eating Too Fast',
    'Ăn mặn': 'High Salt Intake',
    'Ăn đồ ngọt nhiều': 'Sweet Cravings',
    'Ăn uống điều độ': 'Balanced Routine',

    // Khảo sát: Chế độ ăn
    'Ăn mặn (Bình thường)': 'Balanced (Omnivore)',
    'Ăn chay (Vegetarian)': 'Vegetarian',
    'Ăn thuần chay (Vegan)': 'Vegan',
    'Giàu đạm (High-Protein)': 'High-Protein',

    // Khảo sát & Profile: Mục tiêu
    'Giảm cân': 'Lose Weight',
    'Giữ dáng / Sống khỏe': 'Maintain Wellness',
    'Tăng cơ': 'Build Muscle',
    'Tăng cân': 'Gain Weight',
    'Tăng cân lành mạnh': 'Healthy Weight Gain',
    'Duy trì vóc dáng': 'Maintain Shape',
    'Cải thiện tiêu hóa': 'Improve Digestion',
    'Tăng cường hệ miễn dịch': 'Boost Immunity',
    'Đẹp da & Chống lão hóa': 'Skin Glow & Anti-aging',
    'Tăng cường năng lượng': 'Boost Energy',
    'Cải thiện giấc ngủ': 'Better Sleep',
    'Thanh lọc cơ thể (Detox)': 'Body Detox',

    // Giới tính & BMI
    'Nam': 'Male',
    'Nữ': 'Female',
    'Khác': 'Other',
    'Thiếu cân': 'Underweight',
    'Bình thường': 'Normal',
    'Cân đối': 'Balanced',
    'Thừa cân': 'Overweight',
    'Béo phì loại 1': 'Obese Class I',
    'Béo phì loại 2': 'Obese Class II',
    'Cần giảm cân': 'Need weight loss',
  };

  static final Map<String, String> _lowerViToEn = {
    for (final e in _viToEnTerms.entries) e.key.toLowerCase(): e.value,
    'high cholesterol': 'High Cholesterol',
    'low sodium': 'Low Sodium',
    'vietnamese': 'Vietnamese',
    'northern vietnamese': 'Northern Vietnam',
    'central vietnamese': 'Central Vietnam',
    'southern vietnamese': 'Southern Vietnam',
    'noodle soups': 'Noodle Soups (Pho, Bun, Noodles)',
    'american / western': 'American / Western',
    'under 15 min': 'Under 15 mins',
    '15-30 min': '15-30 mins',
    '30-60 min': '30-60 mins',
    'over 1 hour': 'Over 1 hour',
    'under_15': 'Under 15 mins',
    '15_30': '15-30 mins',
    '30_60': '30-60 mins',
    'over_60': 'Over 1 hour',
  };

  static final Map<String, String> _lowerEnToVi = {
    for (final e in _viToEnTerms.entries) e.value.toLowerCase(): e.key,
    'shellfish': 'Hải sản (Tôm, cua)',
    'high cholesterol': 'Mỡ máu / Tim mạch',
    'low sodium': 'Gout',
    'vietnamese': 'Việt Nam',
    'northern vietnamese': 'Miền Bắc',
    'central vietnamese': 'Miền Trung',
    'southern vietnamese': 'Miền Nam',
    'noodle soups': 'Món nước (Phở, Bún, Mì)',
    'american / western': 'Âu - Mỹ',
    'western': 'Âu - Mỹ',
    'under 15 min': 'Dưới 15 phút',
    '15-30 min': '15-30 phút',
    '30-60 min': '30-60 phút',
    'over 1 hour': 'Trên 1 giờ',
    'under_15': 'Dưới 15 phút',
    '15_30': '15-30 phút',
    '30_60': '30-60 phút',
    'over_60': 'Trên 1 giờ',
    'male': 'Nam',
    'female': 'Nữ',
    'other': 'Khác',
  };

  static const Map<String, String> _viUnitToEn = {
    'cái': 'pcs',
    'gói': 'pack',
    'hộp': 'box',
    'chai': 'bottle',
    'lon': 'can',
    'lít': 'L',
    'lit': 'L',
    'l': 'L',
    'quả': 'pc',
    'trái': 'pc',
    'củ': 'bulb',
    'nhánh': 'sprig',
    'tép': 'clove',
    'miếng': 'slice',
    'bó': 'bunch',
    'gram': 'g',
    'người': 'servings',
  };

  static final Map<String, String> _enUnitToVi = {
    'pcs': 'cái',
    'pc': 'quả',
    'pack': 'gói',
    'box': 'hộp',
    'bottle': 'chai',
    'can': 'lon',
    'bulb': 'củ',
    'sprig': 'nhánh',
    'clove': 'tép',
    'slice': 'miếng',
    'bunch': 'bó',
    'servings': 'người',
  };

  static String difficulty(BuildContext context, String? raw) {
    final l10n = context.l10n;
    final norm = (raw ?? '').trim().toLowerCase();
    if (norm == 'dễ' || norm == 'easy') return l10n.difficultyEasy;
    if (norm == 'khó' || norm == 'hard') return l10n.difficultyHard;
    if (norm == 'trung bình' || norm == 'medium' || norm.isEmpty) {
      return l10n.difficultyMedium;
    }
    return raw ?? l10n.difficultyMedium;
  }

  static String recipeStatus(BuildContext context, String? raw) {
    final l10n = context.l10n;
    final norm = (raw ?? '').trim().toLowerCase();
    if (norm == 'đã duyệt' || norm == 'approved') return l10n.statusApproved;
    if (norm == 'từ chối' || norm == 'rejected') return l10n.statusRejected;
    if (norm == 'chờ duyệt' || norm == 'pending' || norm.isEmpty) {
      return l10n.statusPending;
    }
    return raw ?? l10n.statusPending;
  }

  static String storage(BuildContext context, String? raw) {
    final l10n = context.l10n;
    final norm = (raw ?? '').trim().toLowerCase();
    if (norm.contains('đông') || norm.contains('freez')) {
      return l10n.storageFreezer;
    }
    if (norm.contains('tủ bếp') || norm.contains('pantry')) {
      return l10n.storagePantry;
    }
    return l10n.storageFridge;
  }

  static String gender(BuildContext context, String? raw) {
    final l10n = context.l10n;
    final norm = (raw ?? '').trim().toLowerCase();
    if (norm == 'nam' || norm == 'male') return l10n.genderMale;
    if (norm == 'nữ' || norm == 'female') return l10n.genderFemale;
    if (norm == 'khác' || norm == 'other') return l10n.genderOther;
    return raw ?? '';
  }

  static String unit(BuildContext context, String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return context.isEnglish ? 'pcs' : 'cái';
    final lower = value.toLowerCase();
    if (context.isEnglish) {
      return _viUnitToEn[lower] ?? value;
    }
    return _enUnitToVi[lower] ?? value;
  }

  static String bmiFromValue(BuildContext context, double? bmi) {
    final l10n = context.l10n;
    if (bmi == null) return l10n.bmiInsufficientData;
    if (bmi < 18.5) return l10n.bmiUnderweight;
    if (bmi < 24.9) return l10n.bmiBalanced;
    if (bmi < 29.9) return l10n.bmiOverweight;
    return l10n.bmiNeedWeightLoss;
  }

  static String surveyBmiFromValue(BuildContext context, double bmi) {
    final l10n = context.l10n;
    if (bmi < 18.5) return l10n.bmiUnderweight;
    if (bmi < 24.9) return l10n.bmiNormal;
    if (bmi < 29.9) return l10n.bmiOverweight;
    if (bmi < 34.9) return l10n.bmiObese1;
    return l10n.bmiObese2;
  }

  static String servingsLabel(BuildContext context, String rawServingsOption) {
    final numOnly = int.tryParse(rawServingsOption.split(' ').first);
    if (numOnly != null) {
      return context.l10n.servingsCount(numOnly);
    }
    return tagOrOption(context, rawServingsOption);
  }

  static String formatCookTime(BuildContext context, dynamic cookTimeMinutes, [dynamic rawTime]) {
    final l10n = context.l10n;
    if (cookTimeMinutes != null) {
      final mins = int.tryParse(cookTimeMinutes.toString());
      if (mins != null) return l10n.minutes(mins);
    }
    final raw = (rawTime ?? '').toString().trim();
    if (raw.isEmpty) return l10n.minutes(30);
    final match = RegExp(r'^(\d+)\s*(p|ph|phút|min|mins|minutes)?$', caseSensitive: false).firstMatch(raw);
    if (match != null) {
      final mins = int.tryParse(match.group(1) ?? '');
      if (mins != null) return l10n.minutes(mins);
    }
    return tagOrOption(context, raw);
  }

  static String formatShortCookTime(BuildContext context, dynamic cookTimeMinutes, [dynamic rawTime]) {
    final l10n = context.l10n;
    if (cookTimeMinutes != null) {
      final mins = int.tryParse(cookTimeMinutes.toString());
      if (mins != null) return l10n.shortMinutes(mins);
    }
    final raw = (rawTime ?? '').toString().trim();
    if (raw.isEmpty) return l10n.shortMinutes(30);
    final match = RegExp(r'^(\d+)\s*(p|ph|phút|min|mins|m)?$', caseSensitive: false).firstMatch(raw);
    if (match != null) {
      final mins = int.tryParse(match.group(1) ?? '');
      if (mins != null) return l10n.shortMinutes(mins);
    }
    return raw;
  }

  static String tagOrOption(BuildContext context, String? raw) {
    final text = (raw ?? '').trim();
    if (text.isEmpty) return '';
    final lower = text.toLowerCase();
    if (context.isEnglish) {
      return _lowerViToEn[lower] ?? text;
    }
    return _lowerEnToVi[lower] ?? text;
  }

  static String commaSeparatedTags(BuildContext context, String raw) {
    if (raw.trim().isEmpty) return '';
    return raw
        .split(',')
        .map((part) => tagOrOption(context, part.trim()))
        .where((s) => s.isNotEmpty)
        .join(', ');
  }

  static String multilineOrCommaList(BuildContext context, String raw) {
    if (raw.trim().isEmpty) return '';
    if (raw.contains('\n')) {
      return raw
          .split('\n')
          .map((line) {
            final clean = line.startsWith('• ') ? line.substring(2) : line;
            final translated = tagOrOption(context, clean);
            return line.startsWith('• ') ? '• $translated' : translated;
          })
          .join('\n');
    }
    return commaSeparatedTags(context, raw);
  }
}
