import '../constants/api_endpoints.dart';

class MediaUrlHelper {
  MediaUrlHelper._();

  static String get _defaultDomain =>
      ApiEndpoints.baseUrl.replaceAll('/api', '');

  /// Resolves a media path (full URL, placehold.co URL without .png, or relative
  /// `/uploads/...` path) into a clean image URL safe for [Image.network].
  /// Returns `""` when the input is empty or points to a placeholder default name.
  static String resolve(String? rawUrl, {String? domain}) {
    if (rawUrl == null) return '';
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty || trimmed == 'null' || trimmed.contains('default.png')) {
      return '';
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return _ensureRasterPlaceholdUrl(trimmed);
    }

    final host = (domain ?? _defaultDomain).replaceAll(RegExp(r'/+$'), '');
    final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return '$host/$cleanPath';
  }

  /// Appends `.png` to `placehold.co` URLs that omit an image extension,
  /// preventing Flutter's [Image.network] from receiving an undecodable SVG.
  static String _ensureRasterPlaceholdUrl(String url) {
    if (!url.contains('placehold.co/')) return url;
    final uri = Uri.tryParse(url);
    if (uri == null) return url;
    final path = uri.path;
    if (path.endsWith('.png') ||
        path.endsWith('.jpg') ||
        path.endsWith('.jpeg') ||
        path.endsWith('.webp')) {
      return url;
    }
    return uri.replace(path: '$path.png').toString();
  }

  /// Normalizes Vietnamese/accented text for accent-insensitive search matching.
  static String normalizeSearchText(String? input) {
    if (input == null || input.isEmpty) return '';
    const withAccents =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
    const withoutAccents =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
        'AAAAAAAAAAAAAAAAAEEEEEEEEEEEIIIIIOOOOOOOOOOOOOOOOOUUUUUUUUUUUYYYYYD';

    final buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final ch = input[i];
      final idx = withAccents.indexOf(ch);
      buffer.write(idx >= 0 ? withoutAccents[idx] : ch);
    }
    return buffer
        .toString()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
