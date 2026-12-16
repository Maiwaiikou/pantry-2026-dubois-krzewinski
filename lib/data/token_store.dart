import 'package:injectable/injectable.dart';
import 'package:pantry/data/auth_repository.dart';

@lazySingleton
class TokenStore{
  AuthTokens? _tokens;
  String? _username;
  DateTime? _expiresAt;

  AuthTokens? get tokens => _tokens;
  String? get username => _username;
  String? get accessToken => 
    _tokens == null || _expiresAt?.isAfter(DateTime.now()) == false
      ? null
      : _tokens!.accessToken;

  void save(String username, AuthTokens tokens,) {
    _username = username;
    _tokens = tokens;
    _expiresAt = DateTime.now().add(tokens.expiresIn);
  }

  void clear() {
    _username = null;
    _tokens = null;
    _expiresAt = null;
  }
}
