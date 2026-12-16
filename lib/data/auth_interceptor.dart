import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:pantry/data/token_store.dart';

@injectable
class AuthInterceptor extends Interceptor {

  AuthInterceptor(this._tokenStore);
  final TokenStore _tokenStore;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final accessToken = _tokenStore.accessToken;
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    super.onRequest(options, handler);
  }
}
