part of 'auth_bloc.dart';

class AuthState extends Equatable {
  final fb.User? user;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({required this.user, required this.isLoading, this.errorMessage});

  const AuthState.unknown() : user = null, isLoading = false, errorMessage = null;
  const AuthState.signedOut() : user = null, isLoading = false, errorMessage = null;
  const AuthState.signedIn(fb.User user) : user = user, isLoading = false, errorMessage = null;

  bool get isSignedIn => user != null;

  AuthState copyWith({fb.User? user, bool? isLoading, String? errorMessage}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [user?.uid, isLoading, errorMessage];
}



