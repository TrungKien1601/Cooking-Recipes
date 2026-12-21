/// Ngoại lệ ném ra từ tầng Data (DataSources, Network, Cache)
class ServerException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;
  final Map<String, dynamic>? details;

  const ServerException({
    required this.message,
    this.statusCode,
    this.code,
    this.details,
  });

  bool get isQuotaExceeded => statusCode == 402 || code == 'AI_QUOTA_EXCEEDED';

  @override
  String toString() => 'ServerException: $message (code: $statusCode${code != null ? ', $code' : ''})';
}

class UnauthorizedException implements Exception {
  final String message;

  const UnauthorizedException({this.message = 'Phiên đăng nhập đã hết hạn'});

  @override
  String toString() => 'UnauthorizedException: $message';
}

class NetworkException implements Exception {
  final String message;

  const NetworkException({this.message = 'Không có kết nối mạng hoặc server không phản hồi'});

  @override
  String toString() => 'NetworkException: $message';
}

class CacheException implements Exception {
  final String message;

  const CacheException({this.message = 'Lỗi truy xuất bộ nhớ cục bộ'});

  @override
  String toString() => 'CacheException: $message';
}

