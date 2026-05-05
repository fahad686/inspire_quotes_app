import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:inspire_quotes_app/features/authentication/domain/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;
  AuthBloc(this.repository) : super(const AuthState.unknown()) {
    on<AuthStarted>(_onStarted);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthSignOutRequested>(_onSignOut);
  }

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    await emit.forEach<fb.User?>(
      repository.authStateChanges(),
      onData: (user) => user == null ? const AuthState.signedOut() : AuthState.signedIn(user),
    );
  }

  Future<void> _onSignIn(AuthSignInRequested event, Emitter<AuthState> emit) async {
    try {
      emit(state.copyWith(isLoading: true));
      final user = await repository.signInWithGoogle();
      if (user == null) {
        emit(state.copyWith(isLoading: false, errorMessage: 'Sign-in cancelled'));
      } else {
        emit(AuthState.signedIn(user));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onSignOut(AuthSignOutRequested event, Emitter<AuthState> emit) async {
    await repository.signOut();
    emit(const AuthState.signedOut());
  }
}



