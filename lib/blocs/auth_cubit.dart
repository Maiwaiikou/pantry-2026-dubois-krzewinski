

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:pantry/data/api_failure.dart';
import 'package:pantry/data/auth_repository.dart';
import 'package:pantry/data/token_store.dart';

enum AuthStatus {
  signedIn,
  signingIn,
  signedOut,
  error,
}

class AuthState{
  const AuthState({
    this.status = AuthStatus.signedOut,
    this.username,
    this.error,
  });
  
  final AuthStatus status;
  final String? username;
  final String? error;
  bool get isSignedIn => status == AuthStatus.signedIn;
  bool get isSigningIn => status == AuthStatus.signingIn;
}

class AuthUnknown {
  const AuthUnknown();
}

@lazySingleton
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._authRepository, 
    this._tokenStore
    ) : super(const AuthState());

  final AuthRepository _authRepository;
  final TokenStore _tokenStore;

  Future<void> signIn(String username, String password) async {
    emit(const AuthState(status: AuthStatus.signingIn));
    try {
      final tokens = await _authRepository.login(
        username: username,
        password: password,
      );
      _tokenStore.save(username, tokens);
      emit(AuthState(status: AuthStatus.signedIn, username: username));
    } on ApiFailure catch (failure) {
      final message = switch (failure){
        Unauthorized() => 'Nom d’utilisateur ou mot de passe incorrect',
        NetworkUnreachable() => 'Impossible de contacter le serveur',
        RequestTimeout() => 'Le serveur ne répond pas',
        MalformedResponse() => 'Réponse du serveur invalide',
        _ => 'Erreur inconnue',
      };
      emit(AuthState(status: AuthStatus.error, error: message));
    }
  }
    
  void signOut() {
    _tokenStore.clear();
    emit(const AuthState());
  }
}
