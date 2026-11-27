/// Đối tượng lỗi trả về cho tầng Domain và Presentation
abstract class Failure {
  final String message;

  const Failure(this.message);

  @override
  String toString() => message;
}

class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure(super.message, {this.statusCode});
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Không có kết nối mạng. Vui lòng kiểm tra lại.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Tài khoản hoặc mật khẩu không chính xác.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Lỗi lưu trữ dữ liệu.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

