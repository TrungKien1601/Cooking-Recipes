/// Chuẩn hóa Response trả về từ Backend
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final int? statusCode;
  final Map<String, dynamic>? rawJson;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.statusCode,
    this.rawJson,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json, {
    T Function(dynamic dataJson)? fromJsonT,
    int? statusCode,
  }) {
    final success = json['success'] as bool? ?? false;
    final message = json['message'] as String? ?? '';
    final rawData = json['data'];

    return ApiResponse<T>(
      success: success,
      message: message,
      data: (rawData != null && fromJsonT != null) ? fromJsonT(rawData) : rawData as T?,
      statusCode: statusCode,
      rawJson: json,
    );
  }

  factory ApiResponse.error({
    required String message,
    int? statusCode,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      data: null,
      statusCode: statusCode,
    );
  }
}

