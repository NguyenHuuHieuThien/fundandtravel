import 'package:dio/dio.dart';
import '../storage/secure_storage_service.dart';

class ApiClient {
  late final Dio dio;
  final SecureStorageService storageService;

  static const String baseUrl = 'https://api.groupfund.vn/api/v1';

  ApiClient({required this.storageService}) {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storageService.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            final refreshed = await _attemptTokenRefresh();
            if (refreshed) {
              final newAccessToken = await storageService.getAccessToken();
              error.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
              return handler.resolve(await dio.fetch(error.requestOptions));
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<bool> _attemptTokenRefresh() async {
    try {
      final refreshToken = await storageService.getRefreshToken();
      if (refreshToken == null) return false;

      final refreshResponse = await Dio().post(
        '$baseUrl/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      if (refreshResponse.statusCode == 200 && refreshResponse.data['success'] == true) {
        final newAccess = refreshResponse.data['data']['accessToken'];
        final newRefresh = refreshResponse.data['data']['refreshToken'];

        await storageService.saveAccessToken(newAccess);
        if (newRefresh != null) {
          await storageService.saveRefreshToken(newRefresh);
        }
        return true;
      }
    } catch (_) {
      await storageService.clearAll();
    }
    return false;
  }
}
