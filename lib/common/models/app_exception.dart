sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;
}

class NetworkException extends AppException {
  const NetworkException() : super('Tidak ada koneksi internet');
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Sesi berakhir, silakan login lagi',
  ]);
}

class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});
  final int? statusCode;
}

class UnknownException extends AppException {
  const UnknownException() : super('Terjadi kesalahan tak terduga');
}
